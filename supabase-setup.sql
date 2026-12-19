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
  ref         text not null constraint posts_ref_check check (ref ~ '^(gen|v[0-9]{1,3}|q[0-9]{1,2}|s-[a-z0-9-]{1,30})$'),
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

-- Only the public functions can be called from the app.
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

-- ---------- 3b. GROUP MEMBERS (list of who has joined; leader can remove people) ----------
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

-- ---------- 3c. WHO JOINED EACH STUDY (home page) ----------
-- Which device opened which study session, and when it first did.
create table if not exists public.visits (
  token_hash  text not null,
  session     text not null check (session ~ '^[a-z0-9-]{1,40}$'),
  first_at    timestamptz not null default now(),
  last_at     timestamptz not null default now(),
  primary key (token_hash, session)
);
create index if not exists visits_session_idx on public.visits (session, first_at);
alter table public.visits enable row level security;
revoke all on public.visits from anon, authenticated;

-- Called when someone opens a study session.
create or replace function public.mark_visit(p_code text, p_token text, p_session text)
returns void language plpgsql security definer
set search_path = public, extensions as $$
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
  insert into public.visits (token_hash, session) values (public._token_hash(p_token), p_session)
  on conflict (token_hash, session) do update set last_at = now();
end $$;

-- Who has joined each of the given sessions: one entry per name (from the members list), in the order they joined.
-- People the leader removed are left out.
create or replace function public.get_visitors(p_code text, p_token text, p_sessions text[])
returns table (session text, name text, first_at timestamptz, me boolean)
language plpgsql stable security definer
set search_path = public, extensions as $$
declare my_name text := lower(coalesce((select m.name from public.members m
                                         where m.token_hash = public._token_hash(p_token)), ''));
begin
  if not public._group_ok(p_code) then
    raise exception 'bad_code' using errcode = '28000';
  end if;
  if not public._allowed(p_token) then
    raise exception 'removed';
  end if;
  if coalesce(array_length(p_sessions, 1), 0) > 60 then
    raise exception 'too_many';
  end if;
  return query
    select g.session, g.name, g.first_at, g.me
    from (
      select v.session,
             (array_agg(m.name order by m.last_seen desc))[1] as name,
             min(v.first_at)              as first_at,
             lower(m.name) = my_name      as me
      from public.visits v
      join public.members m on m.token_hash = v.token_hash
      where v.session = any (p_sessions) and not m.removed
      group by v.session, lower(m.name)
    ) g
    order by g.session, g.first_at;
end $$;

revoke all on function public.mark_visit(text, text, text) from public;
revoke all on function public.get_visitors(text, text, text[]) from public;
grant execute on function public.mark_visit(text, text, text)     to anon, authenticated;
grant execute on function public.get_visitors(text, text, text[]) to anon, authenticated;

-- ---------- 3d. PRAYER REQUEST BOARD ----------
-- Prayer requests and their replies. A request (and its replies) is shown for 7 days, then removed.
create table if not exists public.prayers (
  id          uuid primary key default extensions.gen_random_uuid(),
  parent      uuid references public.prayers(id) on delete cascade,
  name        text not null check (char_length(name) between 1 and 40),
  body        text not null check (char_length(body) between 1 and 1000),
  token_hash  text not null,
  created_at  timestamptz not null default now()
);
create index if not exists prayers_parent_idx on public.prayers (parent, created_at);
create index if not exists prayers_token_idx on public.prayers (token_hash, created_at);
alter table public.prayers enable row level security;
revoke all on public.prayers from anon, authenticated;

-- Every request from the last 7 days with its replies. "mine" is true for posts made from this device.
create or replace function public.list_prayers(p_code text, p_token text)
returns table (id uuid, parent uuid, name text, body text, created_at timestamptz, expires_at timestamptz, mine boolean)
language plpgsql stable security definer
set search_path = public, extensions as $$
declare th text := public._token_hash(p_token);
begin
  if not public._group_ok(p_code) then
    raise exception 'bad_code' using errcode = '28000';
  end if;
  if not public._allowed(p_token) then
    raise exception 'removed';
  end if;
  return query
    select p.id, p.parent, p.name, p.body, p.created_at,
           coalesce(r.created_at, p.created_at) + interval '7 days',
           p.token_hash = th
    from public.prayers p
    left join public.prayers r on r.id = p.parent
    where coalesce(r.created_at, p.created_at) > now() - interval '7 days'
    order by p.created_at;
end $$;

-- Post a request (p_parent null) or a reply. Also clears out requests older than 7 days.
create or replace function public.add_prayer(p_code text, p_token text, p_parent uuid, p_name text, p_body text)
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
  delete from public.prayers where parent is null and created_at < now() - interval '7 days';
  if (select count(*) from public.prayers
      where token_hash = th and created_at > now() - interval '10 minutes') >= 20 then
    raise exception 'slow_down';
  end if;
  if p_parent is not null and not exists (
       select 1 from public.prayers where id = p_parent and parent is null) then
    raise exception 'bad_parent';
  end if;
  insert into public.prayers (parent, name, body, token_hash)
  values (p_parent, btrim(p_name), btrim(p_body), th)
  returning id into new_id;
  return new_id;
end $$;

-- Delete your own request or reply (same device), or any of them with the leader passcode.
-- Deleting a request removes its replies too.
create or replace function public.delete_prayer(p_code text, p_token text, p_id uuid, p_leader text default null)
returns boolean language plpgsql security definer
set search_path = public, extensions as $$
begin
  if not public._group_ok(p_code) then
    raise exception 'bad_code' using errcode = '28000';
  end if;
  if not public._allowed(p_token) then
    raise exception 'removed';
  end if;
  delete from public.prayers
  where id = p_id
    and (token_hash = public._token_hash(p_token) or public._leader_ok(p_leader));
  return found;
end $$;

revoke all on function public.list_prayers(text, text) from public;
revoke all on function public.add_prayer(text, text, uuid, text, text) from public;
revoke all on function public.delete_prayer(text, text, uuid, text) from public;
grant execute on function public.list_prayers(text, text)                 to anon, authenticated;
grant execute on function public.add_prayer(text, text, uuid, text, text) to anon, authenticated;
grant execute on function public.delete_prayer(text, text, uuid, text)    to anon, authenticated;

-- ---------- 3e. "I'M PRAYING" ON PRAYER REQUESTS ----------
-- Who tapped "I'm praying" on which request. It comes down with the request.
create table if not exists public.praying (
  prayer_id   uuid not null references public.prayers(id) on delete cascade,
  token_hash  text not null,
  created_at  timestamptz not null default now(),
  primary key (prayer_id, token_hash)
);
alter table public.praying enable row level security;
revoke all on public.praying from anon, authenticated;

-- For each current request: how many people are praying (one per name, so two devices count once),
-- their names, and whether you are. People the leader removed aren't counted.
create or replace function public.list_praying(p_code text, p_token text)
returns table (prayer_id uuid, n integer, names text[], me boolean)
language plpgsql stable security definer
set search_path = public, extensions as $$
#variable_conflict use_column
declare
  th text := public._token_hash(p_token);
  my_name text := lower(coalesce((select m.name from public.members m where m.token_hash = th), ''));
begin
  if not public._group_ok(p_code) then
    raise exception 'bad_code' using errcode = '28000';
  end if;
  if not public._allowed(p_token) then
    raise exception 'removed';
  end if;
  return query
    select g.pid, count(*)::integer, array_agg(g.who_name order by g.first_at), bool_or(g.is_me)
    from (
      select s.prayer_id as pid,
             (array_agg(m.name order by m.last_seen desc))[1] as who_name,
             min(s.created_at) as first_at,
             bool_or(s.token_hash = th or (my_name <> '' and lower(m.name) = my_name)) as is_me
      from public.praying s
      join public.prayers p on p.id = s.prayer_id
      left join public.members m on m.token_hash = s.token_hash
      where p.parent is null
        and p.created_at > now() - interval '7 days'
        and not coalesce(m.removed, false)
      group by s.prayer_id, coalesce(lower(m.name), s.token_hash)
    ) g
    group by g.pid;
end $$;

-- Tap "I'm praying" (p_on true) or take it back (false). Returns how many are praying now.
create or replace function public.set_praying(p_code text, p_token text, p_prayer uuid, p_on boolean)
returns integer language plpgsql security definer
set search_path = public, extensions as $$
declare
  th text := public._token_hash(p_token);
  my_name text := lower(coalesce((select m.name from public.members m where m.token_hash = th), ''));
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
  if not exists (select 1 from public.prayers
                 where id = p_prayer and parent is null and created_at > now() - interval '7 days') then
    raise exception 'bad_parent';
  end if;
  if p_on then
    insert into public.praying (prayer_id, token_hash) values (p_prayer, th)
    on conflict do nothing;
  else
    -- Taking it back works from any of your devices.
    delete from public.praying s
    where s.prayer_id = p_prayer
      and (s.token_hash = th
           or (my_name <> '' and s.token_hash in (select m.token_hash from public.members m
                                                  where lower(m.name) = my_name)));
  end if;
  return (select count(distinct coalesce(lower(m.name), s.token_hash))::integer
          from public.praying s
          left join public.members m on m.token_hash = s.token_hash
          where s.prayer_id = p_prayer and not coalesce(m.removed, false));
end $$;

revoke all on function public.list_praying(text, text) from public;
revoke all on function public.set_praying(text, text, uuid, boolean) from public;
grant execute on function public.list_praying(text, text)               to anon, authenticated;
grant execute on function public.set_praying(text, text, uuid, boolean) to anon, authenticated;

-- ---------- 3f. THUMBS-UP ON COMMENTS ----------
-- Who gave a thumbs-up to which post (a comment, a reply or a reflection answer).
-- It goes away with the post.
create table if not exists public.likes (
  post_id     uuid not null references public.posts(id) on delete cascade,
  token_hash  text not null,
  created_at  timestamptz not null default now(),
  primary key (post_id, token_hash)
);
alter table public.likes enable row level security;
revoke all on public.likes from anon, authenticated;

-- For each post in one lesson that has a thumbs-up: how many (one per name, so two devices count once),
-- their names, and whether you gave one. People the leader removed aren't counted.
create or replace function public.list_likes(p_code text, p_token text, p_psalm text)
returns table (post_id uuid, n integer, names text[], me boolean)
language plpgsql stable security definer
set search_path = public, extensions as $$
#variable_conflict use_column
declare
  th text := public._token_hash(p_token);
  my_name text := lower(coalesce((select m.name from public.members m where m.token_hash = th), ''));
begin
  if not public._group_ok(p_code) then
    raise exception 'bad_code' using errcode = '28000';
  end if;
  if not public._allowed(p_token) then
    raise exception 'removed';
  end if;
  return query
    select g.pid, count(*)::integer, array_agg(g.who_name order by g.first_at), bool_or(g.is_me)
    from (
      select l.post_id as pid,
             (array_agg(m.name order by m.last_seen desc))[1] as who_name,
             min(l.created_at) as first_at,
             bool_or(l.token_hash = th or (my_name <> '' and lower(m.name) = my_name)) as is_me
      from public.likes l
      join public.posts p on p.id = l.post_id
      left join public.members m on m.token_hash = l.token_hash
      where p.psalm = p_psalm
        and not coalesce(m.removed, false)
      group by l.post_id, coalesce(lower(m.name), l.token_hash)
    ) g
    group by g.pid;
end $$;

-- Give a thumbs-up (p_on true) or take it back (false). Returns how many thumbs-up the post has now.
-- Your own posts can't be given one.
create or replace function public.set_like(p_code text, p_token text, p_post uuid, p_on boolean)
returns integer language plpgsql security definer
set search_path = public, extensions as $$
declare
  th text := public._token_hash(p_token);
  my_name text := lower(coalesce((select m.name from public.members m where m.token_hash = th), ''));
  author_hash text;
  author_name text;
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
  select p.token_hash, lower(p.name) into author_hash, author_name from public.posts p where p.id = p_post;
  if author_hash is null then
    raise exception 'bad_parent';
  end if;
  if author_hash = th or (my_name <> '' and author_name = my_name) then
    raise exception 'own_post';
  end if;
  if p_on then
    insert into public.likes (post_id, token_hash) values (p_post, th)
    on conflict do nothing;
  else
    -- Taking it back works from any of your devices.
    delete from public.likes l
    where l.post_id = p_post
      and (l.token_hash = th
           or (my_name <> '' and l.token_hash in (select m.token_hash from public.members m
                                                  where lower(m.name) = my_name)));
  end if;
  return (select count(distinct coalesce(lower(m.name), l.token_hash))::integer
          from public.likes l
          left join public.members m on m.token_hash = l.token_hash
          where l.post_id = p_post and not coalesce(m.removed, false));
end $$;

revoke all on function public.list_likes(text, text, text) from public;
revoke all on function public.set_like(text, text, uuid, boolean) from public;
grant execute on function public.list_likes(text, text, text)        to anon, authenticated;
grant execute on function public.set_like(text, text, uuid, boolean) to anon, authenticated;

-- ---------- 4. SAVE THE PASSCODES ----------
insert into public.settings (id, group_code_hash, leader_code_hash)
select 1, extensions.crypt(grp, extensions.gen_salt('bf')), extensions.crypt(leader, extensions.gen_salt('bf'))
from _codes
on conflict (id) do update
  set group_code_hash = excluded.group_code_hash,
      leader_code_hash = excluded.leader_code_hash;

drop table _codes;

select 'Setup complete. Your group database is ready.' as result;
