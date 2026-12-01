# PWP 60-Day Placement Sprint Tracker

A tracker for the 60-day placement plan by **Pratyush Narain (Padho with Pratyush)**. Same plan, videos and LeetCode links as the original page, rebuilt with a dark mobile-first UI and email sign-in so progress syncs between phone and PC.

Original plan and content: https://perryvegehan.github.io/PWP_2_Months/ (credit to its author; this tracker is independent and not affiliated).

## Stack
- Static frontend (`public/`) served by Cloudflare Workers assets
- `worker.js`: email + password auth (PBKDF2) and progress sync in Workers KV (free tier)
- Progress merges per item by newest timestamp, so offline ticks on one device never overwrite newer ticks on another

## Deploy
```
npx wrangler kv namespace create PWP_TRACKER   # put the id in wrangler.toml
npx wrangler deploy
```
