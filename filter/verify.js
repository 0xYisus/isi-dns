/**
 * Verify: is Chrome actually resolving through the chosen filtering DNS?
 *
 * Method (no extra permissions):
 * 1. Ask the chosen provider over DoH which harmless test domains it blocks
 *    (OpenDNS's phishing demo site, ad-network hosts). A block must be a
 *    sinkhole or an NXDOMAIN that the unfiltered reference resolver confirms
 *    as a real name (same logic as Mask).
 * 2. Make sure Chrome can reach a normal site (control), so we never report
 *    "protected" just because the network is down.
 * 3. Let Chrome itself fetch the test domain (no-cors, no credentials). Chrome
 *    resolves it with whatever DNS it really uses. If the request fails, the
 *    name was blocked; if it succeeds, Chrome is not using a filtering DNS.
 *
 * Nothing about the user is sent: only fixed test hostnames.
 */

import { resolveWithConfirmation } from "./doh.js";

/** Harmless hostnames that filtering resolvers commonly block. */
export const CANARY_HOSTS = [
  "internetbadguys.com", // OpenDNS / Cisco phishing demo page, safe by design
  "doubleclick.net", // ad network
  "googlesyndication.com", // ad network
];

/** A normal, highly available site used as a connectivity control. */
export const CONTROL_URL = "https://www.wikipedia.org/favicon.ico";

/** Providers' own "am I using you?" pages, where they exist. */
export const OFFICIAL_TEST_URLS = {
  quad9: "https://on.quad9.net/",
  "opendns-family": "https://welcome.opendns.com/",
  adguard: "https://adguard.com/en/test.html",
  "adguard-family": "https://adguard.com/en/test.html",
  cloudflare: "https://one.one.one.one/help/",
};

const PROBE_TIMEOUT_MS = 6000;

/** true = Chrome reached the URL, false = the request failed (DNS block, sinkhole, no network). */
export async function chromeCanReach(url, timeoutMs = PROBE_TIMEOUT_MS) {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);
  try {
    await fetch(url, {
      mode: "no-cors",
      cache: "no-store",
      credentials: "omit",
      redirect: "follow",
      signal: controller.signal,
    });
    return true;
  } catch {
    return false;
  } finally {
    clearTimeout(timer);
  }
}

/** Hosts that currently have a Mask rule (their requests would be blocked by us, not by DNS). */
async function maskRuleHosts() {
  try {
    const rules = await chrome.declarativeNetRequest.getDynamicRules();
    return new Set(rules.flatMap((r) => r.condition?.requestDomains || []));
  } catch {
    return new Set();
  }
}

/**
 * @param {object} server catalog entry
 * @param {object} [deps] injectable for tests
 * @returns {Promise<{status: "protected"|"not-active"|"offline"|"cannot-auto", canary?: string, officialTestUrl?: string|null}>}
 */
export async function verifyProtection(server, deps = {}) {
  const resolve = deps.resolve || resolveWithConfirmation;
  const reach = deps.reach || chromeCanReach;
  const ruleHosts = deps.ruleHosts || maskRuleHosts;
  const officialTestUrl = server ? OFFICIAL_TEST_URLS[server.id] || null : null;

  if (!server || !server.doh || server.filtering === false) {
    return { status: "cannot-auto", reason: "unfiltered", officialTestUrl };
  }

  // 1. Which harmless canaries does this provider block?
  const masked = await ruleHosts();
  const candidates = CANARY_HOSTS.filter((h) => !masked.has(h));
  let canary = null;
  for (const host of candidates) {
    const r = await resolve(server.doh, host);
    if (!r.error && r.blocked) {
      canary = host;
      break;
    }
  }
  if (!canary) {
    return { status: "cannot-auto", reason: "no-canary", officialTestUrl };
  }

  // 2. Control: Chrome must be online
  if (!(await reach(CONTROL_URL))) {
    return { status: "offline", officialTestUrl };
  }

  // 3. Does Chrome itself still reach the blocked test domain?
  const reached = await reach(`https://${canary}/`);
  return {
    status: reached ? "not-active" : "protected",
    canary,
    officialTestUrl,
  };
}
