-- ============================================================
--  Update 3: prayer request board
--  Run after Update 1 (supabase-update-members.sql).
--  Paste this whole script into Supabase > SQL Editor > New query and click Run.
--  It keeps everything already stored. Running it twice is safe.
--  (If Supabase warns about "destructive operations", that's the revoke lines; choose Run.)
-- ============================================================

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

select 'Update complete: the prayer board is ready.' as result;
