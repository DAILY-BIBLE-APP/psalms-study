-- ============================================================
--  Update 5: comment bubbles on every lesson section
--  Lets posts attach to a section of a lesson (Overview, Key words, Application…),
--  stored with references like 's-overview', beside verses ('v3') and questions ('q2').
--  Paste this whole script into Supabase > SQL Editor > New query and click Run.
--  It keeps every post already stored. Running it twice is safe.
--  (If Supabase warns about "destructive operations", that's the line that replaces
--  the old rule on references; choose Run.)
-- ============================================================

-- Replace the rule that says what a post's reference may look like.
do $$
declare c text;
begin
  for c in select conname from pg_constraint
           where conrelid = 'public.posts'::regclass and contype = 'c'
             and pg_get_constraintdef(oid) like '%(ref ~ %'
  loop
    execute format('alter table public.posts drop constraint %I', c);
  end loop;
end $$;

alter table public.posts add constraint posts_ref_check
  check (ref ~ '^(gen|v[0-9]{1,3}|q[0-9]{1,2}|s-[a-z0-9-]{1,30})$');

select 'Update complete: every section of a lesson can now take comments.' as result;
