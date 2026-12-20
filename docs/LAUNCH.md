# LAUNCH — the shortest path to a live CRM

Three things to do, and only two of them need your account. Everything that can be
prepared in code has been prepared; nothing has been deployed.

---

## Step 1 — admin key in `.env` (2 minutes, your account)

Open `.env` in the repository root. It already contains the working database URL and
the browser-safe key. Add **one line**:

```dotenv
SUPABASE_SERVICE_ROLE_KEY=<copy from Supabase → Project Settings → API → service_role>
```

Why this one matters: without it, pages render but sign-in and every server action fail
with *"Missing Supabase environment variable(s): SUPABASE_SERVICE_ROLE_KEY"*. With it,
the whole CRM works — that is the only blocker left in the application code.

⚠️ This key bypasses row-level security. It goes in `.env` **only** (and in the host's
environment variables). It must never be committed, never be in a `VITE_` variable, and
never be built into the Android app. `.env.local` is git-ignored and already holds a copy
for local runs.

Check it worked:

```bash
npm run build:node && bash scripts/serve-local.sh
# open http://localhost:4100/api/public/health
# expect {"ok":true,"env":{...,"SUPABASE_SERVICE_ROLE_KEY":"set"}}
```

---

## Step 2 — host it (your account, ~10 minutes)

The build is a plain **Node server**: `.output/server/index.mjs` (96 KB entry, 25 MB with
assets), which starts with one command. Any Node host works. Two that need no DNS change:

### Option A — Render (recommended: free tier, one setting file)

1. Render → **New → Web Service** → connect `zhemondev-ctrl/winstonepulsecrm`.
2. Settings:
   - **Build command**: `npm ci && npm run build:node`
   - **Start command**: `node .output/server/index.mjs`
   - **Environment: Node 22**
3. Add environment variables (Settings → Environment):

   | Name | Value |
   | --- | --- |
   | `SUPABASE_URL` | `https://rdqtnggktqtoulrgcmkp.supabase.co` |
   | `SUPABASE_PUBLISHABLE_KEY` | the `sb_publishable_…` value from `.env` |
   | `SUPABASE_SERVICE_ROLE_KEY` | the service_role key (**mark as secret**) |
   | `NODE_ENV` | `production` |

   The `VITE_` values are already compiled into the bundle at build time, so nothing else
   is needed. The code also accepts `VITE_` spellings for the first two, so one
   configuration works for both halves.
4. Deploy. Then open `https://<service>.onrender.com/api/public/health` — it must say
   `"ok": true`. If not, it names the variable that is missing.
5. Supabase → **Authentication → URL Configuration → Redirect URLs**: add
   `https://<service>.onrender.com/**`. Leave the Site URL alone.

### Option B — Hostinger VPS (where `crm.winstonebd.com` already points)

```bash
git clone https://github.com/zhemondev-ctrl/winstonepulsecrm && cd winstonepulsecrm
npm ci && npm run build:node
# write the three variables into .env, then:
node --env-file=.env .output/server/index.mjs     # binds 0.0.0.0:4100
```

Then put nginx in front and point `crm.winstonebd.com` at it.

> **The complete kit for this path now exists:** `deploy/hostinger/README.md` — DNS
> record for `winflux.trendflux.space`, the systemd unit, an nginx block with TLS and the
> upload size the app needs, one-command deploy and `--rollback`, and
> `npm run verify:live` to prove all five pieces from any machine. It was exercised on a
> local build here; nginx and certbot themselves can only be checked on the server.

Note the current state:
**`crm.winstonebd.com` does not resolve at all** (checked today — no A record answer), so
DNS has to be fixed *before* the domain can work, whichever option you pick.

### Option C — Cloudflare Workers (the `winflux.trendflux.space` target)

`.github/workflows/deploy-cloudflare.yml` is ready and gated (manual trigger + typing
`DEPLOY`). It needs these repository secrets, names only:

`CLOUDFLARE_API_TOKEN`, `CLOUDFLARE_ACCOUNT_ID`, `VITE_SUPABASE_URL`,
`VITE_SUPABASE_PROJECT_ID`, `VITE_SUPABASE_PUBLISHABLE_KEY` — plus
`SUPABASE_URL` / `SUPABASE_PUBLISHABLE_KEY` / `SUPABASE_SERVICE_ROLE_KEY` as Worker
secrets (`npx wrangler secret put <NAME> --name winflux-crm`). Attach the hostname as a
**Custom Domain**, not a CNAME to `*.workers.dev` — the CNAME form never works.

> I tried adding a one-command Vercel target (`build:vercel`) and **removed it again**:
> nitro's vercel preset on this project emits `functions/__server.func` but no
> `.vercel/output/config.json` and no `.vc-config.json`, so the deploy would have failed
> at the first request. I would rather not hand you a path I could not verify. The Node
> server is the verified one.

---

## Step 3 — the team logs in (accounts already exist)

Twelve accounts exist and each was verified with a real password grant (`200` + access
token). Sign in at `/auth` with an **email, a phone number or an Employee ID**.

| Employee ID | Name | Email |
| --- | --- | --- |
| — | Winstone HQ (admin) | `hq@winflux.local` |
| WIN2601 | Mst. Soniya Yeasmin | `soniya.yeasmin@winflux.local` |
| WIN2602 | Mst. Nazrin Akter | `nazrin.akter@winflux.local` |
| WIN2603 | Srijonee Sarowar | `srijoneesarowar.win2603@winflux.local` |
| WIN2604 | Monisha Biswas | `monishabiswas.win2604@winflux.local` |
| WIN2605 | Debrobto Kumar Chakroborty | `debbrotokumarchakroborty.win2605@winflux.local` |
| WIN2606 | Elias Zahid | `eliaszahid.win2606@winflux.local` |
| WIN2607 | Nusrat Jahan | `nusrat.jahan@winflux.local` |
| WIN2608 | Rakib Hasan | `rakib.hasan@winflux.local` |
| WIN2609 | Farhana Akter | `farhana.akter@winflux.local` |
| WIN2610 | Tanvir Ahmed | `tanvir.ahmed@winflux.local` |
| WIN2611 | Shahriar Karim (team leader) | `shahriar.karim@winflux.local` |

Agent password `Winflux2026!` · HQ password `WinfluxHQ2026!`
**Change these before real staff use them.**

### The Android app

It is built against whichever URL you launch on, through `local.properties`:

```properties
CRM_BASE_URL=https://<your-live-url>
```

The default is now `https://winflux.trendflux.space`. A ready-to-install test APK is
produced by **Actions → Android test APK → Run workflow** (debug build, separate package
`com.winstone.connect.test`, installs beside the real app). The last three runs on this
branch all succeeded.

---

## What is already true (measured, not assumed)

| | |
| --- | --- |
| Build | `npm run build:node` exit 0 · `npm run build` (Worker) exit 0 · Node build dry-run deployable |
| Tests | 2,356 passed, 0 failed (CI: all 13 steps green, including the full type check) |
| Server boot | `/` `/desk` `/signin` `/hq` `/api/public/health` → 200 |
| Database | 158 tables + 2 views, 1,765 columns, 136 functions, 12 verified logins, RLS on every table |
| Security | 3 tables readable without signing in (public docs only); was 162 |
| Android | test APK workflow green on this branch |

## What I cannot do for you

- Create the Cloudflare/Render account or paste keys — those are your credentials.
- Change DNS for `crm.winstonebd.com` or `winflux.trendflux.space`.
- Approve the production deploy. Say the word after Step 1 and Step 2 and I will walk
  the deploy with you, step by step.
