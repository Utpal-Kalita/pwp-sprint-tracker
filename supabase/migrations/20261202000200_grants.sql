-- Explicit grants (new Supabase projects do not auto-grant table privileges to the API roles).
-- Content is public-read. User data is read-only for the owner (RLS); all writes go through the RPCs,
-- except profile edits. This keeps XP/streaks tamper-proof.
grant usage on schema public to anon, authenticated;

grant select on public.content_days, public.content_videos, public.content_problems to anon, authenticated;

grant select on public.profiles, public.user_stats, public.progress_items, public.xp_events,
                public.revision_items, public.pomodoro_sessions, public.daily_activity to authenticated;
grant update on public.profiles to authenticated;

revoke execute on all functions in schema public from public, anon;

-- Client-callable RPCs only. award_xp and handle_new_user are internal and stay locked.
do $$
declare f record;
begin
  for f in select p.oid::regprocedure as sig, p.proname from pg_proc p
           where p.pronamespace = 'public'::regnamespace
             and p.proname in ('toggle_item','schedule_revision','complete_day','revision_due',
                               'complete_revision','log_pomodoro','dashboard')
  loop
    execute format('grant execute on function %s to authenticated', f.sig);
  end loop;
end $$;
