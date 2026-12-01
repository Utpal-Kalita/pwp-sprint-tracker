# AlgoQuest: instructions for Claude Code

**Repo layout note.** The existing Cloudflare tracker (`public/`, `worker.js`, `wrangler.toml`, `README.md`) stays exactly as is: do not modify or remove it. The new AlgoQuest frontend is a separate app. Build it in a new top-level folder `algoquest-web/` (its own `package.json`, `.env.local`, build). The backend is already live on Supabase; its schema and seed are in `supabase/`. Copy `.env.local.example` from the repo root into `algoquest-web/.env.local`.


Build the AlgoQuest frontend. Two docs in this repo are your spec:

- `docs/PRD.md` — the full product requirements. Build Phase 1 only: auth + cloud sync, dashboard, 60-day roadmap, lecture/problem tracking, XP/levels/streaks, daily motivation, Pomodoro timer, revision scheduling. Skip "Beyond the Code", boss battles, mystery rewards and analytics for now.
- `docs/API-CONTRACT.md` — the backend is already built (Supabase). Use it exactly: all reads/writes go through the tables and RPCs documented there. Do not invent endpoints, do not compute XP/levels/streaks client-side, do not write tables the contract says are RPC-managed.

Stack (from the PRD): Next.js (App Router) + TypeScript + Tailwind + shadcn/ui, `@supabase/supabase-js` (or `@supabase/ssr`), Recharts, Framer Motion, deployable to Vercel, mobile-first responsive, PWA-ready.

Config (the repo root `.env.local.example` already holds the real URL and public anon key): read `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY` from `.env.local`; add `.env.local.example` with both names. Never hardcode keys.

Core screens:
1. Auth — email + password sign-up/sign-in (Google button optional, provider may not be enabled yet). Works as guest first: guest progress lives in localStorage and merges into the account on first sign-in via `toggle_item` calls (last write wins).
2. Dashboard — one `dashboard` RPC call: XP, level with progress-to-next-level bar, current/best streak, videos/problems progress ring, "Up next" card = the earliest day with unfinished items, with a Continue button.
3. Roadmap — all 60 days from `content_days` joined to videos/problems, grouped by phase, searchable, with per-day and per-item tick boxes wired to `toggle_item` and a "Mark day done" button wired to `complete_day`. Video links open YouTube, problem links open LeetCode, theory links open GFG.
4. Revision — today's queue from `revision_due`, with a done button per item (`complete_revision`).
5. Pomodoro — 25/5 timer; on completion call `log_pomodoro`.
6. Stats — activity heatmap from `daily_activity`, XP history from `xp_events`.

After every `toggle_item` / `complete_day` / `complete_revision` / `log_pomodoro` call, update XP/level/streak in the UI from the RPC's return value, no extra fetch.

When done: run `npm run build` cleanly, write a short README section for the frontend (setup, env vars, deploy to Vercel).
