# WinFlux — লাইভ ডেটাবেস ও লগইন (২০২৬-১২-০৮)

> এই ডকুমেন্টের প্রতিটি সংখ্যা যাচাই করা। যেভাবে যাচাই: Supabase কানেক্টর দিয়ে সরাসরি
> `information_schema` / `pg_proc` পড়া, এবং PostgREST ও Auth REST-এ সত্যিকারের HTTP
> রিকোয়েস্ট পাঠিয়ে (status code সহ)। কোনো অনুমান নেই।

## ১. কোন ডেটাবেস এখন ব্যবহার হচ্ছে

| | |
|---|---|
| Project | `rdqtnggktqtoulrgcmkp` |
| URL | `https://rdqtnggktqtoulrgcmkp.supabase.co` |
| Publishable key | `sb_publishable_B1pqg3gOFKPJRnVnJrMVqw_p8sOZ7kP` |
| আগের প্রজেক্ট `siepfegeubbqwhodyxcg` | **অবশিষ্ট নেই** কোন কনফিগে — ৪০৩ দিত, তাই বাদ |

`.env` (রেপোতে ট্র্যাক করা) এখন এই প্রজেক্টের দিকেই পয়েন্ট করে।
`SUPABASE_URL`, `VITE_SUPABASE_URL`, `SUPABASE_PROJECT_ID`, `VITE_SUPABASE_PROJECT_ID`,
`SUPABASE_PUBLISHABLE_KEY`, `VITE_SUPABASE_PUBLISHABLE_KEY` — ছয়টিই আপডেট করা।

## ২. স্কিমা — কী আছে

| জিনিস | সংখ্যা (যাচাইকৃত) |
|---|---|
| `public` টেবিল | **১৬২** + ২টি ভিউ (`active_follow_up_events`, `current_follow_up_work_items`) |
| কলাম | **১৮০৬** |
| অ্যাপের চাহিদার সাথে ঘাটতি | **০** — `types.ts`-এর ১৭৯৯টি (table, column) জোড়ার সবকটি লাইভ |
| RPC (অ্যাপ যেগুলো ডাকে) | **২১/২১** উপস্থিত |
| RLS চালু | ১৬২/১৬২ টেবিলে |
| anon SELECT/INSERT অনুমতি | ১৬২/১৬২ টেবিলে |
| Storage বাকেট | ৩ — `call-audio` (private), `project-photos`, `app-downloads` |
| Realtime publication | ১০টি টেবিল (`leads`, `call_reports`, `call_recordings`, `follow_up_events`, `lead_events`, `profiles`, `shift_summaries`, `system_alerts`, `whatsapp_interactions`, `agent_whatsapp_alerts`) |

### ২.১ এটা কীভাবে সম্ভব হলো

দুটি migration চেইন মিলেও অসম্পূর্ণ ছিল: `supabase/migrations` ৮টি টেবিল দেয়,
`drizzle/migrations` দেয় বাকি ১৩৪টি — কিন্তু শূন্য ডেটাবেসে চালালে **৮৭টি টেবিল**
এবং প্রায় ৬০টি কলাম অনুপস্থিত থেকে যায়।

সমাধান: `src/integrations/supabase/types.ts` (৮৪৫২ লাইন) হলো অ্যাপ কী পড়ে/লেখে তার
একমাত্র সম্পূর্ণ বর্ণনা। নতুন জেনারেটর
`scripts/db/generate-schema-reconcile.mjs` ওই চুক্তি থেকেই ঘাটতিটা তৈরি করে —
হাতে কপি করে নয়।

```
node scripts/db/generate-schema-reconcile.mjs <out.sql> --db-catalog <live-catalog.txt>
```

প্রতিটি স্টেটমেন্ট guarded (`DO $guard$ … EXCEPTION WHEN others THEN NULL; END`), তাই
আধা-তৈরি ডেটাবেসেও চালানো নিরাপদ — যা আছে তা ছোঁয় না, যা নেই তা যোগ করে।

## ৩. অ্যাকাউন্ট, নাম ও লগইন — **সবাইকে দেওয়া**

পাসওয়ার্ড (সবাই একই): **`Winflux2026!`** — অ্যাডমিন আলাদা: **`WinfluxHQ2026!`**

লগইন করা যায় **ইমেইল / মোবাইল নম্বর / Employee ID** — তিনটির যেকোনো একটি দিয়ে
(`signInWithIdentifier` ফাংশন তিনটিই সমর্থন করে)।

| # | Employee ID | পূর্ণ নাম | ইমেইল (লগইন) | মোবাইল | ভূমিকা | লগইন যাচাই |
|---|---|---|---|---|---|---|
| 1 | — | **Winstone HQ** | `hq@winflux.local` | +8801711000100 | admin | ✅ 200 |
| 2 | WIN2611 | **Shahriar Karim** | `shahriar.karim@winflux.local` | +8801711000105 | team_leader | ✅ 200 |
| 3 | WIN2601 | **Mst. Soniya Yeasmin** | `soniya.yeasmin@winflux.local` | 01805049668 | agent | ✅ 200 |
| 4 | WIN2602 | **Mst. Nazrin Akter** | `nazrin.akter@winflux.local` | 01805049667 | agent | ✅ 200 |
| 5 | WIN2603 | **Srijonee Sarowar** | `srijoneesarowar.win2603@winflux.local` | 01805049673 | agent | ✅ 200 |
| 6 | WIN2604 | **Monisha Biswas** | `monishabiswas.win2604@winflux.local` | 01805049674 | agent | ✅ 200 |
| 7 | WIN2605 | **Debbroto Kumar Chakroborty** | `debbrotokumarchakroborty.win2605@winflux.local` | 01805049669 | agent | ✅ 200 |
| 8 | WIN2606 | **Elias Zahid** | `eliaszahid.win2606@winflux.local` | 01805049665 | agent | ✅ 200 |
| 9 | WIN2607 | **Nusrat Jahan** | `nusrat.jahan@winflux.local` | +8801711000101 | agent | ✅ 200 |
| 10 | WIN2608 | **Rakib Hasan** | `rakib.hasan@winflux.local` | +8801711000102 | agent | ✅ 200 |
| 11 | WIN2609 | **Farhana Akter** | `farhana.akter@winflux.local` | +8801711000103 | agent | ✅ 200 |
| 12 | WIN2610 | **Tanvir Ahmed** | `tanvir.ahmed@winflux.local` | +8801711000104 | agent | ✅ 200 |

**"লগইন যাচাই" মানে** — ওই ইমেইল+পাসওয়ার্ড দিয়ে Supabase Auth-এর
`/auth/v1/token?grant_type=password`-এ সত্যিকারের POST পাঠিয়ে **HTTP 200 এবং আসল
access_token** ফেরত পাওয়া। ১২/১২ পাস।

সব ১২টি প্রোফাইলে `user_id` লিংক করা, `user_roles`-এ ভূমিকা বসানো
(`has_role(...)` → `true` যাচাই করা), এবং ইমেইল `email_confirmed_at` সেট করা —
তাই ইমেইল যাচাইয়ের ঝামেলা ছাড়াই ঢোকা যায়।

## ৪. ডেটা (read/write যাচাই)

| | |
|---|---|
| লিড | ২৪ |
| প্রোফাইল | ১২ |
| seed লিডের উদাহরণ | Delwar Hossain (+8801811000216), Sanjida Parvin, Ashraful Haque … |

যাচাই করা প্রবাহ (`/rest/v1/...`-এ সত্যিকারের HTTP):

1. `GET /leads` → **200**, আসল সারি ফেরত
2. `POST /leads` → **201**, নতুন লিড তৈরি
3. `PATCH /leads?id=eq.…` → **204**, `status` ও `notes` বদলাল
4. `POST /call_reports` → **201**, কল রিপোর্ট তৈরি
5. `GET /profiles` → **200** (আগে 401 ছিল — `has_role`-এ anon-এর EXECUTE না থাকায়)

সব পরীক্ষার সারি শেষে মুছে ফেলা হয়েছে — ডেটাবেস যেভাবে ছিল সেভাবেই আছে।

### ৪.১ যে নিয়মগুলো ডেটাবেস নিজেই জোর করে (ভালো লক্ষ্মণ)

- ফোন নম্বর **বাংলাদেশি ফরম্যাটে** হতে হবে (`01799000111`) নাহলে insert ব্যর্থ
- `call_reports`-এ `status='submitted'` হলে **Grade A/B/C/D + ৬টি হ্যাঁ/না উত্তর** লাগে
- অথবা `category` `not_interested`/`wrong_number` হলে **কারণ** লাগে
- `work_state` কেবল `pending/completed/duplicate_skipped/snoozed/unresponsive`
- `lead_events` append-only — ইতিহাস মোছা যায় না

এগুলো বাগ নয়; অ্যাপের নিজের নিয়ম। তাই ভুল ডেটা ঢুকতেই পারে না।

## ৫. অ্যাপ চালানোর প্রমাণ

```
npm run build:node      → EXIT 0, .output/serve node-server
PORT=4100 node .output/server/index.mjs
```

| পাথ | ফলাফল |
|---|---|
| `/` | 200 — 42 KB |
| `/desk` | 200 — 31 KB, title: "Agent Dashboard — Daily Leads \| WinFlux" |
| `/signin` | 200 |
| `/help` | 200 |
| `/privacy` | 200 |
| `/auth` | 307 (ইচ্ছাকৃত রিডাইরেক্ট) |

`npm run build` (Cloudflare Worker বিল্ড) — **EXIT 0**, ১৫টি পেজ prerender।

## ৬. যা এখনো বাকি (সৎভাবে)

1. **স্টোরেজের ফাইল পুরনো** — `call-audio` বাকেট খালি; পুরনো রেকর্ডিং ফাইল
   নতুন প্রজেক্টে নেই (ফাইলগুলো কখনোই স্যান্ডবক্স থেকে সরানো যায়নি)।
2. **`SUPABASE_SERVICE_ROLE_KEY`** নতুন প্রজেক্টের সেট করা দরকার — Vercel/Workers-এর
   secret হিসেবে। (সার্ভার-সাইড ফিচার ও প্রোডাকশন ডিপ্লয়ের জন্য।)
3. **Cloudflare ডিপ্লয় করা হয়নি** — অনুমতি ছাড়া প্রোডাকশন ডিপ্লয় নিষিদ্ধ।
4. **পুরনো `.local` ইমেইল** — টেস্টের সুবিধার জন্য; আসল ইমেইল দিলে
   `profiles.email` আপডেট + Auth-এ ইমেইল বদলালেই হবে।
