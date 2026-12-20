// Proves Verify can find a harmless blocked name for every filtering DoH provider.
// Uses HTTP/2 because Quad9, CIRA and DNS4EU reject HTTP/1.1 DoH (Chrome's fetch speaks HTTP/2).
// Also checks the name still loads on an unfiltered network, so "protected" is not a false alarm.
import { spawnSync } from "node:child_process";
import http2 from "node:http2";
import { DNS_SERVERS, getServerById } from "../data/servers.js";
import { buildDnsQuery, classifyDnsAnswer, parseDnsResponse } from "../filter/doh.js";
import { PROVIDER_CANARIES, canariesFor, canaryProbeUrl, verifyProtection } from "../filter/verify.js";

const FILTERING_DOH = [
  "quad9",
  "opendns-family",
  "adguard",
  "adguard-family",
  "controld",
  "cleanbrowsing",
  "cleanbrowsing-adult",
  "cleanbrowsing-family",
  "dns4eu",
  "cira",
  "dnsforge",
];

function fail(msg) {
  console.error(msg);
  process.exitCode = 1;
}

function dohQuery(dohUrl, hostname, timeoutMs = 8000) {
  const u = new URL(dohUrl);
  const body = Buffer.from(buildDnsQuery(hostname));
  return new Promise((resolve, reject) => {
    const client = http2.connect(u.origin);
    let settled = false;
    const done = (fn, value) => {
      if (settled) return;
      settled = true;
      clearTimeout(timer);
      client.close();
      fn(value);
    };
    const timer = setTimeout(() => done(reject, new Error(`timeout ${hostname} @ ${u.host}`)), timeoutMs);
    client.on("error", (err) => done(reject, err));
    const req = client.request({
      ":method": "POST",
      ":path": `${u.pathname}${u.search}` || "/",
      "content-type": "application/dns-message",
      "content-length": String(body.length),
      accept: "application/dns-message",
    });
    const chunks = [];
    req.on("response", (headers) => {
      req.status = headers[":status"];
    });
    req.on("data", (c) => chunks.push(c));
    req.on("error", (err) => done(reject, err));
    req.on("end", () => {
      const buf = Buffer.concat(chunks);
      done(resolve, {
        status: req.status || 0,
        parsed: parseDnsResponse(buf),
      });
    });
    req.end(body);
  });
}

async function dohQueryRetry(dohUrl, hostname) {
  let last;
  for (let i = 0; i < 2; i++) {
    try {
      const res = await dohQuery(dohUrl, hostname);
      if (res.status === 200 && res.parsed?.ok) return res.parsed;
      last = new Error(`HTTP ${res.status}`);
    } catch (err) {
      last = err;
    }
  }
  throw last;
}

function sleep(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

/**
 * First blocked host in the list. Two timeouts in a row stop the walk:
 * the endpoint is down, and querying every other name just burns the CI budget.
 */
async function firstBlocked(dohUrl, hosts, label) {
  let answered = 0;
  let consecutiveTimeouts = 0;
  for (const host of hosts) {
    try {
      const result = await providerBlocks(dohUrl, host);
      answered++;
      consecutiveTimeouts = 0;
      if (result.blocked) return { host, result, answered, unreachable: false };
    } catch (err) {
      const message = err?.message || String(err);
      console.error(`  ${label} query ${host} failed: ${message}`);
      if (/timeout/i.test(message)) {
        consecutiveTimeouts++;
        if (consecutiveTimeouts >= 2) return { host: null, result: null, answered, unreachable: true };
      }
    }
  }
  return { host: null, result: null, answered, unreachable: answered === 0 };
}

const cfCache = new Map();
async function cloudflare(host) {
  if (!cfCache.has(host)) {
    cfCache.set(host, dohQueryRetry("https://cloudflare-dns.com/dns-query", host));
  }
  return cfCache.get(host);
}

/** Same decision as resolveWithConfirmation: sinkhole, or NXDOMAIN that Cloudflare can resolve. */
async function providerBlocks(dohUrl, host) {
  const primary = await dohQueryRetry(dohUrl, host);
  const kind = classifyDnsAnswer(primary).kind;
  if (kind === "sinkhole") return { blocked: true, kind };
  if (kind === "allow") return { blocked: false, kind };
  if (kind !== "nxdomain") return { blocked: false, kind };
  const ref = classifyDnsAnswer(await cloudflare(host));
  if (ref.kind === "allow" || ref.kind === "sinkhole") return { blocked: true, kind: "nxdomain-block" };
  return { blocked: false, kind: "nonexistent" };
}

function probeOnce(url) {
  const r = spawnSync(
    "curl",
    ["-sS", "-o", "/dev/null", "-w", "%{http_code}", "--max-time", "15", "-I", "-L", "--max-redirs", "4", url],
    { encoding: "utf8" }
  );
  const code = Number((r.stdout || "").trim());
  if (r.status !== 0 || !(code >= 200 && code < 500)) {
    return { ok: false, detail: `curl ${r.status} http ${r.stdout.trim()} ${(r.stderr || "").trim()}` };
  }
  return { ok: true, code };
}

/** A blocked canary must still load on an unfiltered network. Retry a dropped TLS handshake before failing. */
async function probeLoads(url) {
  let last = probeOnce(url);
  for (let attempt = 2; attempt <= 3 && !last.ok; attempt++) {
    console.error(`  unfiltered load of ${url} failed (${last.detail}); retry ${attempt}/3`);
    await sleep(2000 * (attempt - 1));
    last = probeOnce(url);
  }
  return last;
}

const deps = {
  resolve: async () => {
    throw new Error("resolver should not be queried");
  },
  reach: async () => true,
  ruleHosts: async () => new Set(),
};

const alternate = await verifyProtection(getServerById("alternate"), deps);
if (alternate.status !== "cannot-auto" || alternate.reason !== "no-doh") {
  fail(`Alternate DNS should degrade (no DoH), got ${alternate.status}/${alternate.reason}`);
}
const cloudflareServer = await verifyProtection(getServerById("cloudflare"), deps);
if (cloudflareServer.status !== "cannot-auto" || cloudflareServer.reason !== "unfiltered") {
  fail(`Cloudflare should degrade (unfiltered), got ${cloudflareServer.status}/${cloudflareServer.reason}`);
}

const quad9 = getServerById("quad9");
const logic = await verifyProtection(quad9, {
  resolve: async (_doh, host) => ({ error: null, blocked: host === "isitblocked.org", kind: "nxdomain-block" }),
  reach: async (url) => !url.includes("isitblocked.org"),
  ruleHosts: async () => new Set(),
});
if (logic.status !== "protected" || logic.canary !== "isitblocked.org") {
  fail(`Quad9 logic check failed: ${JSON.stringify(logic)}`);
}
const notActive = await verifyProtection(quad9, {
  resolve: async (_doh, host) => ({ error: null, blocked: host === "isitblocked.org" }),
  reach: async () => true,
  ruleHosts: async () => new Set(),
});
if (notActive.status !== "not-active") {
  fail(`expected not-active when Chrome can still reach the canary, got ${notActive.status}`);
}

const preferHttps = await verifyProtection(quad9, {
  resolve: async (_doh, host) => ({
    error: null,
    blocked: host === "malware.wicar.org" || host === "isitblocked.org",
  }),
  reach: async (url) => !String(url).includes("malware.wicar.org"),
  ruleHosts: async () => new Set(),
});
if (preferHttps.status !== "protected" || preferHttps.canary !== "malware.wicar.org") {
  fail(`Quad9 must prefer the HTTPS canary, got ${JSON.stringify(preferHttps)}`);
}

const httpBlocked = await verifyProtection(quad9, {
  resolve: async (_doh, host) => ({ error: null, blocked: host === "isitblocked.org" }),
  reach: async (url) => !String(url).startsWith("http://"),
  ruleHosts: async () => new Set(),
});
if (httpBlocked.status === "protected") {
  fail("plain-HTTP failure must not be reported as protection");
}
if (httpBlocked.status !== "inconclusive" || httpBlocked.reason !== "http-blocked") {
  fail(`expected inconclusive/http-blocked, got ${JSON.stringify(httpBlocked)}`);
}

const liveIds = DNS_SERVERS.filter((s) => s.filtering && s.doh).map((s) => s.id).sort();
const expected = [...FILTERING_DOH].sort();
if (liveIds.join(",") !== expected.join(",")) {
  fail(`filtering DoH providers changed:\n  have ${liveIds.join(",")}\n  want ${expected.join(",")}`);
}

console.log("graceful degradation ok (no DoH, unfiltered, not-yet-active)");

if (process.env.SKIP_LIVE_CANARIES === "1") {
  console.log("live canary probes skipped (SKIP_LIVE_CANARIES=1)");
} else for (const id of FILTERING_DOH) {
  const server = getServerById(id);
  const specific = PROVIDER_CANARIES[id] || [];
  if (!specific.length) {
    fail(`${id} has no provider-specific canary`);
    continue;
  }
  let chosen = null;
  let detail = null;
  let last = null;
  for (let attempt = 1; attempt <= 4; attempt++) {
    last = await firstBlocked(server.doh, specific, id);
    if (!last.host && last.answered > 0 && !last.unreachable) {
      const rest = canariesFor(server).filter((host) => !specific.includes(host));
      const more = await firstBlocked(server.doh, rest, id);
      if (more.host) last = more;
      else if (more.answered > 0) last = { ...last, answered: last.answered + more.answered, unreachable: false };
    }
    if (last.host) {
      chosen = last.host;
      detail = last.result;
      break;
    }
    if (!last.unreachable) break;
    if (attempt < 4) {
      console.error(`  ${id}: resolver unreachable, retrying (${attempt}/3)`);
      await sleep(4000 * attempt);
    }
  }
  if (!chosen) {
    const why = last?.unreachable ? "resolver unreachable after retries" : "no canary was blocked";
    fail(`${id}: ${why} (${specific.join(", ")})`);
    continue;
  }
  const url = canaryProbeUrl(chosen);
  const load = await probeLoads(url);
  if (!load.ok) {
    fail(`${id}: ${chosen} is blocked at DNS but ${url} does not load unfiltered (${load.detail}) — Verify would false-report protected`);
    continue;
  }
  console.log(`  ${id}: blocks ${chosen} (${detail.kind}), unfiltered ${url} → HTTP ${load.code}`);
}

if (process.exitCode) {
  console.error("\ncanary check failed");
  process.exit(process.exitCode);
}
console.log(`canaries ok: ${FILTERING_DOH.length} filtering providers`);
