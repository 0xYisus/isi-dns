// Guards the "zero analytics" promise.
// Fails if the shipped extension references any network host that is not
// a catalog DoH endpoint or one of the few documented hosts below, or if it
// contains known analytics / tracking SDK markers.
// Usage: node scripts/check-no-telemetry.mjs
import { readFileSync, readdirSync, statSync } from "node:fs";
import { join, extname, relative } from "node:path";

const root = new URL("..", import.meta.url).pathname;
const SKIP = new Set([".git", "node_modules", "scripts", "store-assets", ".github", "docs", "dist"]);

// Hosts the extension is allowed to mention, each with its documented reason.
const DOCUMENTED = {
  "cloudflare-dns.com": "reference DoH resolver for NXDOMAIN confirmation (privacy policy §3)",
  "internetbadguys.com": "Verify: harmless OpenDNS test domain",
  "isitblocked.org": "Verify: Quad9's own harmless test domain (HTTP probe; TLS does not complete)",
  "malware.wicar.org": "Verify: WICAR malware-test host, blocked by security resolvers",
  "secure.eicar.org": "Verify: EICAR test site",
  "www.eicar.org": "Verify: EICAR test site",
  "doubleclick.net": "Verify: ad-network test domain",
  "googlesyndication.com": "Verify: ad-network test domain",
  "pagead2.googlesyndication.com": "Verify: ad-network test domain",
  "www.wikipedia.org": "Verify: connectivity control",
  "example.com": "Verify: neutral plain-HTTP control, used only when a canary has no HTTPS",
  "on.quad9.net": "Verify: provider's own test page (link only)",
  "welcome.opendns.com": "Verify: provider's own test page (link only)",
  "adguard.com": "Verify: provider's own test page (link only)",
  "one.one.one.one": "Verify: provider's own test page (link only)",
  "test.joindns4.eu": "Verify: DNS4EU's own test page (link only)",
  "www.cira.ca": "Verify: CIRA Canadian Shield test instructions (link only)",
  "cleanbrowsing.org": "Verify: CleanBrowsing filter test instructions (link only)",
  "chromewebstore.google.com": "rating link (opened only when the user clicks)",
  "microsoftedge.microsoft.com": "Edge Add-ons install link (opened only when the user clicks)",
  "isidns.p3n4.com": "privacy policy link",
  "jesus.p3n4.com": "author site, opened only when the user clicks the name on the homepage. The extension does not contact it.",
  "github.com": "source code link",
  "www.instagram.com": "public website Instagram link, opened only when the visitor clicks",
};

const FORBIDDEN = [
  /google-analytics\.com/i, /googletagmanager\.com/i, /\bgtag\(/, /analytics\.js/i,
  /mixpanel/i, /segment\.(io|com)/i, /amplitude/i, /sentry/i, /hotjar/i,
  /posthog/i, /plausible/i, /matomo/i, /firebase/i, /navigator\.sendBeacon/,
];

const files = [];
(function walk(dir) {
  for (const name of readdirSync(dir)) {
    if (SKIP.has(name)) continue;
    const p = join(dir, name);
    if (statSync(p).isDirectory()) walk(p);
    else if ([".js", ".html", ".json", ".css"].includes(extname(p))) files.push(p);
  }
})(root);

// DoH hosts declared in the catalog are allowed (that is the product).
const catalog = readFileSync(join(root, "data/servers.js"), "utf8");
const allowed = new Set(Object.keys(DOCUMENTED));
for (const m of catalog.matchAll(/https:\/\/([a-z0-9.-]+)\//gi)) allowed.add(m[1].toLowerCase());

let problems = 0;
for (const f of files) {
  if (f.includes("/_locales/")) continue;
  const src = readFileSync(f, "utf8");
  for (const re of FORBIDDEN) {
    if (re.test(src)) {
      console.error(`FORBIDDEN ${re} in ${relative(root, f)}`);
      problems++;
    }
  }
  for (const m of src.matchAll(/https?:\/\/([a-z0-9.-]+\.[a-z]{2,})/gi)) {
    const host = m[1].toLowerCase();
    if (!allowed.has(host)) {
      console.error(`UNDOCUMENTED HOST ${host} in ${relative(root, f)}`);
      problems++;
    }
  }
  // bare hostnames used for Verify canaries must also be documented
  if (f.endsWith("verify.js")) {
    for (const m of src.matchAll(/"([a-z0-9-]+\.(?:com|net|org))"/g)) {
      if (!allowed.has(m[1])) {
        console.error(`UNDOCUMENTED HOST ${m[1]} in ${relative(root, f)}`);
        problems++;
      }
    }
  }
}

// host_permissions must match catalog DoH hosts exactly (no extra reach)
const manifest = JSON.parse(readFileSync(join(root, "manifest.json"), "utf8"));
for (const hp of manifest.host_permissions || []) {
  const host = hp.replace(/^https:\/\//, "").replace(/\/\*$/, "");
  if (!allowed.has(host)) {
    console.error(`host_permission not in catalog: ${hp}`);
    problems++;
  }
}

if (problems) {
  console.error(`\n${problems} problem(s). Document new hosts in scripts/check-no-telemetry.mjs and in the privacy policy.`);
  process.exit(1);
}
console.log(`no-telemetry ok: ${files.length} files, ${allowed.size} documented hosts, no analytics SDKs`);
