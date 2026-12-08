# WinFlux লাইভ রানবুক — winflux.trendflux.space

> প্রতিটি কমান্ড এই রিপোজিটরিতে চালিয়ে যাচাই করা। যেখানে যাচাই করা যায়নি, সেখানে
> স্পষ্ট লেখা আছে **"যাচাই করা যায়নি"** — অনুমান নয়।

---

## ০. আজকের বাস্তবতা (যাচাই করা)

| বিষয়                      | অবস্থা                                                | প্রমাণ                                                          |
| -------------------------- | ----------------------------------------------------- | --------------------------------------------------------------- |
| `trendflux.space` DNS      | `185.158.133.1` → `lovable-app-cd-1-4.p.l5e.io`       | `getent hosts` — **Lovable-এর হোস্ট, Hostinger-এর সার্ভার নয়** |
| `winflux.trendflux.space`  | **কোনো রেকর্ড নেই**                                   | `getent hosts winflux.trendflux.space` → খালি                   |
| Supabase (Winstone OS)     | **ACTIVE**, কিন্তু `public` স্কিমা **খালি** (০ টেবিল) | `list_projects`, `execute_query`                                |
| GitHub → Lovable           | **একই রিপো** (`origin/main` = PR #5 merge)            | `git log origin/main`                                           |
| Cloudflare বিল্ড           | `EXIT 0`, ১৫ পেজ প্রিরেন্ডার                          | `npm run build`                                                 |
| Cloudflare আর্টিফ্যাক্ট    | ৩৯৪ অ্যাসেট, ১৭.৩ MB (gzip ৩.৭ MB), dry-run পাস       | `npm run build:cf` + `wrangler --dry-run`                       |
| Node বিল্ড (Hostinger/VPS) | `EXIT 0`, `GET /` → ২০০                               | `npm run build:node`                                            |
| Lovable বিল্ড (ঝুঁকি #১)   | `EXIT 0`, আউটপুট `dist/{client,server}`               | `LOVABLE_SANDBOX=1 npm run build`                               |
| Type check                 | CI সবুজ                                               | run `47841223421`                                               |

**Hostinger শুধু ডোমেইন রেজিস্ট্রার।** `trendflux.space` এখন Lovable-এর সার্ভারে
পয়েন্ট করা, তাই এখানে "Hostinger-এ ডিপ্লয়" মানে: DNS রেকর্ড বদলে দেওয়া।

---

## ধাপ ১ — Supabase: যাচাই হয়েছে, কিন্তু **ডেটা নেই** (ব্লকার)

২০২৬-১২-০৭-এ কানেক্টেড Supabase অ্যাকাউন্ট দিয়ে সরাসরি যাচাই করা হয়েছে:

| প্রজেক্ট         | ref                    | রিজিয়ন        | স্ট্যাটাস        | পাবলিক টেবিল | auth.users |
| ---------------- | ---------------------- | -------------- | ---------------- | ------------ | ---------- |
| Winstone OS      | `rdqtnggktqtoulrgcmkp` | ap-northeast-1 | `ACTIVE_HEALTHY` | **০**        | **০**      |
| winstonepulsecrm | `rxgebnpepmpziynqbbgz` | ap-northeast-2 | `ACTIVE_HEALTHY` | **০**        | **০**      |

- db / rest / auth / pooler / storage — **সবই healthy**; শুধু `realtime` UNHEALTHY।
- `auth` স্কিমায় ২৭টি টেবিল আছে (Supabase-এর নিজের), `public`-এ **একটিও নেই**।
- `list_migrations` → `[]`। অর্থাৎ কোনো মাইগ্রেশন কখনো প্রয়োগ হয়নি।

### আসল প্রোডাকশন প্রজেক্ট অন্য একটি

কোডে (`supabase/config.toml`, `.lovable/mcp/manifest.json`) প্রোডাকশন ref
**`siepfegeubbqwhodyxcg`**। এই অ্যাকাউন্ট থেকে সেটিতে **অ্যাক্সেস নেই** —
`get_project` → `403`, `list_projects`-এও নেই। এই দুটো নতুন প্রজেক্ট ওটার
restore নয়; দুটোই খালি।

### তাই পরের পদক্ষেপ (আপনার সিদ্ধান্ত)

1. **প্রথমে প্রমাণ করুন** `siepfegeubbqwhodyxcg`-এ ডেটা জীবিত আছে কি না —
   ওই org-এ অ্যাক্সেস আছে এমন অ্যাকাউন্ট Supabase-এ কানেক্ট করুন, অথবা
   Dashboard-এ নিজে দেখে বলুন `leads`/`profiles`-এ রেকর্ড আছে কি না।
2. **যদি ডেটা থাকে** → ওই প্রজেক্টই আগে restore করুন; নতুন কিছু বানাবেন না।
   তারপর স্কিমা diff করে দেখব।
3. **যদি ডেটা না থাকে** → এই দুটো খালি প্রজেক্টের একটিতে `drizzle/migrations`
   (১৬৯টি ফাইল, ০০০০→০১৬৮ ক্রমে) প্রয়োগ করতে হবে। এটা একটা **নতুন ডেটাবেস
   তৈরি**, restore নয় — এবং এতে **কোনো লিড ডেটা ফিরবে না**। আলাদা অনুমোদন লাগবে।

> ⚠️ আমি কোনো মাইগ্রেশন প্রয়োগ করিনি — আপনি আগেই বলেছিলেন migration প্রয়োগের
> আগে থামতে। স্কিমা এখনো খালি।

### ⚠️ মাইগ্রেশন এখনই চালাবেন না

`0168` সহ **কোনো মাইগ্রেশন এই কাজে প্রয়োগ করা হয়নি**। লাইভ স্কিমার সাথে diff না
করে ও ব্যাকআপ না নিয়ে চালালে ডেটা হারানোর ঝুঁকি। Diff করার পরেই সিদ্ধান্ত।

### Auth Redirect URL (সংশোধিত — wildcard নয়)

**নিয়ম:** শুধু সেই hostname-গুলো, যা আসলে ব্যবহার হবে। `https://*.workers.dev/**`
জাতীয় wildcard **দেবেন না** — ওই Worker hostname-এ যার খুশি callback বানাতে পারবে।

```
Site URL:                    https://crm.winstonebd.com      ← অপরিবর্তিত, ছোঁবেন না
Additional Redirect URLs:
  https://winflux-crm.<account>.workers.dev/auth             ← স্টেজিং যাচাই
  https://winflux.trendflux.space/auth                       ← কাটওভারের পর
```

Worker hostname কাটওভারের আগে জানা যায় না বলে **প্রথম ডিপ্লয়ের পরে** ওই একটি
সুনির্দিষ্ট URL যোগ করুন (wildcard দিয়ে "সুবিধা" নেবেন না)।

> **স্তরের নিয়ম:** আজকের ডিপ্লয় কেবল স্টেজিং। `Site URL` বদলাবেন **কাটওভার
> সফল হওয়ার পরে**, এবং তখন পুরনো URL-টা Redirect তালিকায় **রেখে** দিন — নইলে
> পুরনো ডোমেইনের বুকমার্ক/অ্যাপ থেকে লগইন ভাঙবে।

---

## ধাপ ২ — GitHub Secrets

Settings → Secrets and variables → Actions → **New repository secret**

| নাম                             | কোথা থেকে                                                                 | কে দেবে |
| ------------------------------- | ------------------------------------------------------------------------- | ------- |
| `CLOUDFLARE_API_TOKEN`          | Cloudflare → My Profile → API Tokens → _Edit Cloudflare Workers_ টেমপ্লেট | আপনি    |
| `CLOUDFLARE_ACCOUNT_ID`         | Cloudflare → Workers & Pages → ডান পাশে Account ID                        | আপনি    |
| `VITE_SUPABASE_URL`             | `https://<ref>.supabase.co`                                               | আপনি    |
| `VITE_SUPABASE_PROJECT_ID`      | প্রজেক্ট ref                                                              | আপনি    |
| `VITE_SUPABASE_PUBLISHABLE_KEY` | Supabase → Settings → API → publishable key                               | আপনি    |

> `VITE_*` তিনটি **বিল্ডের সময়** বান্ডলে ঢোকে। Worker secret হিসেবে পরে দিলে
> অ্যাপ লোড হবে কিন্তু লগইন কাজ করবে না — এটাই সবচেয়ে সাধারণ ভুল ডিপ্লয়।

**Staging-এর Worker আলাদা।** `write-wrangler-config.mjs` ডিফল্ট নাম `winflux-crm`;
ওয়ার্কফ্লো `environment: staging` পেলে `--name winflux-crm-staging` (আসলে
`WORKER_NAME` env দিয়ে) বানায়। ফলে staging রান production-এর Worker **কখনো
overwrite করবে না** — এটা আগে ছিল, এখন ঠিক করা হয়েছে।

**Staging-এর ভেরিয়েবল দিতে হবে GitHub Environment level-এ** (Settings →
Environments → `staging` → Environment secrets)। একই নাম বসালে repo-level
secret-কে ছাপিয়ে যাবে, তাই production Supabase আর staging Supabase আলাদা থাকবে:

| Environment `staging`-এ যে নামগুলো বসাতে হবে | মান কোথা থেকে                                  |
| -------------------------------------------- | ---------------------------------------------- |
| `VITE_SUPABASE_URL`                          | staging প্রজেক্টের `https://<ref>.supabase.co` |
| `VITE_SUPABASE_PROJECT_ID`                   | staging প্রজেক্ট ref                           |
| `VITE_SUPABASE_PUBLISHABLE_KEY`              | staging → Settings → API                       |

`CLOUDFLARE_*` দুটো repo-level-ই থাকতে পারে (একই account)। `production`
Environment-এ কিছু না বসালে repo-level মানই ব্যবহৃত হবে — অর্থাৎ বর্তমান আচরণ
অপরিবর্তিত।

নিচেরগুলো **Worker secret** (runtime) — Workflow ডিপ্লয়ের পরে একবার:

```bash
npx wrangler secret put SUPABASE_URL
npx wrangler secret put SUPABASE_SERVICE_ROLE_KEY
```

---

## ধাপ ৩ — Workers.dev-এ প্রথম ডিপ্লয় (DNS ছোঁয়ার আগে)

1. GitHub → **Actions** → _Deploy to Cloudflare_ → **Run workflow**
2. `environment: staging`, `confirm: DEPLOY` (হুবহু বড় হাতের)
3. ওয়ার্কফ্লো নিজেই যা করবে (Worker নাম `winflux-crm-staging`):
   - `npm ci` (npm, bun নয় — ডিপ্লয়ের টার্গেট npm ট্রি)
   - `npm run build:cf` → `.output/wrangler.json` লিখে
   - `wrangler deploy --dry-run` → আর্টিফ্যাক্ট ডিপ্লয়যোগ্য কি না প্রমাণ
   - আসল deploy
   - **Smoke check** — `/` → ২০০, এবং `/api/...` → `application/json`
     (HTML এলে ফেইল, কারণ ওটাই Android ক্র্যাশের কারণ ছিল)

সফল হলে আউটপুটে `https://winflux-crm.<account>.workers.dev` পাবেন — **এই URL
লগইন সহ যাচাই করুন**, DNS এখনো ছোঁবেন না।

লোকালি পুরোটা আগে দেখতে চাইলে:

```bash
npm run build:cf
npx wrangler@4 deploy --config .output/wrangler.json --dry-run   # ক্রেডেনশিয়াল লাগে না
```

---

## ধাপ ৪ — Custom Domain (সংশোধিত: সরাসরি CNAME যথেষ্ট **নয়**)

### ❌ আগের ভুল (এই রানবুকের প্রথম সংস্করণে ছিল)

> "Hostinger-এ `CNAME winflux → workers.dev` বসালেই Custom Domain কাজ করবে"

**ভুল।** Cloudflare-এর ডকুমেন্টেশন অনুযায়ী Custom Domain-এর পূর্বশর্ত:

> _"To add a Custom Domain, you must have: 1. **An active Cloudflare zone.** 2. A Worker to invoke."_

Custom Domain থাকলে **Cloudflare নিজেই** DNS রেকর্ড ও সার্টিফিকেট বানায়। হাতে
CNAME বসানোর দরকার নেই — বরং ক্ষতিকর।

### 📍 এই মুহূর্তে যাচাই করা DNS

| রেকর্ড                    | মান                                             | অর্থ                                                |
| ------------------------- | ----------------------------------------------- | --------------------------------------------------- |
| `NS trendflux.space`      | `pixel.dns-parking.com`, `byte.dns-parking.com` | **Hostinger-এর ডিএনএস** (Hostinger Operations, UAB) |
| `A trendflux.space`       | `185.158.133.1` → `lovable-app-cd-1-4.p.l5e.io` | Lovable-এর হোস্ট                                    |
| `A www.trendflux.space`   | `185.158.133.1`                                 | একই                                                 |
| `winflux.trendflux.space` | **কোনো রেকর্ড নেই**                             | যোগ করতে হবে                                        |

অর্থাৎ zone এখন **Cloudflare-এ নেই** → Custom Domain এখনই সংযুক্ত করা যাবে না।

### ✅ পছন্দ — দুটি, একটি বেছে নিন

#### পথ A: zone Cloudflare-এ আনুন (Custom Domain পাওয়ার একমাত্র পথ)

1. Cloudflare → **Add a site** → `trendflux.space` (Free প্ল্যান যথেষ্ট)
2. Cloudflare দুটি nameserver দেবে
3. **Hostinger hPanel → Domains → trendflux.space → Nameservers → Change**
   → Cloudflare-এর দুটি NS বসান
4. অপেক্ষা (সাধারণত ১–২৪ ঘণ্টা) → Cloudflare-এ zone **Active** হবে
5. তারপর **শুধু একটি কমান্ড**:
   ```bash
   npx wrangler custom-domain attach winflux.trendflux.space
   ```
   Cloudflare নিজেই DNS রেকর্ড + সার্টিফিকেট বানাবে। হাতে কিছু লিখবেন না।

> ⚠️ **সতর্কতা:** NS বদলালে `trendflux.space` ও `www`-এর বর্তমান Lovable
> পয়েন্টিংও Cloudflare-এ পুনরায় তৈরি করতে হবে। Lovable যে A/CNAME মান দেয়, সেটা
> আগে লিখে রাখুন — নইলে মূল সাইট বন্ধ হয়ে যেতে পারে।

#### পথ B: DNS Hostinger-এই রাখুন, Custom Domain ব্যবহার করবেন না

Zone না সরিয়ে শুধু subdomain চালাতে চাইলে:

| Type    | Name      | Value                               | Proxy    |
| ------- | --------- | ----------------------------------- | -------- |
| `CNAME` | `winflux` | `winflux-crm.<account>.workers.dev` | DNS only |

এতে SSL Hostinger/Cloudflare-এর সাধারণ সার্টিফিকেটে হবে, Worker-এর
**Advanced Certificate পাবেন না**। `wrangler custom-domain attach` **কাজ করবে না**।
সুবিধা: মূল site-এ ঝুঁকি শূন্য।

**সুপারিশ:** প্রথমে পথ B দিয়ে subdomain লাইভ করুন (শূন্য ঝুঁকি, আজই সম্ভব),
তারপর সময় নিয়ে পথ A-তে যান।

## ধাপ ৫ — কাটওভারের পরে যাচাই (আমি করব)

আপনি বললেই আমি চালাব:

| পরীক্ষা                                               | কী প্রমাণ করে                  |
| ----------------------------------------------------- | ------------------------------ |
| `curl -I https://winflux.trendflux.space`             | DNS + SSL                      |
| `<title>` পড়া                                        | WinFlux ব্র্যান্ড লাইভ         |
| `/api/public/arena/leaderboard` → `application/json`  | env + DB + JSON কন্ট্রাক্ট     |
| `/winstone-system-manual.pdf` → `200 application/pdf` | Assets সার্ভ হচ্ছে             |
| লগইন → redirect                                       | Supabase URL configuration ঠিক |

আমি যাচাই করতে পারব না: অ্যান্ড্রয়েডে আসল কল, WhatsApp পাঠানো, ডেটা সঠিকতা —
এগুলো ব্যক্তিগত ডিভাইস/অ্যাকাউন্ট ছাড়া প্রমাণ করা যায় না।

---

## বিকল্প: Hostinger VPS-এ Node (Cloudflare না চাইলে)

প্রয়োজন হবে Hostinger VPS বা Cloud, **কেনা লাগবে** — কারণ Hostinger-এর শেয়ার্ড
হোস্টিং Node অ্যাপ চালায় না।

```bash
# সার্ভারে
git clone https://github.com/zhemondev-ctrl/winstonepulsecrm.git
cd winstonepulsecrm
# .env তৈরি করুন (non-VITE_ মানগুলো)
npm ci && npm run build:node
node .output/server/index.mjs          # পোর্ট 3000
```

systemd + nginx রিভার্স প্রক্সি + `certbot` লাগবে। **এটি যাচাই করা হয়নি** —
শুধু বিল্ড ও লোকাল রান যাচাই করেছি (`GET /` → ২০০)।

---

## রোলব্যাক

```bash
npx wrangler deployments list
npx wrangler rollback <deployment-id>
```

কোড ফেরে, **ডেটাবেস ফেরে না** — মাইগ্রেশন হলে ব্যাকআপ থেকে restore লাগবে।

---

## ক্রম (আপনি যা করবেন, এই ক্রমে)

1. **Supabase restore** → আমাকে বলুন → আমি টেবিল/মাইগ্রেশন যাচাই করি
2. **Auth redirect URL** যোগ করুন
3. **GitHub secrets** ৫টি দিন
4. Actions → Deploy (staging, `DEPLOY`) → workers.dev URL-এ লগইন যাচাই
5. Hostinger-এ `CNAME winflux` → DNS only
6. আমাকে বলুন → আমি ৫টি যাচাই চালাই
7. SSL Full (strict) → লাইভ

---

## যা এখনো প্রমাণ হয়নি (সৎ তালিকা)

- কোনো **LLM কল** কখনো হয়নি অ্যারিনায় — শুধু ইউনিট টেস্ট
- **মাইগ্রেশন ০১৬৮** প্রয়োগ হয়নি; লাইভ স্কিমার সাথে মেলানো হয়নি
- **কোনো লিড/অ্যাকাউন্ট/কল ডেটা** যাচাই হয়নি — ডেটাবেস বন্ধ ছিল
- **অ্যান্ড্রয়েড APK** কম্পাইল হয়েছে (CI), কিন্তু আসল ডিভাইসে ইনস্টল/কল যাচাই নয়
- Worker **আসলে ডিপ্লয় হয়নি** — শুধু `--dry-run` পাস করেছে

---

## Worker সীমা — মাপা মান (Cloudflare ডকুমেন্টেশন, ২০২৬-১২-০৭ পঠিত)

> সূত্র: developers.cloudflare.com/workers/platform/limits/ ও changelog 2026-09-04

| সীমা                       | Free                   | Paid          | **আমাদের মান**              | রায়              |
| -------------------------- | ---------------------- | ------------- | --------------------------- | ----------------- |
| Worker সাইজ (uncompressed) | 64 MiB                 | 64 MiB        | **16.9 MiB** (Total Upload) | ✅ আরামে ফিট      |
| ~~compressed 3 MB~~        | **২০২৬-০৯-০৪-এ বাতিল** | —             | gzip 3.58 MiB               | ✅ আর সীমা নয়    |
| Static assets/version      | 20,000                 | 100,000       | **394**                     | ✅                |
| একক অ্যাসেট                | 25 MiB                 | 25 MiB        | **0.74 MiB**                | ✅                |
| **CPU time/অনুরোধ**        | **10 ms**              | 30 s (ডিফল্ট) | **মাপা হয়নি**              | ⚠️ **মূল ঝুঁকি**  |
| অনুরোধ/দিন                 | 100,000                | সীমাহীন       | অজানা                       | ⚠️                |
| Subrequests/অনুরোধ         | 50                     | 10,000        | সাধারণত ১–৩                 | ✅                |
| Env vars + secrets         | 64                     | 128           | **63 documented**           | ⚠️ সীমার খুব কাছে |
| Cron triggers              | 5                      | 250           | 0 (এখনো)                    | ✅                |
| Startup time               | 1 s                    | 1 s           | মাপা হয়নি                  | ⚠️                |

### ⚠️ সবচেয়ে বড় প্রযুক্তিগত ঝুঁকি: **CPU ১০ ms (Free)**

Cloudflare নিজেই বলে: _"Heavier workloads that handle authentication, server-side
rendering, or parse large payloads typically use 10-20 ms."_ আমাদের অ্যাপ **দুটোই
করে** — Supabase session যাচাই + React SSR (১৪২টি রুট/সার্ভার-ফাংশন এন্ট্রি)।

**অর্থাৎ Free প্ল্যানে লোডে Error 1102 ("Worker exceeded resource limits") আশা করা
উচিত।** মাপা হয়নি, কারণ Worker আসলে ডিপ্লয় হয়নি। প্রথম স্টেজিং ডিপ্লয়ের পরেই
এই সংখ্যাটা দেখা যাবে:

```bash
npx wrangler tail winflux-crm --format pretty   # CPU time per request দেখুন
```

Dashboard → Workers → Metrics → Errors → **Invocation Statuses** → CPU time।

**সুপারিশ:** Workers **Paid ($5/মাস)** ধরে নিন, অথবা কমপক্ষে প্রথম সপ্তাহ CPU
মেট্রিক দেখে সিদ্ধান্ত নিন। এটি কেনার সিদ্ধান্ত আপনার — আমি কিনব না।

### ⚠️ Env vars ৬৩টি vs Free সীমা ৬৪

সীমার মাত্র ১টি জায়গা বাকি। সব ৬৩টি Worker-এ দিলে একটা নতুন variable যোগ করলেই
ডিপ্লয় আটকে যাবে। 실제로 কোনগুলো লাগে তা বাছাই করা দরকার (অনেকগুলো ঐচ্ছিক
ইন্টিগ্রেশন — WhatsApp/Meta/Appwrite/N8N)। এটা এখনো করা হয়নি।
