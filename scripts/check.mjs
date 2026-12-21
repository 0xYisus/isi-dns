// Runs every pre-release check. Used by CI and scripts/build.sh.
import { execSync } from "node:child_process";
import { readFileSync, readdirSync, statSync } from "node:fs";
import { join, extname } from "node:path";

const root = new URL("..", import.meta.url).pathname;
const run = (cmd) => execSync(cmd, { cwd: root, stdio: "inherit" });

// 1. manifest is valid JSON and has no unused permissions
const manifest = JSON.parse(readFileSync(join(root, "manifest.json"), "utf8"));
const src = [];
(function walk(dir) {
  for (const n of readdirSync(dir)) {
    if ([".git", "node_modules", "scripts", "store-assets", ".github", "docs", "dist", "site"].includes(n)) continue;
    const p = join(dir, n);
    if (statSync(p).isDirectory()) walk(p);
    else if (extname(p) === ".js") src.push(readFileSync(p, "utf8"));
  }
})(root);
const all = src.join("\n");
for (const perm of manifest.permissions) {
  const api = { webNavigation: "webNavigation", declarativeNetRequest: "declarativeNetRequest" }[perm] || perm;
  if (!all.includes(`chrome.${api}`)) {
    console.error(`permission "${perm}" is declared but chrome.${api} is never used`);
    process.exit(1);
  }
}
const optional = new Set(manifest.optional_permissions || []);
for (const perm of ["tabs", "webNavigation"]) {
  if ((manifest.permissions || []).includes(perm)) {
    console.error(`${perm} must stay optional. It is only needed for Mask and warns at install`);
    process.exit(1);
  }
  if (!optional.has(perm)) {
    console.error(`${perm} is missing from optional_permissions`);
    process.exit(1);
  }
}
const optionalHosts = manifest.optional_host_permissions || [];
for (const origin of ["http://*/*", "https://*/*"]) {
  if (!optionalHosts.includes(origin)) {
    console.error(`optional host permission ${origin} is missing (Mask)`);
    process.exit(1);
  }
}
if ((manifest.host_permissions || []).some((h) => h.includes("*://*"))) {
  console.error("broad host access must be optional, not required at install");
  process.exit(1);
}
console.log(`manifest ok: v${manifest.version}, required permissions all used, Mask permissions optional`);

// 2. every JS file parses as an ES module
(function walk(dir) {
  for (const n of readdirSync(dir)) {
    if ([".git", "node_modules", "dist"].includes(n)) continue;
    const p = join(dir, n);
    if (statSync(p).isDirectory()) walk(p);
    else if (/\.(m?js)$/.test(p)) execSync(`node --check "${p}"`, { stdio: "inherit" });
  }
})(root);
console.log("syntax ok");

// 3. translations complete, 4. no telemetry
run("node scripts/i18n-keys.mjs --check");
run("node scripts/check-no-telemetry.mjs");
run("node scripts/check-canaries.mjs");
run("node scripts/check-mask-listeners.mjs");
