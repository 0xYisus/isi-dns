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
    if ([".git", "node_modules", "scripts", "store", ".github", "docs", "dist"].includes(n)) continue;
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
console.log(`manifest ok: v${manifest.version}, permissions all used`);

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
