-- AlgoQuest backend schema v1 (Supabase / Postgres 15+)
-- Covers PRD Phase 1: auth profiles, cloud sync, 60-day roadmap content,
-- lecture/problem tracking, XP + levels + streaks, Pomodoro, spaced revision.

create extension if not exists pgcrypto;

-- ============ Static content (readable by everyone, writable only by service role) ============

create table if not exists content_days (
  day        int primary key,
  phase      int not null,           -- 0-based phase index from the PWP plan
  topic      text not null,
  gfg_url    text,                   -- GeeksforGeeks theory link for the day
  note       text                    -- daily focus note
);

create table if not exists content_videos (
  id         bigint generated always as identity primary key,
  day        int not null references content_days(day) on delete cascade,
  title      text not null,
  youtube_id text not null,          -- full URL: https://www.youtube.com/watch?v=<youtube_id>
  kind       text not null default 'dsa'
);

create table if not exists content_problems (
  id         bigint generated always as identity primary key,
  day        int not null references content_days(day) on delete cascade,
  title      text not null,
  slug       text not null,          -- full URL: https://leetcode.com/problems/<slug>/
  difficulty text not null check (difficulty in ('E','M','H'))
);

-- ============ Per-user data (RLS: owner only) ============

create table if not exists profiles (
  id           uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  created_at   timestamptz not null default now()
);

create table if not exists user_stats (
  user_id          uuid primary key references auth.users(id) on delete cascade,
  xp               int not null default 0,
  level            int not null default 1,
  streak_current   int not null default 0,
  streak_best      int not null default 0,
  last_active_date date,
  updated_at       timestamptz not null default now()
);

-- One row per trackable item per user. Sync = upsert with last-writer-wins on updated_at.
create table if not exists progress_items (
  user_id    uuid not null references auth.users(id) on delete cascade,
  item_type  text not null check (item_type in ('video','problem')),
  item_id    bigint not null,        -- content_videos.id or content_problems.id
  done       boolean not null default false,
  done_at    timestamptz,
  updated_at timestamptz not null default now(),
  primary key (user_id, item_type, item_id)
);

create table if not exists xp_events (
  id         bigint generated always as identity primary key,
  user_id    uuid not null references auth.users(id) on delete cascade,
  amount     int not null,
  reason     text not null,          -- 'video_done','problem_done','day_complete','revision_done','pomodoro'
  item_type  text,
  item_id    bigint,
  created_at timestamptz not null default now()
);

-- Spaced revision: intervals 1/3/7/14/30 days after a problem is first solved.
create table if not exists revision_items (
  id              bigint generated always as identity primary key,
  user_id         uuid not null references auth.users(id) on delete cascade,
  problem_id      bigint not null references content_problems(id) on delete cascade,
  due_date        date not null,
  interval_index  int not null check (interval_index between 0 and 4), -- 0=+1d .. 4=+30d
  status          text not null default 'pending' check (status in ('pending','done','skipped')),
  created_at      timestamptz not null default now(),
  completed_at    timestamptz,
  unique (user_id, problem_id, interval_index)
);

create table if not exists pomodoro_sessions (
  id          bigint generated always as identity primary key,
  user_id     uuid not null references auth.users(id) on delete cascade,
  minutes     int not null,
  day         int,
  started_at  timestamptz not null default now()
);

-- One row per user per active day; backs streaks and the activity heatmap.
create table if not exists daily_activity (
  user_id    uuid not null references auth.users(id) on delete cascade,
  day_date   date not null,
  xp_earned  int not null default 0,
  items_done int not null default 0,
  primary key (user_id, day_date)
);

-- ============ RLS ============

alter table content_days      enable row level security;
alter table content_videos    enable row level security;
alter table content_problems  enable row level security;
alter table profiles          enable row level security;
alter table user_stats        enable row level security;
alter table progress_items    enable row level security;
alter table xp_events         enable row level security;
alter table revision_items    enable row level security;
alter table pomodoro_sessions enable row level security;
alter table daily_activity    enable row level security;

-- Content is public read (anon + authenticated), no client writes.
create policy "content readable by all" on content_days      for select using (true);
create policy "content readable by all" on content_videos    for select using (true);
create policy "content readable by all" on content_problems  for select using (true);

-- Owner-only policies.
create policy "own profile"   on profiles          for all using (auth.uid() = id)      with check (auth.uid() = id);
create policy "own stats"     on user_stats        for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own progress"  on progress_items    for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own xp"        on xp_events         for select using (auth.uid() = user_id);
create policy "own revisions" on revision_items    for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own pomodoros" on pomodoro_sessions for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own activity"  on daily_activity    for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ============ Auth bootstrap ============

create or replace function public.handle_new_user()
returns trigger
language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, coalesce(new.raw_user_meta_data->>'display_name', split_part(new.email, '@', 1)))
  on conflict (id) do nothing;
  insert into public.user_stats (user_id) values (new.id) on conflict (user_id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ============ XP + streak engine ============

-- XP table (documented in docs/API-CONTRACT.md):
--   video done 20 | problem E 30 / M 50 / H 80 | day complete +100
--   revision done 25 | pomodoro (25 min) 10
-- Level = floor(sqrt(xp / 100)) + 1  (level 2 at 100 xp, 3 at 400, 4 at 900, ...)

create or replace function public.award_xp(p_amount int, p_reason text,
                                           p_item_type text default null,
                                           p_item_id bigint default null)
returns void
language plpgsql security definer set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_today date := (now() at time zone 'utc')::date;
  v_last date;
  v_streak int;
begin
  if v_uid is null then raise exception 'not authenticated'; end if;

  insert into xp_events (user_id, amount, reason, item_type, item_id)
  values (v_uid, p_amount, p_reason, p_item_type, p_item_id);

  insert into daily_activity (user_id, day_date, xp_earned, items_done)
  values (v_uid, v_today, p_amount, case when p_reason in ('video_done','problem_done') then 1 else 0 end)
  on conflict (user_id, day_date)
  do update set xp_earned = daily_activity.xp_earned + p_amount,
                items_done = daily_activity.items_done + case when p_reason in ('video_done','problem_done') then 1 else 0 end;

  select last_active_date, streak_current into v_last, v_streak
  from user_stats where user_id = v_uid for update;

  if v_last is distinct from v_today then
    v_streak := case when v_last = v_today - 1 then coalesce(v_streak, 0) + 1 else 1 end;
  end if;

  update user_stats
  set xp = xp + p_amount,
      level = floor(sqrt((xp + p_amount) / 100.0))::int + 1,
      streak_current = v_streak,
      streak_best = greatest(streak_best, v_streak),
      last_active_date = v_today,
      updated_at = now()
  where user_id = v_uid;
end;
$$;

-- Toggle one video/problem. Idempotent: re-ticking an already-done item awards nothing.
-- Returns fresh stats so the UI can update XP/level/streak without a second call.
create or replace function public.toggle_item(p_item_type text, p_item_id bigint, p_done boolean)
returns json
language plpgsql security definer set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_prev boolean;
  v_xp int;
  v_diff text;
begin
  if v_uid is null then raise exception 'not authenticated'; end if;
  if p_item_type not in ('video','problem') then raise exception 'bad item_type'; end if;

  select done into v_prev from progress_items
  where user_id = v_uid and item_type = p_item_type and item_id = p_item_id;
  v_prev := coalesce(v_prev, false);

  insert into progress_items (user_id, item_type, item_id, done, done_at, updated_at)
  values (v_uid, p_item_type, p_item_id, p_done, case when p_done then now() end, now())
  on conflict (user_id, item_type, item_id)
  do update set done = excluded.done,
                done_at = case when excluded.done then coalesce(progress_items.done_at, now()) else null end,
                updated_at = now();

  if p_done and not v_prev then
    if p_item_type = 'video' then
      v_xp := 20;
    else
      select difficulty into v_diff from content_problems where id = p_item_id;
      v_xp := case v_diff when 'E' then 30 when 'M' then 50 else 80 end;
      -- first solve schedules spaced revision (+1/3/7/14/30 days)
      perform schedule_revision(p_item_id);
    end if;
    perform award_xp(v_xp, p_item_type || '_done', p_item_type, p_item_id);
  end if;

  return (select json_build_object('xp', xp, 'level', level, 'streak_current', streak_current,
                                   'streak_best', streak_best, 'awarded', coalesce(v_xp, 0))
          from user_stats where user_id = v_uid);
end;
$$;

-- Schedule the 1/3/7/14/30-day revision chain for a problem. Safe to call twice.
create or replace function public.schedule_revision(p_problem_id bigint)
returns void
language plpgsql security definer set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_intervals int[] := array[1, 3, 7, 14, 30];
  v_today date := (now() at time zone 'utc')::date;
  i int;
begin
  if v_uid is null then raise exception 'not authenticated'; end if;
  for i in 0..4 loop
    insert into revision_items (user_id, problem_id, due_date, interval_index)
    values (v_uid, p_problem_id, v_today + v_intervals[i + 1], i)
    on conflict (user_id, problem_id, interval_index) do nothing;
  end loop;
end;
$$;

-- Mark a whole day done (all its videos and problems) and award the +100 day bonus once.
create or replace function public.complete_day(p_day int)
returns json
language plpgsql security definer set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v record;
  v_already boolean;
begin
  if v_uid is null then raise exception 'not authenticated'; end if;
  for v in
    select 'video' as t, id from content_videos where day = p_day
    union all
    select 'problem', id from content_problems where day = p_day
  loop
    perform toggle_item(v.t, v.id, true);
  end loop;

  select exists(select 1 from xp_events
                where user_id = v_uid and reason = 'day_complete'
                  and item_type = 'day' and item_id = p_day) into v_already;
  if not v_already then
    perform award_xp(100, 'day_complete', 'day', p_day);
  end if;

  return (select json_build_object('xp', xp, 'level', level, 'streak_current', streak_current,
                                   'streak_best', streak_best)
          from user_stats where user_id = v_uid);
end;
$$;

-- Revision queue: due (or overdue) pending items, oldest first.
create or replace function public.revision_due()
returns setof json
language plpgsql security definer set search_path = public
as $$
begin
  return query
  select json_build_object(
           'revision_id', r.id,
           'problem_id', r.problem_id,
           'title', p.title,
           'slug', p.slug,
           'difficulty', p.difficulty,
           'due_date', r.due_date,
           'interval_index', r.interval_index)
  from revision_items r join content_problems p on p.id = r.problem_id
  where r.user_id = auth.uid() and r.status = 'pending'
    and r.due_date <= (now() at time zone 'utc')::date
  order by r.due_date asc;
end;
$$;

create or replace function public.complete_revision(p_revision_id bigint)
returns json
language plpgsql security definer set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
begin
  update revision_items
  set status = 'done', completed_at = now()
  where id = p_revision_id and user_id = v_uid and status = 'pending';
  if found then
    perform award_xp(25, 'revision_done', 'revision', p_revision_id);
  end if;
  return (select json_build_object('xp', xp, 'level', level, 'streak_current', streak_current)
          from user_stats where user_id = v_uid);
end;
$$;

-- Log a finished Pomodoro. XP only for sessions of 25+ minutes (10 xp each).
create or replace function public.log_pomodoro(p_minutes int, p_day int default null)
returns json
language plpgsql security definer set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
begin
  if v_uid is null then raise exception 'not authenticated'; end if;
  insert into pomodoro_sessions (user_id, minutes, day) values (v_uid, p_minutes, p_day);
  if p_minutes >= 25 then
    perform award_xp(10, 'pomodoro', null, null);
  end if;
  return (select json_build_object('xp', xp, 'level', level, 'streak_current', streak_current)
          from user_stats where user_id = v_uid);
end;
$$;

-- One call for the dashboard: stats + roadmap progress + revision count.
create or replace function public.dashboard()
returns json
language plpgsql security definer set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
begin
  if v_uid is null then raise exception 'not authenticated'; end if;
  return (
    select json_build_object(
      'stats', (select json_build_object('xp', xp, 'level', level,
                                         'streak_current', streak_current,
                                         'streak_best', streak_best,
                                         'last_active_date', last_active_date)
                from user_stats where user_id = v_uid),
      'videos_done',   (select count(*) from progress_items where user_id = v_uid and item_type = 'video' and done),
      'problems_done', (select count(*) from progress_items where user_id = v_uid and item_type = 'problem' and done),
      'videos_total',   (select count(*) from content_videos),
      'problems_total', (select count(*) from content_problems),
      'revisions_due', (select count(*) from revision_items
                        where user_id = v_uid and status = 'pending'
                          and due_date <= (now() at time zone 'utc')::date),
      'activity', (select coalesce(json_agg(json_build_object('date', day_date, 'xp', xp_earned, 'items', items_done)
                                            order by day_date), '[]'::json)
                   from daily_activity where user_id = v_uid)
    )
  );
end;
$$;
