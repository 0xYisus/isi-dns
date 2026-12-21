// Lists every i18n key referenced in the extension source.
// Usage: node scripts/i18n-keys.mjs [--check]  (--check: fail if a key is missing in any locale)
import { readFileSync, readdirSync, statSync } from "node:fs";
import { join, extname } from "node:path";

const root = new URL("..", import.meta.url).pathname;
const skip = new Set(["node_modules", ".git", "_locales", "scripts", "store-assets", ".github", "site", "docs", "dist"]);
const files = [];
(function walk(dir) {
  for (const name of readdirSync(dir)) {
    if (skip.has(name)) continue;
    const p = join(dir, name);
    if (statSync(p).isDirectory()) walk(p);
    else if ([".js", ".html", ".json"].includes(extname(p))) files.push(p);
  }
})(root);

const keys = new Set();
const patterns = [
  /\bt\(\s*"([A-Za-z0-9_]+)"/g,
  /\btBrowser\(\s*"([A-Za-z0-9_]+)"/g,
  /\bmsg\(\s*"([A-Za-z0-9_]+)"/g,
  /getMessage\(\s*"([A-Za-z0-9_]+)"/g,
  /data-i18n(?:-placeholder|-title|-aria|-doc-title)?="([A-Za-z0-9_]+)"/g,
  /(?:textKey|labelKey|titleKey|exampleKey):\s*"([A-Za-z0-9_]+)"/g,
  /"__MSG_([A-Za-z0-9_]+)__"/g,
];
for (const f of files) {
  const src = readFileSync(f, "utf8");
  for (const re of patterns.slice(0, 6)) for (const m of src.matchAll(re)) keys.add(m[1]);
  // object-literal key maps (TITLE_KEYS, OS_LABEL_KEYS, STEP_KEYS, EDGE_I18N)
  for (const block of src.matchAll(/(?:const|export const) (?:TITLE_KEYS|OS_LABEL_KEYS|STEP_KEYS|EDGE_I18N) = \{([\s\S]*?)\};/g))
    for (const m of block[1].matchAll(/"([A-Za-z][A-Za-z0-9_]+)"/g)) keys.add(m[1]);
  // fallback keys in expressions like  t(MAP[x] || "osUnknown")  and  || ["stepsOther1", ...]
  for (const m of src.matchAll(/\|\|\s*"((?:os|steps)[A-Z][A-Za-z0-9_]*)"/g)) keys.add(m[1]);
  for (const m of src.matchAll(/\|\|\s*\[([^\]]*)\]/g))
    for (const k of m[1].matchAll(/"([A-Za-z][A-Za-z0-9_]+)"/g)) keys.add(k[1]);
}
// feature labels from the catalog
const servers = readFileSync(join(root, "data/servers.js"), "utf8");
for (const m of servers.matchAll(/features: \[([^\]]*)\]/g))
  for (const f of m[1].matchAll(/"([^"]+)"/g))
    keys.add("feat_" + f[1].toLowerCase().replace(/[^a-z0-9]+/g, "_"));

const sorted = [...keys].sort();
if (process.argv.includes("--check")) {
  let missing = 0;
  for (const loc of readdirSync(join(root, "_locales"))) {
    const msgs = JSON.parse(readFileSync(join(root, "_locales", loc, "messages.json"), "utf8"));
    for (const k of sorted) if (!msgs[k]) { console.error(`missing ${loc}: ${k}`); missing++; }
    for (const k of Object.keys(msgs)) if (!keys.has(k)) console.warn(`unused ${loc}: ${k}`);
  }
  if (missing) process.exit(1);
  console.log(`i18n ok: ${sorted.length} keys in every locale`);
} else {
  console.log(sorted.join("\n"));
}
