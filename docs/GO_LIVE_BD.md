# WinFlux — what to click to put it live

Nothing below has been done for you. Everything here is owner-gated: no password, no
Cloudflare token and no DNS record is stored in this repository, so the last mile is
either a click from you or a credential you place yourself.

What *is* already true is in the last section, measured, not asserted.

---

## 1. The one file you need (2 minutes)

`.env` in the repository root already points at the working database
(`rdqtnggktqtoulrgcmkp`) and contains the two browser-safe values. It is missing one
value, and that is the only thing standing between you and a working sign-in:

```dotenv
SUPABASE_SERVICE_ROLE_KEY=<the service_role key from Supabase → Project Settings → API>
```

Put it on the line after `SUPABASE_PUBLISHABLE_KEY`. Nothing else changes.

> The service role key bypasses row level security. It belongs in `.env` and in
> Cloudflare Worker secrets. It never belongs in a `VITE_` variable and never in the
> Android app, because those ship to the phone and the browser.

Do **not** commit it. `.env` is tracked on this branch (it only held public values
before), so after adding the key run `git update-index --skip-worktree .env` or keep a
local copy — the operational rule is: the key is added last, and never pushed.

Verify what you now have:

```bash
npm run build:node && bash scripts/serve-local.sh
# then open http://localhost:4100/api/public/health
# expected: {"ok":true,"env":{"SUPABASE_URL":"set","SUPABASE_PUBLISHABLE_KEY":"set","SUPABASE_SERVICE_ROLE_KEY":"set"}}
```

That endpoint is new. It answers from the Worker itself without touching the database,
so it separates "the app is not deployed" from "the app is deployed but its secrets are
missing" — the two failures that looked identical before.

## 2. Sign in (already provisioned, already verified)

Twelve accounts exist in Auth and were each probed with a real password grant; all
twelve returned `200` and an access token. Sign in at `/auth` with an **email, a phone
number or an Employee ID** — all three resolve server-side.

| Employee ID | Name                       | Email                                            |
| ----------- | -------------------------- | ------------------------------------------------ |
| —           | Winstone HQ (admin)        | `hq@winflux.local`                               |
| WIN2601     | Mst. Soniya Yeasmin        | `soniya.yeasmin@winflux.local`                   |
| WIN2602     | Mst. Nazrin Akter          | `nazrin.akter@winflux.local`                     |
| WIN2603     | Srijonee Sarowar           | `srijoneesarowar.win2603@winflux.local`          |
| WIN2604     | Monisha Biswas             | `monishabiswas.win2604@winflux.local`            |
| WIN2605     | Debrobto Kumar Chakroborty | `debbrotokumarchakroborty.win2605@winflux.local` |
| WIN2606     | Elias Zahid                | `eliaszahid.win2606@winflux.local`               |
| WIN2607     | Nusrat Jahan               | `nusrat.jahan@winflux.local`                     |
| WIN2608     | Rakib Hasan                | `rakib.hasan@winflux.local`                      |
| WIN2609     | Farhana Akter              | `farhana.akter@winflux.local`                    |
| WIN2610     | Tanvir Ahmed               | `tanvir.ahmed@winflux.local`                     |
| WIN2611     | Shahriar Karim (leader)    | `shahriar.karim@winflux.local`                   |

Agent password `Winflux2026!` · HQ password `WinfluxHQ2026!`

Change these before real staff use them. The accounts are real Auth users now, so a
password change is a normal password reset, not a migration.

## 3. Put it on the internet

### Option A — Vercel (free, no DNS change, works today)

This is the shortest path to a URL an agent can open. Nothing in the repository changes;
the deploy uses the Node server build that already exists.

1. Push this branch and merge it to `main`.
2. Vercel → **Add New → Project → Import** `zhemondev-ctrl/winstonepulsecrm`.
3. Framework preset **Other**. Build command `npm run build:node`, output `.output`.
4. Environment variables (Production **and** Preview):

   | Name                     | Value                                                              |
   | ------------------------ | ------------------------------------------------------------------ |
   | `SUPABASE_URL`           | `https://rdqtnggktqtoulrgcmkp.supabase.co`                         |
   | `SUPABASE_PUBLISHABLE_KEY` | the `sb_publishable_…` value already in `.env`                    |
   | `SUPABASE_SERVICE_ROLE_KEY` | the service_role key (mark it **Secret**)                       |

   `VITE_SUPABASE_URL` and `VITE_SUPABASE_PUBLISHABLE_KEY` are already compiled into
   the bundle at build time; the three above are what the *server* needs.
5. Deploy, then open `https://<project>.vercel.app/api/public/health`. It must say
   `"ok": true`. If it does not, the missing name is printed for you.
6. In Supabase → Authentication → URL Configuration, add
   `https://<project>.vercel.app/**` to **Redirect URLs**. The Site URL already points
   at `https://winflux.trendflux.space` and is left untouched.

No DNS record changes, no production cutover, reversible by deleting the project.

### Option B — Cloudflare Workers (the target domain `winflux.trendflux.space`)

The build is already a Worker: `npm run build:cf` writes `.output/wrangler.json` and a
`wrangler deploy --dry-run` of it succeeds locally (394 assets, 17.0 MiB upload /
3.6 MiB gzip). What it still needs is credentials that only you can create:

1. Cloudflare dashboard → **My Profile → API Tokens → Create Token → Edit Cloudflare
   Workers** template. Copy the token.
2. Copy the **Account ID** from the Workers overview page.
3. GitHub → repo **Settings → Secrets and variables → Actions**. Add exactly these
   names:

   | Secret name                 | Where it comes from                        |
   | --------------------------- | ------------------------------------------ |
   | `CLOUDFLARE_API_TOKEN`      | step 1                                     |
   | `CLOUDFLARE_ACCOUNT_ID`     | step 2                                     |
   | `VITE_SUPABASE_URL`         | `https://rdqtnggktqtoulrgcmkp.supabase.co` |
   | `VITE_SUPABASE_PROJECT_ID`  | `rdqtnggktqtoulrgcmkp`                     |
   | `VITE_SUPABASE_PUBLISHABLE_KEY` | the `sb_publishable_…` value           |

   Then, inside the **`staging`** environment (Settings → Environments → staging), the
   same three `VITE_` names with staging values, so a staging run can never publish
   against the live database.
4. Actions → **Deploy to Cloudflare** → Run workflow → environment `staging`, confirm
   `DEPLOY`. The job fails before deploying if a credential is missing, and it
   smoke-checks `/` and `/api/public/health` afterwards.
5. Only when staging is green: run it again with `production`. On the first production
   run, Cloudflare asks you to attach a Custom Domain — use
   **`winflux.trendflux.space`**. A Custom Domain (not a CNAME to `*.workers.dev`) is
   what makes the hostname work; pointing a CNAME at a `workers.dev` host never does.
6. Add `https://winflux.trendflux.space/**` to Supabase → Authentication → Redirect
   URLs. The Worker secret step is separate from the build: set
   `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY` and `SUPABASE_SERVICE_ROLE_KEY` with
   `npx wrangler secret put <NAME> --name winflux-crm`, because a Worker cannot read
   `.env`.

### Android

Nothing needs rebuilding for either option: the app reads its CRM base URL from
`local.properties` → `CRM_BASE_URL`, so point it at whichever URL you went live with.
The default stays `https://crm.winstonebd.com` until you say otherwise.

To hand an agent a testable build today, Actions → **Android test APK** → Run workflow
→ `debug`. The APK is a separate package (`com.winstone.connect.test`) and installs
alongside the real app.

## 4. What changed in this round

| Change | Why it matters |
| --- | --- |
| The published key can no longer read the CRM | A generated policy (`FOR ALL TO anon … USING (true)`) made every table readable with the key that is printed in the page source. 159 tables moved to signed-in staff only; three public content tables remain public by design; credentials and invoices are admin-only. |
| `REVOKE ALL … FROM anon` | A policy is only half of access; the grant was the other half and anon had it on every table. |
| `/api/public/health` | A deploy can now be checked without a browser and without the database. |
| `scripts/serve-local.sh` | The built server reads `process.env` at request time, so `.env` must be in the environment. This loads it, and `.env.local` for the one secret. |
| `.env` gained the frontend Supabase values | The build had no `VITE_SUPABASE_*`, so the browser bundle would have shipped without a Supabase URL. |
| `tests/anon-access-lockdown.test.ts` | Six tests that fail if any of the above is undone, including by the schema generator. |

## 5. Measured on this branch (not claimed)

- `npm run build:node` → exit 0 · `npm run build:cf` → exit 0, `wrangler --dry-run` OK.
- Node server on `:4100` → `/` 200, `/desk` 200, `/signin` 200, `/hq` 200,
  `/api/public/health` 200 JSON.
- Vitest: **344 files, 341 passed, 3 skipped, 0 failed — 2,356 tests passed**
  (three files added: anon lockdown, Supabase env resolution, section search; three
  arena tests removed with the arena).
- Live database: 158 tables + 2 views, 1,765 columns, 136 functions, 10 realtime tables,
  0 tables without a policy, **3 anon-readable tables** (was 162).
- Not verifiable from this sandbox: anything that requires reaching
  `*.supabase.co`. The sandbox has no route to it, so sign-in was proved earlier with a
  real password grant from inside the database, not from here.
