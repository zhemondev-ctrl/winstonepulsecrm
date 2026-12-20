import { describe, expect, it } from "vitest";
import { existsSync, readFileSync } from "node:fs";

/**
 * The subdomain is three files that only work if they agree with each other: nginx
 * proxies to a port, systemd binds that port, deploy.sh builds what systemd runs, and
 * every one of them must name the same hostname as the certificate and the verifier.
 * These tests are that agreement, so a later edit to one file cannot silently break
 * the deploy without a red test.
 */

const HOST = "winflux.trendflux.space";
const read = (p: string) => readFileSync(p, "utf8");

const nginx = read("deploy/hostinger/nginx-winflux.conf");
const unit = read("deploy/hostinger/winflux.service");
const deploy = read("deploy/hostinger/deploy.sh");
const readme = read("deploy/hostinger/README.md");
const verify = read("scripts/verify-live.mjs");

const port = (text: string) => text.match(/(?:NITRO_PORT=|proxy_pass http:\/\/127\.0\.0\.1:)(\d+)/)?.[1];

describe("hostinger deploy kit", () => {
  it("ships every file the README tells the owner to copy", () => {
    for (const file of ["nginx-winflux.conf", "winflux.service", "deploy.sh", "README.md"]) {
      expect(existsSync(`deploy/hostinger/${file}`)).toBe(true);
    }
  });

  it("proxies, binds and health-checks the same port", () => {
    expect(port(nginx)).toBe("4100");
    expect(port(unit)).toBe("4100");
    // deploy.sh checks the loopback port directly, so a mismatch would report a false
    // failure on a perfectly good deploy.
    expect(deploy).toContain("127.0.0.1:$PORT/api/public/health");
    expect(deploy).toMatch(/PORT="\$\{PORT:-4100\}"/);
  });

  it("names exactly one hostname everywhere", () => {
    expect(nginx).toContain(`server_name ${HOST};`);
    expect(readme).toContain(HOST);
    expect(verify).toContain(`"${HOST}"`);
    // certbot is given the same name; a typo here issues a certificate for another host
    // and the first browser visit fails even though DNS is right.
    expect(readme).toContain(`certbot --nginx -d ${HOST}`);
    // And the app-level redirect list must match, or sign-in bounces.
    expect(readme).toContain(`https://${HOST}/**`);
  });

  it("binds the app to loopback so only nginx can reach it", () => {
    expect(unit).toContain("Environment=NITRO_HOST=127.0.0.1");
    expect(unit).toContain("ExecStart=/usr/bin/node .output/server/index.mjs");
    expect(nginx).toContain("proxy_pass http://127.0.0.1:4100;");
  });

  it("tells the app the real scheme and host behind the proxy", () => {
    // Without these the app builds absolute http:// links and 127.0.0.1 auth redirects
    // into a page the agent loaded over https.
    expect(nginx).toMatch(/proxy_set_header X-Forwarded-Proto \$scheme;/);
    expect(nginx).toMatch(/proxy_set_header Host \$host;/);
    expect(nginx).toContain("client_max_body_size");
  });

  it("never caches the health endpoint", () => {
    expect(nginx).toMatch(/location = \/api\/public\/health/);
    expect(nginx).toContain('add_header Cache-Control "no-store"');
  });

  it("keeps the database values in one root-owned file", () => {
    expect(unit).toContain("EnvironmentFile=/etc/winflux.env");
    expect(unit).toContain("User=winflux");
    expect(unit).toContain("Restart=always");
    // StartLimit* in [Service] is silently ignored by systemd 230+; it has to be [Unit].
    const unitSection = unit.split("[Service]")[0];
    expect(unitSection).toContain("StartLimitBurst=5");
    expect(deploy).toContain("/etc/winflux.env");
    expect(readme).toContain("chmod 600 /etc/winflux.env");
  });

  it("builds the Node preset, not a Worker bundle", () => {
    expect(deploy).toContain("npm run build:node");
    expect(deploy).toContain(".output/server/index.mjs");
    // A server without the node preset cannot run on a VPS at all.
    expect(deploy).not.toMatch(/npm run build:cf/);
  });

  it("does not touch nginx, because certbot edits that file", () => {
    // deploy.sh copying the repo's conf over /etc/nginx would delete the TLS block and
    // the redirect certbot added, taking the site offline on the next deploy.
    expect(deploy).not.toMatch(/cp .*\/etc\/nginx/);
    expect(deploy).not.toContain("systemctl reload nginx");
    expect(readme).toMatch(/deploy\.sh[^()\n]*`\/etc\/nginx`/);
  });

  it("can roll back without a rebuild", () => {
    expect(deploy).toContain("--rollback");
    expect(deploy).toContain("PREV_DIR");
    expect(readme).toContain("--rollback");
  });

  it("states what was never verified instead of implying it was", () => {
    expect(readme).toMatch(/nginx -t.*চালানো যায়নি|চালানো যায়নি/);
    expect(readme).toMatch(/certbot ধাপ কখনো চালানো হয়নি/);
    expect(readme).toContain("কোনো রেকর্ড নেই");
  });

  it("carries a diagram the owner can read without the terminal", () => {
    const svg = read("deploy/hostinger/how-it-goes-live.svg");
    expect(svg).toContain('xmlns="http://www.w3.org/2000/svg"');
    // The picture is only useful if it names the real hostname and the real port.
    expect(svg).toContain("winflux.trendflux.space");
    expect(svg).toContain("127.0.0.1:4100");
    expect(readme).toContain("how-it-goes-live.svg");
    // And it must not promise the parts that were never exercised.
    expect(svg).toMatch(/certbot/);
    expect(svg).toContain("এখনো বাকি");
  });

  it("warns that Hostinger shared hosting cannot run it", () => {
    expect(readme).toMatch(/শেয়ার্ড হোস্টিং/);
    expect(readme).toContain("VPS");
  });
});

describe("live checker", () => {
  it("checks the five things that fail independently", () => {
    for (const needle of [
      "resolve4", // DNS
      "getPeerCertificate", // TLS
      "<title", // the page is the app, not a parked domain
      "/api/public/health", // database values
      "manifest.webmanifest", // static files
    ]) {
      expect(verify).toContain(needle);
    }
  });

  it("fails loudly, and names the fix", () => {
    expect(verify).toContain("process.exit(1)");
    // Every failure explains the next command; without it the report is just bad news.
    expect(verify).toContain("→ ");
    expect(verify).toContain("certbot");
  });

  it("can check a local build before DNS exists", () => {
    expect(verify).toContain("--base=");
    expect(verify).toContain("EXPLICIT_BASE");
  });

  it("is reachable from the scripts the owner actually runs", () => {
    const pkg = JSON.parse(read("package.json"));
    expect(pkg.scripts["verify:live"]).toBe("node scripts/verify-live.mjs");
  });
});
