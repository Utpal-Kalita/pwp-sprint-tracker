# AlgoQuest API Contract (Supabase backend)

This is the contract between the AlgoQuest backend (this repo) and the frontend
(Claude Code). Everything below is implemented by `supabase/migrations/20261202000100_schema.sql`
plus `supabase/seed.sql`. Build the frontend against exactly this.

## 1. Connection

```js
import { createClient } from '@supabase/supabase-js'

const supabase = createClient(
  process.env.NEXT_PUBLIC_SUPABASE_URL,   // project URL, e.g. https://xyz.supabase.co
  process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY
)
```

All data access goes through Row Level Security with the logged-in user's JWT.
There is no separate API server. Static content is world-readable; every user
row is visible only to its owner.

## 2. Auth

Supabase Auth, email + password (PRD also lists Google OAuth — enable the Google
provider in the Supabase dashboard; the frontend code is the only part that changes).

```js
await supabase.auth.signUp({ email, password })                 // create account
await supabase.auth.signInWithPassword({ email, password })     // sign in
await supabase.auth.signOut()
supabase.auth.onAuthStateChange((event, session) => { ... })    // session listener
```

On first sign-up a trigger creates the user's `profiles` and `user_stats` rows.
No frontend work needed.

## 3. Static content (read-only, no auth required)

| Table | Columns | Notes |
|---|---|---|
| `content_days` | `day` (PK, 1-60), `phase` (int, 0-based), `topic`, `gfg_url`, `note` | One row per day of the PWP sprint |
| `content_videos` | `id` (PK), `day` (FK), `title`, `youtube_id`, `kind` | Watch URL = `https://www.youtube.com/watch?v={youtube_id}` |
| `content_problems` | `id` (PK), `day` (FK), `title`, `slug`, `difficulty` ('E'/'M'/'H') | Solve URL = `https://leetcode.com/problems/{slug}/` |

Seeded: 60 days, 161 videos, 186 problems. Identical to pwp-sprint-tracker.

Typical load of the whole roadmap in one query:

```js
const { data } = await supabase
  .from('content_days')
  .select('day, phase, topic, gfg_url, note, content_videos(id, title, youtube_id), content_problems(id, title, slug, difficulty)')
  .order('day')
```

## 4. Progress tracking (per user)

`progress_items`: PK `(user_id, item_type, item_id)`; `item_type` is `'video'` or `'problem'`,
`item_id` matches `content_videos.id` / `content_problems.id`. Columns: `done`, `done_at`, `updated_at`.

Do not write this table directly. Use the RPC so XP, streaks and revision stay correct:

```js
// tick or untick one item; returns fresh stats
const { data } = await supabase.rpc('toggle_item', {
  p_item_type: 'problem',   // or 'video'
  p_item_id: 123,
  p_done: true
})
// data = { xp, level, streak_current, streak_best, awarded }
```

`awarded` is the XP granted by this call (0 if the item was already ticked — re-ticking
never double-awards; unticking does not remove XP). Cross-device sync: after sign-in,
read `progress_items` once, then apply `toggle_item` for local guest ticks (last write wins).

```js
const { data } = await supabase.from('progress_items').select('item_type, item_id, done')
```

Mark a whole day done (ticks every video + problem of the day, +100 XP bonus once per day):

```js
await supabase.rpc('complete_day', { p_day: 7 })
// returns { xp, level, streak_current, streak_best }
```

## 5. XP, levels, streaks

`user_stats`: `xp`, `level`, `streak_current`, `streak_best`, `last_active_date` (one row per user, auto-created).

XP values (enforced server-side, do not reimplement in the UI):

| Action | XP |
|---|---|
| Video done | 20 |
| Problem done (Easy / Medium / Hard) | 30 / 50 / 80 |
| Day complete bonus | 100 (once per day) |
| Revision done | 25 |
| Pomodoro of 25+ min | 10 |

Level formula: `level = floor(sqrt(xp / 100)) + 1` — level 2 at 100 XP, 3 at 400, 4 at 900, 5 at 1600.

Streak: any XP-awarding action on a UTC calendar day counts as activity. Consecutive
active days increment `streak_current`; a missed day resets the next activity to 1.
`daily_activity` (`day_date`, `xp_earned`, `items_done`) backs a GitHub-style heatmap.

`xp_events` is the full audit log (`amount`, `reason`, `created_at`) for analytics.

## 6. Dashboard (single call)

```js
const { data } = await supabase.rpc('dashboard')
// {
//   stats: { xp, level, streak_current, streak_best, last_active_date },
//   videos_done, videos_total, problems_done, problems_total,
//   revisions_due,
//   activity: [ { date, xp, items }, ... ]
// }
```

## 7. Spaced revision (1/3/7/14/30 days)

Solving a problem the first time auto-creates 5 `revision_items` rows due at
+1, +3, +7, +14, +30 days. Frontend flow:

```js
const { data: due } = await supabase.rpc('revision_due')
// [ { revision_id, problem_id, title, slug, difficulty, due_date, interval_index } ]

await supabase.rpc('complete_revision', { p_revision_id: 42 })  // +25 XP, returns stats
```

To skip: `update revision_items set status = 'skipped'` (owner RLS allows it).

## 8. Pomodoro

Timer runs client-side. When a session finishes:

```js
await supabase.rpc('log_pomodoro', { p_minutes: 25, p_day: 7 })  // p_day optional; +10 XP if >= 25 min
```

## 9. What the frontend should NOT do

- Never insert into `content_*` (RLS blocks it; seed owns content).
- Never write `user_stats`, `xp_events`, or `daily_activity` directly — RPCs maintain them.
- Never compute XP/level/streak locally; display what the RPCs return.
- The only direct table writes allowed: `progress_items` reads (writes via RPC),
  `revision_items` status updates, `profiles.display_name` updates.

## 10. Local dev / applying this backend

```
supabase link --project-ref <ref>
supabase db push            # applies supabase/migrations/*
psql $DATABASE_URL -f supabase/seed.sql   # or run in the SQL editor
```

Project URL + anon key go in `.env.local` as `NEXT_PUBLIC_SUPABASE_URL` and
`NEXT_PUBLIC_SUPABASE_ANON_KEY`.
