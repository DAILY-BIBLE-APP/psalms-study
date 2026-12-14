-- ============================================================
--  Update 4: "I'm praying" on prayer requests
--  Run after Update 3 (supabase-update-prayer.sql).
--  Paste this whole script into Supabase > SQL Editor > New query and click Run.
--  It keeps everything already stored. Running it twice is safe.
--  (If Supabase warns about "destructive operations", that's the revoke lines; choose Run.)
-- ============================================================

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

select 'Update complete: the "I''m praying" button is ready.' as result;
