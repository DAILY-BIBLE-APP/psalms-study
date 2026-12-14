-- ============================================================
--  Update 1: group members list and removal
--  For a database that was set up with supabase-setup.sql before December 15, 2026.
--  Paste this whole script into Supabase > SQL Editor > New query and click Run.
--  It keeps every existing post and both passcodes. Running it twice is safe.
--  (If Supabase warns about "destructive operations", that's the revoke lines; choose Run.)
-- ============================================================

-- Who has joined: one row per device, keyed by a hash of the device's private token.
create table if not exists public.members (
  token_hash  text primary key,
  name        text not null check (char_length(name) between 1 and 40),
  is_leader   boolean not null default false,
  removed     boolean not null default false,
  joined_at   timestamptz not null default now(),
  last_seen   timestamptz not null default now()
);
alter table public.members enable row level security;
revoke all on public.members from anon, authenticated;

-- A device the leader removed can no longer read or post.
create or replace function public._allowed(p_token text)
returns boolean language sql stable security definer
set search_path = public, extensions as $$
  select not exists (select 1 from public.members
                     where token_hash = public._token_hash(p_token) and removed);
$$;

-- Join or check in: records the device under its name. A device whose name matches someone the leader removed
-- is removed too, until the leader restores that name.
create or replace function public.hello(p_code text, p_token text, p_name text, p_leader text default null)
returns json language plpgsql security definer
set search_path = public, extensions as $$
declare
  th   text    := public._token_hash(p_token);
  nm   text    := btrim(coalesce(p_name, ''));
  lead boolean := public._leader_ok(p_leader);
  rem  boolean;
begin
  if not public._group_ok(p_code) then
    raise exception 'bad_code' using errcode = '28000';
  end if;
  if char_length(coalesce(p_token, '')) < 20 then
    raise exception 'bad_token';
  end if;
  if char_length(nm) not between 1 and 40 then
    raise exception 'bad_name';
  end if;
  insert into public.members (token_hash, name, is_leader) values (th, nm, lead)
  on conflict (token_hash) do update
    set name = excluded.name, is_leader = excluded.is_leader, last_seen = now();
  if lead then
    update public.members set removed = false where token_hash = th;
  elsif exists (select 1 from public.members
                where lower(name) = lower(nm) and removed and token_hash <> th) then
    update public.members set removed = true where token_hash = th;
  end if;
  select m.removed into rem from public.members m where m.token_hash = th;
  return json_build_object('ok', true, 'leader', lead, 'removed', rem);
end $$;

-- Everyone in the group, one entry per name. Members see names only; the leader also sees removed people,
-- how many devices each name has used, and when each was last active.
create or replace function public.list_members(p_code text, p_token text, p_leader text default null)
returns table (name text, is_leader boolean, removed boolean, devices int, last_seen timestamptz, me boolean)
language plpgsql stable security definer
set search_path = public, extensions as $$
declare
  lead boolean := public._leader_ok(p_leader);
  th   text    := public._token_hash(p_token);
begin
  if not public._group_ok(p_code) then
    raise exception 'bad_code' using errcode = '28000';
  end if;
  if not public._allowed(p_token) then
    raise exception 'removed';
  end if;
  return query
    select g.name, g.is_leader, g.removed,
           case when lead then g.devices end,
           case when lead then g.last_seen end,
           g.me
    from (
      select (array_agg(m.name order by m.last_seen desc))[1] as name,
             bool_or(m.is_leader)       as is_leader,
             bool_and(m.removed)        as removed,
             count(*)::int              as devices,
             max(m.last_seen)           as last_seen,
             bool_or(m.token_hash = th) as me
      from public.members m
      group by lower(m.name)
    ) g
    where lead or not g.removed
    order by g.is_leader desc, lower(g.name);
end $$;

-- Leader only: remove (or restore) everyone using a name. Leaders can't be removed.
create or replace function public.set_removed(p_code text, p_leader text, p_name text, p_removed boolean)
returns int language plpgsql security definer
set search_path = public, extensions as $$
declare n int;
begin
  if not public._group_ok(p_code) then
    raise exception 'bad_code' using errcode = '28000';
  end if;
  if not public._leader_ok(p_leader) then
    raise exception 'not_leader';
  end if;
  update public.members set removed = coalesce(p_removed, true)
  where lower(name) = lower(btrim(coalesce(p_name, ''))) and not is_leader;
  get diagnostics n = row_count;
  return n;
end $$;

-- The post functions, now also refusing removed devices (same behavior otherwise).
create or replace function public.get_posts(p_code text, p_psalm text, p_token text)
returns table (id uuid, ref text, parent uuid, name text, body text, created_at timestamptz, mine boolean)
language plpgsql stable security definer
set search_path = public, extensions as $$
begin
  if not public._group_ok(p_code) then
    raise exception 'bad_code' using errcode = '28000';
  end if;
  if not public._allowed(p_token) then
    raise exception 'removed';
  end if;
  return query
    select p.id, p.ref, p.parent, p.name, p.body, p.created_at,
           p.token_hash = public._token_hash(p_token)
    from public.posts p
    where p.psalm = p_psalm
    order by p.created_at;
end $$;

create or replace function public.add_post(p_code text, p_token text, p_psalm text, p_ref text,
                                           p_parent uuid, p_name text, p_body text)
returns uuid language plpgsql security definer
set search_path = public, extensions as $$
declare
  th text := public._token_hash(p_token);
  new_id uuid;
begin
  if not public._group_ok(p_code) then
    raise exception 'bad_code' using errcode = '28000';
  end if;
  if char_length(coalesce(p_token, '')) < 20 then
    raise exception 'bad_token';
  end if;
  if not public._allowed(p_token) then
    raise exception 'removed';
  end if;
  if (select count(*) from public.posts
      where token_hash = th and created_at > now() - interval '10 minutes') >= 30 then
    raise exception 'slow_down';
  end if;
  if p_parent is not null and not exists (
       select 1 from public.posts where id = p_parent and psalm = p_psalm and parent is null) then
    raise exception 'bad_parent';
  end if;
  insert into public.posts (psalm, ref, parent, name, body, token_hash)
  values (p_psalm, p_ref, p_parent, btrim(p_name), btrim(p_body), th)
  returning id into new_id;
  return new_id;
end $$;

create or replace function public.delete_post(p_code text, p_token text, p_id uuid, p_leader text default null)
returns boolean language plpgsql security definer
set search_path = public, extensions as $$
begin
  if not public._group_ok(p_code) then
    raise exception 'bad_code' using errcode = '28000';
  end if;
  if not public._allowed(p_token) then
    raise exception 'removed';
  end if;
  delete from public.posts
  where id = p_id
    and (token_hash = public._token_hash(p_token) or public._leader_ok(p_leader));
  return found;
end $$;

-- Permissions: helpers stay private; the app may call the public functions.
revoke all on function public._allowed(text) from public, anon, authenticated;
revoke all on function public.hello(text, text, text, text) from public;
revoke all on function public.list_members(text, text, text) from public;
revoke all on function public.set_removed(text, text, text, boolean) from public;
grant execute on function public.hello(text, text, text, text)          to anon, authenticated;
grant execute on function public.list_members(text, text, text)         to anon, authenticated;
grant execute on function public.set_removed(text, text, text, boolean) to anon, authenticated;

select 'Update complete: group members list is ready.' as result;
