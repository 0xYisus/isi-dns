/**
 * Verify: is Chrome actually resolving through the chosen filtering DNS?
 *
 * Method (no extra permissions):
 * 1. Ask the chosen provider over DoH which of its own harmless test domains
 *    it blocks (Quad9's isitblocked.org, OpenDNS's phishing demo, the WICAR
 *    malware-test host, ad-network hosts, …). A block must be a sinkhole or an
 *    NXDOMAIN that the unfiltered reference resolver confirms as a real name
 *    (same logic as Mask).
 * 2. Make sure Chrome can reach a normal site (control), so we never report
 *    "protected" just because the network is down.
 * 3. Let Chrome itself fetch the test domain (no-cors, no credentials). Chrome
 *    resolves it with whatever DNS it really uses. If the request fails, the
 *    name was blocked; if it succeeds, Chrome is not using a filtering DNS.
 *
 * Nothing about the user is sent: only fixed test hostnames.
 */

import { resolveWithConfirmation } from "./doh.js";

/**
 * Shared harmless canaries, tried after a provider's own list.
 * Every name here resolves on an unfiltered resolver and answers HTTP(S),
 * so a failed Chrome fetch means the filter is in the path — not a dead site.
 */
export const SHARED_CANARIES = [
  "internetbadguys.com", // OpenDNS / Cisco phishing demo page, safe by design
  "malware.wicar.org", // WICAR malware-test host, not a live campaign
  "doubleclick.net", // ad network
  "secure.eicar.org", // EICAR test site
  "www.eicar.org",
  "pagead2.googlesyndication.com",
  "googlesyndication.com",
];

/** @deprecated use SHARED_CANARIES — kept so older notes still find the list */
export const CANARY_HOSTS = SHARED_CANARIES;

/**
 * First match the provider actually blocks wins. Checked December 2026:
 * each name is blocked by that resolver and still loads on an unfiltered one.
 * Quad9's own test name (isitblocked.org) has no working TLS, so its probe is HTTP.
 */
export const PROVIDER_CANARIES = {
  quad9: ["isitblocked.org", "malware.wicar.org"],
  "opendns-family": ["internetbadguys.com"],
  adguard: ["doubleclick.net", "malware.wicar.org"],
  "adguard-family": ["doubleclick.net", "malware.wicar.org"],
  controld: ["doubleclick.net", "malware.wicar.org", "internetbadguys.com"],
  cleanbrowsing: ["internetbadguys.com", "malware.wicar.org", "www.eicar.org"],
  "cleanbrowsing-adult": ["internetbadguys.com", "malware.wicar.org", "www.eicar.org"],
  "cleanbrowsing-family": ["internetbadguys.com", "malware.wicar.org", "www.eicar.org"],
  dns4eu: ["malware.wicar.org"],
  cira: ["malware.wicar.org"],
  dnsforge: ["doubleclick.net", "internetbadguys.com", "secure.eicar.org"],
};

/** Probe URLs. HTTP only where HTTPS does not complete a handshake. */
export const CANARY_PROBE_URLS = {
  "isitblocked.org": "http://isitblocked.org/",
  "internetbadguys.com": "https://internetbadguys.com/",
  "malware.wicar.org": "https://malware.wicar.org/",
  "doubleclick.net": "https://doubleclick.net/",
  "secure.eicar.org": "https://secure.eicar.org/",
  "www.eicar.org": "https://www.eicar.org/",
  "pagead2.googlesyndication.com": "https://pagead2.googlesyndication.com/",
  "googlesyndication.com": "https://googlesyndication.com/",
};

export function canariesFor(server) {
  const specific = (server && PROVIDER_CANARIES[server.id]) || [];
  const out = [];
  for (const host of [...specific, ...SHARED_CANARIES]) {
    if (!out.includes(host)) out.push(host);
  }
  return out;
}

export function canaryProbeUrl(host) {
  return CANARY_PROBE_URLS[host] || `https://${host}/`;
}

/** A normal, highly available site used as a connectivity control. */
export const CONTROL_URL = "https://www.wikipedia.org/favicon.ico";

/** Providers' own "am I using you?" pages, where they exist. */
export const OFFICIAL_TEST_URLS = {
  quad9: "https://on.quad9.net/",
  "opendns-family": "https://welcome.opendns.com/",
  adguard: "https://adguard.com/en/test.html",
  "adguard-family": "https://adguard.com/en/test.html",
  cloudflare: "https://one.one.one.one/help/",
  dns4eu: "https://test.joindns4.eu/",
  cira: "https://www.cira.ca/en/canadian-shield/faq-public/",
  cleanbrowsing: "https://cleanbrowsing.org/filters",
  "cleanbrowsing-adult": "https://cleanbrowsing.org/filters",
  "cleanbrowsing-family": "https://cleanbrowsing.org/filters",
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

  if (!server || !server.doh) {
    return { status: "cannot-auto", reason: "no-doh", officialTestUrl };
  }
  if (server.filtering === false) {
    return { status: "cannot-auto", reason: "unfiltered", officialTestUrl };
  }

  // 1. Which harmless canary does this provider block?
  const masked = await ruleHosts();
  const candidates = canariesFor(server).filter((h) => !masked.has(h));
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
  const reached = await reach(canaryProbeUrl(canary));
  return {
    status: reached ? "not-active" : "protected",
    canary,
    officialTestUrl,
  };
}
