# `winflux.trendflux.space` — Hostinger থেকে লাইভ করা

এই ফোল্ডারে যা আছে, সেটাই subdomain চালু করার পুরো যন্ত্রপাতি। এর বাইরে আপনার
হাতে যা লাগবে: **একটি Hostinger VPS** এবং **hPanel-এ একটি DNS রেকর্ড**।

| ফাইল                      | কী করে                                                          |
| ------------------------- | --------------------------------------------------------------- |
| `nginx-winflux.conf`      | `winflux.trendflux.space` → `127.0.0.1:4100` রিভার্স প্রক্সি      |
| `winflux.service`         | systemd ইউনিট — সার্ভার রিবুট হলেও অ্যাপ নিজে থেকে ওঠে            |
| `deploy.sh`               | টানা আপডেট (`--rollback` দিয়ে আগের বিল্ডে ফেরা)                 |
| `../../scripts/verify-live.mjs` | DNS → সার্টিফিকেট → পেজ → ডেটাবেস → স্ট্যাটিক ফাইল, পাঁচ ধাপে যাচাই |

## এক নজরে

![কীভাবে লাইভ হয়](./how-it-goes-live.svg)

---

## ০. আগে সত্যি কথা: কী যাচাই করা হয়েছে, কী হয়নি

| বিষয়                                        | অবস্থা                                                        |
| -------------------------------------------- | ------------------------------------------------------------- |
| Node বিল্ড (`npm run build:node`)             | ✅ চলে, `.output/server/index.mjs` তৈরি হয়                    |
| সার্ভার চালু → `GET /` → ২০০, শিরোনাম WinFlux  | ✅ এই যন্ত্রেই চালিয়ে দেখা হয়েছে                              |
| `/api/public/health` → `ok: true`             | ✅ চালিয়ে দেখা হয়েছে (তিনটি মান বসিয়ে)                       |
| `/manifest.webmanifest`, `/icons/icon-192.png` | ✅ ২০০, ঠিক content-type                                      |
| `nginx-winflux.conf` সিনট্যাক্স                | ⚠️ এখানে `nginx` বাইনারি নেই, তাই `nginx -t` চালানো যায়নি      |
| `certbot` দিয়ে TLS                            | ⚠️ সার্ভার ছাড়া চালানো অসম্ভব                                  |
| `winflux.trendflux.space` DNS                 | ❌ **এখনো কোনো রেকর্ড নেই** (আজ যাচাই করা)                      |

অর্থাৎ অ্যাপের দিকটা প্রমাণিত; সার্ভার ও DNS-এর তিনটি ধাপ আপনার হাতের কাজ — নিচে
অনুযায়ী করলে ১৫–৩০ মিনিটে লাইভ হবে।

> **VPS নেই?** তাহলে এই ফোল্ডারটি আপনার জন্য নয়, এবং ধাপ ৩–৪ বাদ যাবে। `docs/LAUNCH.md`-এর
> Option A (Render) + Hostinger-এ `CNAME winflux → <service>.onrender.com` দিয়েও একই
> subdomain চলে, সার্ভার ছাড়াই। সে পথটি আমি পরীক্ষা করিনি — কেন্দ্র করে জানালাম।

> **Hostinger-এর শেয়ার্ড হোস্টিং-এ এটি চলবে না।** শেয়ার্ড প্ল্যানে Node অ্যাপ চালানোর
> সুবিধা নেই। **VPS** লাগবে (সবচেয়ে ছোটটাই যথেষ্ট — অ্যাপটি একটি Node প্রসেস, আলাদা
> ডেটাবেস সার্ভার লাগে না কারণ ডেটা Supabase-এ)।

---

## ১. DNS রেকর্ড (৫ মিনিট + প্রোপাগেশন)

Hostinger **hPanel** → **Domains** → `trendflux.space` → **DNS / Nameservers** →
**DNS Records** → **Add new record**:

| Field   | Value                          |
| ------- | ------------------------------ |
| Type    | `A`                            |
| Name    | `winflux`                      |
| Points to | আপনার VPS-এর **IPv4** (hPanel → VPS → Overview) |
| TTL     | `300` (সবচেয়ে কম যা দেওয়া যায়) |

`www` বা `@` **স্পর্শ করবেন না** — `trendflux.space` এখন অন্য জায়গায় পয়েন্ট করা, সেটি
অপরিবর্তিত থাকবে।

চেক (ডিএনএস সাধারণত ১–১০ মিনিটে, সর্বোচ্চ ৩০):

```bash
getent hosts winflux.trendflux.space     # একটি IPv4 দেখাবে
# অথবা, সব একসাথে:
node scripts/verify-live.mjs
```

> `winflux.trendflux.space` এখনো কোনো রেকর্ড ছাড়া **কোনো সার্ভারেই** যাবে না। আগে DNS,
> তারপর TLS — উল্টোটা করলে certbot ব্যর্থ হবে।

---

## ২. সার্ভারে ডেটাবেসের তিনটি মান (২ মিনিট)

অ্যাপটি `.env` ফাইল নিজে পড়ে না; প্রোডাকশনে এনভায়রনমেন্ট systemd থেকে আসে।

```bash
sudo tee /etc/winflux.env >/dev/null <<'EOF'
SUPABASE_URL=https://rdqtnggktqtoulrgcmkp.supabase.co
SUPABASE_PUBLISHABLE_KEY=<.env থেকে sb_publishable_… মান>
SUPABASE_SERVICE_ROLE_KEY=<Supabase → Project Settings → API → service_role>
NODE_ENV=production
EOF
sudo chown root:root /etc/winflux.env
sudo chmod 600 /etc/winflux.env
```

`service_role` কী RLS বাইপাস করে। এটি **শুধু এই ফাইলেই** থাকবে — git-এ নয়, `VITE_`
ভেরিয়েবলে নয়, অ্যান্ড্রয়েড অ্যাপে নয়।

---

## ৩. কোড ও সার্ভিস (৫ মিনিট)

```bash
# একবার
sudo adduser --system --group --home /opt/winflux winflux
sudo mkdir -p /opt/winflux
sudo git clone https://github.com/zhemondev-ctrl/winstonepulsecrm.git /opt/winflux/current
sudo chown -R winflux:winflux /opt/winflux

# প্রতিবার কোড বদলালে
cd /opt/winflux/current
sudo -u winflux bash deploy/hostinger/deploy.sh

# একবার
sudo cp deploy/hostinger/winflux.service /etc/systemd/system/winflux.service
sudo systemctl daemon-reload
sudo systemctl enable --now winflux
sudo systemctl status winflux --no-pager
```

এখানেই প্রথম প্রমাণ: `curl -s localhost:4100/api/public/health` → `"ok":true`।
না হলে `/etc/winflux.env`-এ নামটি missing — মেসেজেই নাম লেখা থাকে।

---

## ৪. nginx + TLS (৫ মিনিট)

```bash
sudo apt install -y nginx certbot python3-certbot-nginx
sudo cp /opt/winflux/current/deploy/hostinger/nginx-winflux.conf /etc/nginx/sites-available/winflux
sudo ln -sf /etc/nginx/sites-available/winflux /etc/nginx/sites-enabled/winflux
sudo rm -f /etc/nginx/sites-enabled/default      # না হলে IP দিয়ে অন্য সাইট খুলবে
sudo nginx -t && sudo systemctl reload nginx

sudo certbot --nginx -d winflux.trendflux.space --redirect
```

certbot এই ফাইলটাই সম্পাদনা করে `listen 443 ssl` ও HTTP→HTTPS রিডাইরেক্ট যোগ করে।
তাই **পরে আর কখনো এই কনফিগ git থেকে কপি করবেন না** — করলে TLS ব্লক মুছে যাবে
(`deploy.sh` কখনো `/etc/nginx` ছোঁয় না, এজন্যই)।

certbot শেষ হলে HSTS যোগ করুন (একবার):

```bash
sudo sed -i '/listen 443 ssl/a\    add_header Strict-Transport-Security "max-age=31536000" always;' \
  /etc/nginx/sites-available/winflux && sudo nginx -t && sudo systemctl reload nginx
```

---

## ৫. লাইভ যাচাই

```bash
node scripts/verify-live.mjs
```

সবুজ হলে এই পাঁচটি প্রমাণিত: DNS, সার্টিফিকেট, `GET /` ২০০ এবং WinFlux শিরোনাম,
`/api/public/health` → `ok:true`, ম্যানিফেস্ট ও আইকন সার্ভ হচ্ছে।

তারপর **Supabase → Authentication → URL Configuration → Redirect URLs**-এ যোগ করুন:

```
https://winflux.trendflux.space/**
```

এটা না করলে লগইন শেষ ধাপে ফিরে এসে ব্যর্থ হবে — পেজ ঠিক দেখাবে, শুধু সাইন-ইন কাজ করবে না।

---

## ৬. আপডেট ও রোলব্যাক

```bash
cd /opt/winflux/current
sudo -u winflux bash deploy/hostinger/deploy.sh            # origin/main থেকে নতুন বিল্ড
sudo -u winflux bash deploy/hostinger/deploy.sh --rollback # সমস্যা হলে আগের বিল্ড
```

`deploy.sh` নতুন বিল্ড সম্পূর্ণ হওয়ার আগে পুরোনো সার্ভার বন্ধ করে না — বিল্ড ফেল করলে
পুরোনোটি উত্তর দিতেই থাকে।

---

## বিকল্প: Cloudflare Worker

DNS Hostinger-এ রেখে Worker-এ হোস্ট করতে চাইলে `docs/GO_LIVE_BD.md` (Option B) দেখুন।
মনে রাখবেন: Worker-এর **Custom Domain** পেতে `trendflux.space` জোনটি Cloudflare-এ
থাকতে হয়, অর্থাৎ nameserver বদলাতে হয় — সেটি এই A-রেকর্ড পথের চেয়ে বড় পরিবর্তন।

---

## যা এখনো প্রমাণ হয়নি (সৎ তালিকা)

- `nginx-winflux.conf` কখনো `nginx -t` দিয়ে যাচাই হয়নি — এই স্যান্ডবক্সে nginx নেই।
  কোনো লাইন ভুল হলে `sudo nginx -t` প্রথমে ধরবে, তার আগে reload করবেন না।
- TLS/certbot ধাপ কখনো চালানো হয়নি।
- DNS রেকর্ড এখনো যোগ হয়নি, তাই `winflux.trendflux.space` এখন অস্তিত্বহীন।
- আসল ডিভাইসে ইনস্টল/কল/WhatsApp — এগুলো সার্ভার ঠিক হলেও আলাদা কাজ।
