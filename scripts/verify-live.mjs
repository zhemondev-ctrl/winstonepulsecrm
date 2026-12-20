#!/usr/bin/env node
/**
 * Is WinFlux actually live on its subdomain?
 *
 *   node scripts/verify-live.mjs                       # winflux.trendflux.space
 *   node scripts/verify-live.mjs --host=example.com    # anything else
 *   node scripts/verify-live.mjs --base=http://127.0.0.1:4100   # before DNS exists
 *   node scripts/verify-live.mjs --no-tls               # DNS + HTTP only
 *
 * Why a script instead of a checklist: "live" is five independent things — a DNS
 * record, a certificate, a page, the database values, and static files. Each one fails
 * with the same symptom in a browser ("it doesn't work"), so the person who just added
 * the record cannot tell which step is still missing. This prints one line per step
 * and, on failure, the command that fixes it.
 *
 * Exit code: 0 only when every hard check passes. A missing database value counts as
 * a failure — the page is up but nobody can sign in, and that is not "live".
 */
import { promises as dns } from "node:dns";
import tls from "node:tls";

const args = process.argv.slice(2);
const flag = (name, fallback) => {
  const hit = args.find((a) => a.startsWith(`--${name}=`));
  return hit ? hit.slice(name.length + 3) : fallback;
};
const EXPLICIT_BASE = flag("base", null);
const BASE = EXPLICIT_BASE ?? `https://${flag("host", "winflux.trendflux.space")}`;
const HOST = new URL(BASE).hostname;
// A local run (`--base=http://127.0.0.1:4100`) proves the build before any DNS exists,
// so the certificate step is only meaningful when we are actually talking https.
const SKIP_TLS = args.includes("--no-tls") || BASE.startsWith("http://");

const rows = [];
let failed = 0;
let warned = 0;

const line = (name, verdict, detail, fix) =>
  rows.push({ name, verdict, detail: detail ?? "", fix: fix ?? "" });

const ok = (name, detail) => line(name, "PASS", detail);
const warn = (name, detail, fix) => {
  warned += 1;
  line(name, "WARN", detail, fix);
};
const bad = (name, detail, fix) => {
  failed += 1;
  line(name, "FAIL", detail, fix);
};

async function resolves(host) {
  const [v4, v6] = await Promise.allSettled([dns.resolve4(host), dns.resolve6(host)]);
  return {
    v4: v4.status === "fulfilled" ? v4.value : [],
    v6: v6.status === "fulfilled" ? v6.value : [],
  };
}

async function cert(host) {
  return new Promise((resolve) => {
    const socket = tls.connect({ host, port: 443, servername: host, timeout: 10_000 }, () => {
      const c = socket.getPeerCertificate();
      socket.end();
      resolve(c && c.valid_to ? c : null);
    });
    socket.on("error", () => resolve(null));
    socket.on("timeout", () => {
      socket.destroy();
      resolve(null);
    });
  });
}

async function get(path) {
  const started = Date.now();
  const res = await fetch(`${BASE}${path}`, {
    redirect: "follow",
    headers: { "user-agent": "winflux-verify-live/1" },
    signal: AbortSignal.timeout(20_000),
  });
  const body = await res.text();
  return { res, body, ms: Date.now() - started };
}

// ── 1. DNS ──────────────────────────────────────────────────────────────────────
const records = EXPLICIT_BASE ? { v4: [], v6: [] } : await resolves(HOST);
if (EXPLICIT_BASE) {
  ok("DNS", `skipped — checking ${BASE} directly`);
} else if (records.v4.length || records.v6.length) {
  ok("DNS", [...records.v4, ...records.v6].join(", "));
} else {
  const zone = HOST.split(".").slice(-2).join(".");
  bad(
    "DNS",
    `${HOST} has no A/AAAA record`,
    `Hostinger hPanel → Domains → ${zone} → DNS records → Add: type A, name "${HOST.split(".")[0]}", value = your server's IPv4, TTL 300. Allow 5–30 minutes.`,
  );
}

// ── 2. Certificate ─────────────────────────────────────────────────────────────
if (!SKIP_TLS) {
  const c = await cert(HOST);
  if (!c) {
    warn(
      "TLS certificate",
      "handshake failed",
      "Once DNS answers: sudo certbot --nginx -d " +
        `${HOST} --redirect  (certbot needs the A record first)`,
    );
  } else {
    const days = Math.round((new Date(c.valid_to).getTime() - Date.now()) / 86_400_000);
    const name = c.issuer?.O ?? c.issuer?.CN ?? "unknown issuer";
    if (days < 0) bad("TLS certificate", `expired on ${c.valid_to}`, "sudo certbot renew --force-renewal");
    else if (days < 14) warn("TLS certificate", `${name}, expires in ${days} days`, "sudo systemctl status certbot.timer");
    else ok("TLS certificate", `${name}, ${days} days left`);
  }
}

// ── 3. The page ────────────────────────────────────────────────────────────────
let page = null;
try {
  page = await get("/");
  const title = page.body.match(/<title[^>]*>([^<]*)<\/title>/i)?.[1]?.trim() ?? "";
  if (page.res.status !== 200) {
    bad("GET /", `${page.res.status}`, "journalctl -u winflux -n 60   (the app, not nginx)");
  } else if (!title) {
    bad("GET /", "200 but no <title> — this is not the app", "nginx is serving something else; check server_name and proxy_pass");
  } else {
    ok(`GET / → 200`, `${title} (${page.ms} ms)`);
  }
} catch (error) {
  bad("GET /", error.cause?.code ?? error.message, "bash deploy/hostinger/deploy.sh, then check: curl -I http://127.0.0.1:4100/");
}

// ── 4. The database values ─────────────────────────────────────────────────────
try {
  const { res, body } = await get("/api/public/health");
  const json = JSON.parse(body);
  const missing = Object.entries(json.env ?? {})
    .filter(([, v]) => v !== "set")
    .map(([k]) => k);
  if (res.status !== 200) bad("/api/public/health", `answered ${res.status}`, "the API route is not wired; redeploy");
  else if (json.ok === true) ok("/api/public/health", `ok: true (${Object.keys(json.env ?? {}).length} values set)`);
  else
    bad(
      "/api/public/health",
      `ok: false — missing ${missing.join(", ")}`,
      "Add the missing names to /etc/winflux.env (mode 0600), then: sudo systemctl restart winflux",
    );
} catch (error) {
  bad("/api/public/health", error.cause?.code ?? error.message, "redeploy: bash deploy/hostinger/deploy.sh");
}

// ── 5. Static files ────────────────────────────────────────────────────────────
for (const [path, expect] of [
  ["/manifest.webmanifest", "json"],
  ["/icons/icon-192.png", "image"],
]) {
  try {
    const res = await fetch(`${BASE}${path}`, { redirect: "follow", signal: AbortSignal.timeout(10_000) });
    const type = res.headers.get("content-type") ?? "";
    if (res.status === 200 && type.includes(expect)) ok(`GET ${path}`, `${res.status} ${type.split(";")[0]}`);
    else bad(`GET ${path}`, `${res.status} ${type || "(no content-type)"}`, "the build's public/ folder did not reach the server");
  } catch (error) {
    bad(`GET ${path}`, error.cause?.code ?? error.message, "see the GET / failure above");
  }
}

// ── Report ─────────────────────────────────────────────────────────────────────
const width = Math.max(...rows.map((r) => r.name.length));
console.log(`\nWinFlux live check — ${BASE}\n`);
for (const r of rows) {
  const mark = r.verdict === "PASS" ? "\x1b[32m✓\x1b[0m" : r.verdict === "WARN" ? "\x1b[33m!\x1b[0m" : "\x1b[31m×\x1b[0m";
  console.log(`  ${mark} ${r.name.padEnd(width)}  ${r.detail}`);
  if (r.fix && r.verdict !== "PASS") console.log(`      ${" ".repeat(width)}  → ${r.fix}`);
}
console.log();
if (failed > 0) {
  console.log(`\x1b[31m${failed} check(s) failed\x1b[0m — fix the first one; the rest are usually its consequence.`);
  process.exit(1);
}
console.log(
  warned > 0
    ? `\x1b[33mThe app is reachable; ${warned} check(s) need attention.\x1b[0m See the notes above.`
    : "\x1b[32mAll checks passed — the CRM is live.\x1b[0m",
);
