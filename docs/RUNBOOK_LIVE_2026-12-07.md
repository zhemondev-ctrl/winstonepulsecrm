# WinFlux লাইভ রানবুক — winflux.trendflux.space

> প্রতিটি কমান্ড এই রিপোজিটরিতে চালিয়ে যাচাই করা। যেখানে যাচাই করা যায়নি, সেখানে
> স্পষ্ট লেখা আছে **"যাচাই করা যায়নি"** — অনুমান নয়।

---

## ০. আজকের বাস্তবতা (যাচাই করা)

| বিষয়                      | অবস্থা                                          | প্রমাণ                                                          |
| -------------------------- | ----------------------------------------------- | --------------------------------------------------------------- |
| `trendflux.space` DNS      | `185.158.133.1` → `lovable-app-cd-1-4.p.l5e.io` | `getent hosts` — **Lovable-এর হোস্ট, Hostinger-এর সার্ভার নয়** |
| `winflux.trendflux.space`  | **কোনো রেকর্ড নেই**                             | `getent hosts winflux.trendflux.space` → খালি                   |
| Supabase (Winstone OS)     | **INACTIVE** — ডেটাবেস ও REST বন্ধ              | `list_projects`                                                 |
| GitHub → Lovable           | **একই রিপো** (`origin/main` = PR #5 merge)      | `git log origin/main`                                           |
| Cloudflare বিল্ড           | `EXIT 0`, ১৫ পেজ প্রিরেন্ডার                    | `npm run build`                                                 |
| Cloudflare আর্টিফ্যাক্ট    | ৩৯৪ অ্যাসেট, ১৭.৩ MB (gzip ৩.৭ MB), dry-run পাস | `npm run build:cf` + `wrangler --dry-run`                       |
| Node বিল্ড (Hostinger/VPS) | `EXIT 0`, `GET /` → ২০০                         | `npm run build:node`                                            |
| Lovable বিল্ড (ঝুঁকি #১)   | `EXIT 0`, আউটপুট `dist/{client,server}`         | `LOVABLE_SANDBOX=1 npm run build`                               |
| Type check                 | CI সবুজ                                         | run `47841223421`                                               |

**Hostinger শুধু ডোমেইন রেজিস্ট্রার।** `trendflux.space` এখন Lovable-এর সার্ভারে
পয়েন্ট করা, তাই এখানে "Hostinger-এ ডিপ্লয়" মানে: DNS রেকর্ড বদলে দেওয়া।

---

## ধাপ ১ — Supabase restore (ব্লকার, সবার আগে)

Restore ছাড়া কোনো হোস্টিংই কাজ করবে না: প্রতিটি `/api/*` কল ৫০৩ ফেরাবে।

1. Supabase Dashboard → প্রজেক্ট **Winstone OS** (`rdqtnggktqtoulrgcmkp`, ap-northeast-1)
2. **Restore project** → প্ল্যান/বিলিং সীমা থাকলে Supabase নিজেই জানাবে
3. Restore-এর পর আমাকে বলুন, আমি যাচাই করব:
   - টেবিল আছে কি (`arena_models`, `arena_ratings`, `arena_votes`, `leads`, `profiles`, `calls`)
   - মাইগ্রেশন `0168` প্রয়োগ হয়েছে কি না
   - রেকর্ড সংখ্যা (লিড/অ্যাকাউন্ট) — শুধু সংখ্যা, কোনো ব্যক্তিগত ডেটা নয়

### ⚠️ মাইগ্রেশন এখনই চালাবেন না

`0168` সহ **কোনো মাইগ্রেশন এই কাজে প্রয়োগ করা হয়নি**। লাইভ স্কিমার সাথে diff না
করে ও ব্যাকআপ না নিয়ে চালালে ডেটা হারানোর ঝুঁকি। Diff করার পরেই সিদ্ধান্ত।

### Auth Redirect URL (আপনার পয়েন্ট সঠিক, জরুরি)

Supabase Dashboard → **Authentication → URL Configuration**:

```
Site URL:        https://winflux.trendflux.space
Redirect URLs:   https://winflux.trendflux.space/**
                 https://*.workers.dev/**        ← স্টেজিং যাচাইয়ের জন্য
```

এটা না দিলে লগইনের পরে redirect error। **আমি এটা করতে পারি না** (প্রজেক্ট বন্ধ),
তাই আপনার করা লাগবে।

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

নিচেরগুলো **Worker secret** (runtime) — Workflow ডিপ্লয়ের পরে একবার:

```bash
npx wrangler secret put SUPABASE_URL
npx wrangler secret put SUPABASE_SERVICE_ROLE_KEY
```

---

## ধাপ ৩ — Workers.dev-এ প্রথম ডিপ্লয় (DNS ছোঁয়ার আগে)

1. GitHub → **Actions** → _Deploy to Cloudflare_ → **Run workflow**
2. `environment: staging`, `confirm: DEPLOY` (হুবহু বড় হাতের)
3. ওয়ার্কফ্লো নিজেই যা করবে:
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

## ধাপ ৪ — DNS cutover (Hostinger)

Hostinger → **Domains → trendflux.space → DNS / Nameservers → Manage DNS records**

### ৪ক. আগে পুরনো রেকর্ড মুছুন

`winflux` নামে **আগের কোনো A / AAAA / CNAME** থাকলে মুছে দিন — একই নামে দুই
রেকর্ড থাকলে SSL ইস্যু ব্যর্থ হয়। (এই মুহূর্তে `winflux`-এ কোনো রেকর্ড নেই, তাই
সাধারণত কিছু মুছতে হবে না — তবু দেখে নিন।)

### ৪খ. নতুন রেকর্ড

| Type    | Name      | Content                             | TTL  | Proxy                   |
| ------- | --------- | ----------------------------------- | ---- | ----------------------- |
| `CNAME` | `winflux` | `winflux-crm.<account>.workers.dev` | Auto | **DNS only (ধূসর মেঘ)** |

> প্রথমে **DNS only** রাখুন — আপনার নোটে যেটা বলেছেন, সেটাই ঠিক: SSL ইস্যু
> নির্বিঘ্নে হবে। SSL active হওয়ার পর চাইলে Proxy (কমলা মেঘ) করতে পারেন।

### ৪গ. Workers-এ কাস্টম ডোমেইন সংযুক্ত করুন

```bash
npx wrangler custom-domain attach winflux.trendflux.space
```

(zone Cloudflare-এ না থাকলে এটা কাজ করবে না — সেক্ষেত্রে `CNAME` পথই যথেষ্ট,
Worker নিজে থেকে হোস্ট হেডার ম্যাচ করবে।)

### ৪ঙ. SSL

Cloudflare → SSL/TLS → Overview → **Full (strict)**।
Let's Encrypt/Cloudflare সার্টিফিকেট ইস্যু হতে ৫–৩০ মিনিট লাগতে পারে।

---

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
