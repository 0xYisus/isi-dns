import { getServerById } from "../data/servers.js";
import { resolveWithConfirmation } from "./doh.js";

const STORAGE = {
  activeId: "activeDnsId",
  filterEnabled: "filterEnabled",
  failClosed: "failClosed",
};

const CACHE_KEY = "filterHostCache";
const CACHE_TTL_MS = 5 * 60 * 1000;
const MAX_CACHE = 2000;

/** In-memory mirror; authoritative copy lives in chrome.storage.session. */
let memCache = new Map();
let cacheLoaded = false;

async function ensureCacheLoaded() {
  if (cacheLoaded) return;
  cacheLoaded = true;
  try {
    const data = await chrome.storage.session.get(CACHE_KEY);
    const raw = data[CACHE_KEY] || {};
    const now = Date.now();
    memCache = new Map();
    for (const [host, entry] of Object.entries(raw)) {
      if (entry && now <= entry.expires) {
        memCache.set(host, entry);
      }
    }
  } catch {
    memCache = new Map();
  }
}

async function persistCache() {
  const obj = {};
  for (const [host, entry] of memCache.entries()) {
    obj[host] = entry;
  }
  try {
    await chrome.storage.session.set({ [CACHE_KEY]: obj });
  } catch {
    // session storage may be unavailable in rare contexts
  }
}

function cacheGetSync(host) {
  const hit = memCache.get(host);
  if (!hit) return null;
  if (Date.now() > hit.expires) {
    memCache.delete(host);
    return null;
  }
  return hit.blocked;
}

async function cacheGet(host) {
  await ensureCacheLoaded();
  return cacheGetSync(host);
}

async function cacheSet(host, blocked) {
  await ensureCacheLoaded();
  if (memCache.size >= MAX_CACHE) {
    const first = memCache.keys().next().value;
    memCache.delete(first);
  }
  memCache.set(host, { blocked, expires: Date.now() + CACHE_TTL_MS });
  await persistCache();
}

export async function peekFilterCache(host) {
  return cacheGet(host.toLowerCase());
}

export async function clearFilterCache() {
  memCache = new Map();
  cacheLoaded = true;
  try {
    await chrome.storage.session.remove(CACHE_KEY);
  } catch {
    /* ignore */
  }
}

function isSkippableUrl(urlString) {
  try {
    const u = new URL(urlString);
    if (!/^https?:$/i.test(u.protocol)) return true;
    if (u.hostname === "localhost" || u.hostname.endsWith(".localhost")) return true;
    if (u.hostname === "127.0.0.1" || u.hostname === "[::1]") return true;
    if (u.protocol === "chrome-extension:") return true;
    return false;
  } catch {
    return true;
  }
}

export async function getFilterState() {
  const data = await chrome.storage.local.get([
    STORAGE.activeId,
    STORAGE.filterEnabled,
    STORAGE.failClosed,
  ]);
  const server = data[STORAGE.activeId]
    ? getServerById(data[STORAGE.activeId])
    : null;
  return {
    enabled: Boolean(data[STORAGE.filterEnabled] && server?.doh),
    server,
    failClosed: Boolean(data[STORAGE.failClosed]),
  };
}

/**
 * Decide whether a navigation URL should be blocked by the active DNS filter.
 * Default fail-open on DoH errors; family profiles can opt into fail-closed.
 */
export async function shouldBlockNavigation(urlString) {
  if (isSkippableUrl(urlString)) {
    return { block: false, reason: "skip" };
  }

  const { enabled, server, failClosed } = await getFilterState();
  if (!enabled || !server?.doh) {
    return { block: false, reason: "filter-off" };
  }

  if (server.filtering === false) {
    return { block: false, reason: "unfiltered-resolver", server };
  }

  const host = new URL(urlString).hostname.toLowerCase();
  const cached = await cacheGet(host);
  if (cached !== null) {
    return {
      block: cached,
      reason: cached ? "cache-block" : "cache-allow",
      server,
      host,
    };
  }

  const result = await resolveWithConfirmation(server.doh, host);
  if (result.error || result.kind === "error") {
    if (failClosed) {
      return {
        block: true,
        reason: "doh-error-fail-closed",
        error: result.error,
        server,
        host,
      };
    }
    return {
      block: false,
      reason: "doh-error",
      error: result.error,
      server,
      host,
    };
  }

  await cacheSet(host, result.blocked);
  return {
    block: result.blocked,
    reason: result.blocked
      ? result.kind === "nxdomain-block"
        ? "doh-nxdomain-block"
        : "doh-block"
      : result.kind === "nonexistent"
        ? "nonexistent"
        : "doh-allow",
    server,
    host,
    parsed: result.parsed,
    kind: result.kind,
  };
}

export async function enableBrowserFilter(serverId, answers = null) {
  const server = getServerById(serverId);
  if (!server) return { ok: false, error: chrome.i18n.getMessage("errUnknownServer") };
  if (!server.doh) {
    return {
      ok: false,
      error: chrome.i18n.getMessage("errNoDohMask"),
    };
  }
  if (server.filtering === false) {
    return {
      ok: false,
      error: chrome.i18n.getMessage("errUnfilteredMask"),
    };
  }
  await clearFilterCache();
  const familyish = (server.tags || []).some((t) =>
    ["family", "adult"].includes(t)
  );
  await chrome.storage.local.set({
    [STORAGE.activeId]: server.id,
    [STORAGE.filterEnabled]: true,
    [STORAGE.failClosed]: familyish,
    sessionAnswers: answers,
    activatedAt: Date.now(),
    setupDone: true,
  });
  return { ok: true, server };
}

export async function disableBrowserFilter() {
  await clearFilterCache();
  await chrome.storage.local.set({ [STORAGE.filterEnabled]: false });
  await chrome.storage.local.remove([
    STORAGE.activeId,
    STORAGE.failClosed,
    "sessionAnswers",
    "activatedAt",
    "setupDone",
    "lastVerifiedAt",
    "lastVerifiedId",
  ]);
}
