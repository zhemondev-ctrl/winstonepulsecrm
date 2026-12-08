# Going live on Cloudflare Workers

The build already produces a Cloudflare Worker (`nitro` → `cloudflare-module`), so the
same artefact that CI proves in `web-ci.yml` is the thing that ships. Nothing here
rebuilds for a different target: a Node/Vercel build is not supported by the current
`@lovable.dev/vite-tanstack-config`, which only allows `cloudflare-module` or its own
fetch bundle.

**Status: not deployed yet.** No Cloudflare credentials exist for this repository, and
publishing is deliberately gated on the owner (see _Gate_ below).

---

## 1. What must be true before the first deploy

| Check                                                                    | Why it blocks                                                                                                                                                                                                                                                                                                       |
| ------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `npm ci && npm run build` exits 0                                        | CI does this on every push; a red run must not reach production                                                                                                                                                                                                                                                     |
| `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` are set as Worker secrets (the code also accepts the `VITE_` spellings for URL and public key, so one config works in both halves) | Without them every `/api/*` route answers 500. It answers _correctly_ (JSON, not HTML) but it answers 500                                                                                                                                                                                                           |
| The Supabase project has a schema **and data**                           | **Satisfied.** Verified 2026-12-08 against `rdqtnggktqtoulrgcmkp`: 158 public tables + 2 views, 1,765 columns, 136 functions, 10 realtime tables, 12 staff profiles with working passwords, and row level security with a policy on every table. (This line previously said "zero public tables"; that was true of the abandoned refs, not of this one.) |
| `crm.winstonebd.com` DNS is reachable                                    | The Worker needs a custom domain or route to be useful                                                                                                                                                                                                                                                              |
| Migration state reviewed                                                 | See §5 — the schema in the repo is not the schema in the database                                                                                                                                                                                                                                                   |

---

## 2. First deploy, step by step

```bash
# from the repository root, on the branch you intend to ship
npm ci
npm run build                     # must print BUILD_EXIT_CODE=0 equivalent: exit 0

npx wrangler login                # opens a browser; needs Cloudflare account access

# Worker name is chosen here and then referenced by the workflow
npx wrangler deploy \
  --config .output/wrangler.json \
  --name winflux-crm \
  --compatibility-flags nodejs_compat \
  --compatibility-date 2026-12-01
```

`nitro` writes `.output/wrangler.json`; if it is absent, create it:

```jsonc
{
  "name": "winflux-crm",
  "main": "server/index.mjs",
  "compatibility_date": "2026-12-01",
  "compatibility_flags": ["nodejs_compat"],
  "assets": { "directory": "public" },
}
```

`assets.directory` is what serves `/winstone-system-manual.pdf`, the icons and every
prerendered page. It is also why prerendering skips non-HTML files: Workers Assets
serves them, not the prerender server.

---

## 3. Secrets

Server-side values are read at runtime through `process.env`, so they are Worker
secrets, **not** build-time variables:

```bash
npx wrangler secret put SUPABASE_URL
npx wrangler secret put SUPABASE_SERVICE_ROLE_KEY
npx wrangler secret put ADMIN_PIN
# … and the rest of the non-VITE_ names in .env.example
```

Three `VITE_` values (`VITE_SUPABASE_URL`, `VITE_SUPABASE_PROJECT_ID`,
`VITE_SUPABASE_PUBLISHABLE_KEY`) are inlined into the browser bundle at build time, so
they must exist **when the build runs**, i.e. as GitHub Actions secrets or repository
variables — putting them in `wrangler secret put` will not reach the client.

That split is the single most common cause of a deploy that loads but cannot sign in.

---

## 4. Gate: deploys do not run on a push

`.github/workflows/deploy-cloudflare.yml` has no `push` trigger. It runs only via
`workflow_dispatch`, so publishing is a decision, not a side effect of merging.
Requirements are listed in the job; if `CLOUDFLARE_API_TOKEN` or
`CLOUDFLARE_ACCOUNT_ID` is missing the job fails early with a clear message rather than
half-deploying.

---

## 5. Database state — read before the first deploy

- Verified 2026-12-07 through the connected Supabase account, not inferred:

  | Project          | ref                    | Region         | Status           | Public tables | auth.users |
  | ---------------- | ---------------------- | -------------- | ---------------- | ------------- | ---------- |
  | Winstone OS      | `rdqtnggktqtoulrgcmkp` | ap-northeast-1 | `ACTIVE_HEALTHY` | **0**         | **0**      |
  | winstonepulsecrm | `rxgebnpepmpziynqbbgz` | ap-northeast-2 | `ACTIVE_HEALTHY` | **0**         | **0**      |

  db / rest / auth / pooler / storage are healthy; only `realtime` is UNHEALTHY.
  `list_migrations` is empty, so no migration was ever applied here.

- **Neither of these is a restore of production.** The ref the code points at
  (`siepfegeubbqwhodyxcg`) is not in this account's project list and `get_project`
  returns 403. Whether that project still holds the lead data is unknown from here
  and must be confirmed in the Supabase dashboard first. If it is empty too, filling
  a project from `drizzle/migrations` creates a new empty database — it does not
  bring any historical lead back.
- The repository carries migrations up to `0168`, and **none of them have been applied
  by this work**. The code runs against schema-as-code; the live database may differ.
  Do not apply migrations until someone has diffed them against the live schema and
  taken a backup.
- No verification of lead, account or call data has been possible, because the
  database is down. Claims about those tables would be guesses.

---

## 6. Rollback

Cloudflare keeps every deployment:

```bash
npx wrangler deployments list
npx wrangler rollback <deployment-id>    # or: npx wrangler rollback --message "…"
```

Rollback is instant and reverts code only. If a release also changed the database,
rolling back the Worker does not undo the migration — that needs a restore from the
backup taken in §5.

---

## 7. Custom domain

```bash
npx wrangler custom-domain attach crm.winstonebd.com   # requires the zone on Cloudflare
```

DNS must be proxied through Cloudflare for this. Until then the Worker answers on its
`*.workers.dev` hostname, which is enough to verify sign-in and the API before the
real domain moves.
