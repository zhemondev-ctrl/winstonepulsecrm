# WinFlux — নথিপত্র / Documentation index

বাংলা UI-র CRM, SIM-first কলিং (এজেন্টের নিজের সিম + অ্যান্ড্রয়েড অ্যাপ)।

| ফাইল | কী আছে |
| --- | --- |
| [architecture.md](./architecture.md) | ফোল্ডার কাঠামো, কোন ফাইল কী করে, ডেটার পথ |
| [roles-and-permissions.md](./roles-and-permissions.md) | কোন ভূমিকা কী দেখে, কোন গেট কোথায় |
| [features.md](./features.md) | ফিচারভিত্তিক তালিকা — প্রতিটির ফাইল ও টেবিল |
| [integrations.md](./integrations.md) | বাইরের সংযোগের সত্যিকারের অবস্থা (চালু / বাকি) |
| [conventions.md](./conventions.md) | নামকরণ, ফোল্ডার ভাগ, নতুন কোড লেখার নিয়ম |
| [testing.md](./testing.md) | টেস্ট কী ঢাকা আছে, কী বাকি, কীভাবে চালাবেন |
| [LAUNCH.md](./LAUNCH.md) | **লাইভ করার তিন ধাপ** — কী কে করবে, কোথায় কী বসবে |
| [GO_LIVE_BD.md](./GO_LIVE_BD.md) | একই কাজের বাংলা সংক্ষিপ্ত রূপ |
| [../deploy/hostinger/README.md](../deploy/hostinger/README.md) | **Hostinger-এ `winflux.trendflux.space` লাইভ করা** — DNS, systemd, nginx, TLS, রোলব্যাক |
| [DEMO_MODE_BN.md](./DEMO_MODE_BN.md) | ডেটাবেস ছাড়া পুরো CRM দেখা (`npm run demo`) — আসল কী, নকল কী, read-only কীভাবে |
| [CALLS_AND_LOGS.md](./CALLS_AND_LOGS.md) | কল পদ্ধতি (WebRTC/SIP/রেকর্ডিং) ও আসল লগ কোথায় পাবেন |
| [FIRST_HOUR_BN.md](./FIRST_HOUR_BN.md) | নতুন এজেন্টের প্রথম এক ঘণ্টা — `/first-day` স্ক্রিনের লেখা সংস্করণ |

## দ্রুত শুরু

```sh
bun install
bun run dev          # http://localhost:8080
bunx tsgo --noEmit   # টাইপ চেক
bunx vitest run      # টেস্ট
bun run build        # প্রোডাকশন বিল্ড
```
