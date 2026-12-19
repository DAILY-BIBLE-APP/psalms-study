-- ============================================================
--  Update 6: thumbs-up on comments
--  Run after Update 5 (supabase-update-sections.sql).
--  Paste this whole script into Supabase > SQL Editor > New query and click Run.
--  It keeps everything already stored. Running it twice is safe.
--  (If Supabase warns about "destructive operations", that's the revoke lines; choose Run.)
-- ============================================================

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

select 'Update complete: the thumbs-up on comments is ready.' as result;
