-- ============================================================
--  Update 2: who has joined each study (shown on the home page)
--  Run after Update 1 (supabase-update-members.sql).
--  Paste this whole script into Supabase > SQL Editor > New query and click Run.
--  It keeps every existing post, member and passcode. Running it twice is safe.
--  (If Supabase warns about "destructive operations", that's the revoke lines; choose Run.)
-- ============================================================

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

select 'Update complete: the home page can now show who joined each study.' as result;
