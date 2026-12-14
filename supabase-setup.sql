-- ============================================================
--  Psalms daily study: group posts database (Supabase)
--  Paste this whole script into Supabase > SQL Editor > New query.
--  FIRST edit the two passcodes in step 1, then click Run.
-- ============================================================

-- ---------- 1. CHOOSE YOUR PASSCODES (edit the two values below) ----------
-- Group passcode: share it with everyone in the group.
-- Leader passcode: keep it to yourself. It lets you remove any post.
create temporary table _codes as
select 'CHANGE-ME-GROUP-PASSCODE'::text  as grp,
       'CHANGE-ME-LEADER-PASSCODE'::text as leader;

do $$
begin
  if exists (select 1 from _codes where grp like 'CHANGE-ME%' or leader like 'CHANGE-ME%') then
    raise exception 'Edit both passcodes in step 1 at the top of this script before running it.';
  end if;
  if exists (select 1 from _codes where grp = leader or length(grp) < 4 or length(leader) < 8) then
    raise exception 'Use a group passcode of at least 4 characters and a different leader passcode of at least 8.';
  end if;
end $$;

-- ---------- 2. TABLES (locked: nobody reads or writes them directly) ----------
create extension if not exists pgcrypto with schema extensions;

create table if not exists public.settings (
  id               int primary key default 1 check (id = 1),
  group_code_hash  text not null,
  leader_code_hash text not null
);

create table if not exists public.posts (
  id          uuid primary key default extensions.gen_random_uuid(),
  psalm       text not null check (psalm ~ '^[a-z0-9-]{1,40}$'),
  ref         text not null check (ref ~ '^(gen|v[0-9]{1,3}|q[0-9]{1,2})$'),
  parent      uuid references public.posts(id) on delete cascade,
  name        text not null check (char_length(name) between 1 and 40),
  body        text not null check (char_length(body) between 1 and 1200),
  token_hash  text not null,
  created_at  timestamptz not null default now()
);
create index if not exists posts_psalm_idx on public.posts (psalm, created_at);
create index if not exists posts_token_idx on public.posts (token_hash, created_at);

alter table public.settings enable row level security;
alter table public.posts    enable row level security;
revoke all on public.settings, public.posts from anon, authenticated;

-- ---------- 3. FUNCTIONS (the only way in; each one checks the group passcode) ----------
create or replace function public._group_ok(p_code text)
returns boolean language sql stable security definer
set search_path = public, extensions as $$
  select exists (select 1 from settings
                 where group_code_hash = extensions.crypt(coalesce(p_code, ''), group_code_hash));
$$;

create or replace function public._leader_ok(p_leader text)
returns boolean language sql stable security definer
set search_path = public, extensions as $$
  select p_leader is not null and exists (select 1 from settings
                 where leader_code_hash = extensions.crypt(p_leader, leader_code_hash));
$$;

create or replace function public._token_hash(p_token text)
returns text language sql immutable
set search_path = public, extensions as $$
  select encode(extensions.digest(coalesce(p_token, ''), 'sha256'), 'hex');
$$;

-- Check a passcode (and, optionally, the leader passcode).
create or replace function public.check_code(p_code text, p_leader text default null)
returns json language plpgsql stable security definer
set search_path = public, extensions as $$
begin
  if not public._group_ok(p_code) then
    raise exception 'bad_code' using errcode = '28000';
  end if;
  return json_build_object('ok', true, 'leader', public._leader_ok(p_leader));
end $$;

-- Every post on one psalm, oldest first. "mine" is true for posts made from this device.
create or replace function public.get_posts(p_code text, p_psalm text, p_token text)
returns table (id uuid, ref text, parent uuid, name text, body text, created_at timestamptz, mine boolean)
language plpgsql stable security definer
set search_path = public, extensions as $$
begin
  if not public._group_ok(p_code) then
    raise exception 'bad_code' using errcode = '28000';
  end if;
  return query
    select p.id, p.ref, p.parent, p.name, p.body, p.created_at,
           p.token_hash = public._token_hash(p_token)
    from public.posts p
    where p.psalm = p_psalm
    order by p.created_at;
end $$;

-- Add a post or a reply.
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

-- Delete a post: your own (same device), or any post with the leader passcode.
-- Replies to a deleted post are removed with it.
create or replace function public.delete_post(p_code text, p_token text, p_id uuid, p_leader text default null)
returns boolean language plpgsql security definer
set search_path = public, extensions as $$
begin
  if not public._group_ok(p_code) then
    raise exception 'bad_code' using errcode = '28000';
  end if;
  delete from public.posts
  where id = p_id
    and (token_hash = public._token_hash(p_token) or public._leader_ok(p_leader));
  return found;
end $$;

-- Only the four public functions can be called from the app.
revoke all on function public._group_ok(text)  from public, anon, authenticated;
revoke all on function public._leader_ok(text) from public, anon, authenticated;
revoke all on function public._token_hash(text) from public, anon, authenticated;
revoke all on function public.check_code(text, text) from public;
revoke all on function public.get_posts(text, text, text) from public;
revoke all on function public.add_post(text, text, text, text, uuid, text, text) from public;
revoke all on function public.delete_post(text, text, uuid, text) from public;
grant execute on function public.check_code(text, text)                          to anon, authenticated;
grant execute on function public.get_posts(text, text, text)                      to anon, authenticated;
grant execute on function public.add_post(text, text, text, text, uuid, text, text) to anon, authenticated;
grant execute on function public.delete_post(text, text, uuid, text)              to anon, authenticated;

-- ---------- 4. SAVE THE PASSCODES ----------
insert into public.settings (id, group_code_hash, leader_code_hash)
select 1, extensions.crypt(grp, extensions.gen_salt('bf')), extensions.crypt(leader, extensions.gen_salt('bf'))
from _codes
on conflict (id) do update
  set group_code_hash = excluded.group_code_hash,
      leader_code_hash = excluded.leader_code_hash;

drop table _codes;

select 'Setup complete. Your group database is ready.' as result;
