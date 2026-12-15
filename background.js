import { getServerById } from "./data/servers.js";
import {
  shouldBlockNavigation,
  enableBrowserFilter,
  disableBrowserFilter,
  clearFilterCache,
  getFilterState,
  peekFilterCache,
} from "./filter/engine.js";
import { addBlockRuleForHost, clearBlockRules } from "./filter/rules.js";
import { resolveWithConfirmation } from "./filter/doh.js";
import { verifyProtection } from "./filter/verify.js";

const STORAGE_KEYS = {
  activeId: "activeDnsId",
  answers: "sessionAnswers",
  activatedAt: "activatedAt",
  setupDone: "setupDone",
  filterEnabled: "filterEnabled",
};

function iconPaths(tone) {
  const prefix = tone === "on" ? "icons/on" : "icons/off";
  return {
    16: `${prefix}16.png`,
    32: `${prefix}32.png`,
    48: `${prefix}48.png`,
  };
}

async function refreshBadge() {
  const state = await getFilterState();
  const active = Boolean(state.enabled && state.server);

  await chrome.action.setIcon({ path: iconPaths(active ? "on" : "off") });
  await chrome.action.setBadgeBackgroundColor({
    color: active ? "#22C55E" : "#EF4444",
  });
  await chrome.action.setBadgeText({ text: active ? "ON" : "OFF" });
}

function localSettingsUrl(os) {
  switch (os) {
    case "win":
      return "ms-settings:network";
    case "mac":
      return "x-apple.systempreferences:com.apple.preference.network";
    case "cros":
      return "chrome://settings/internet";
    default:
      return null;
  }
}

async function openTab(url) {
  try {
    await chrome.tabs.create({ url });
    return true;
  } catch (err) {
    console.warn("Failed to open tab", url, err);
    return false;
  }
}

async function openLocalNetworkSettings(serverId) {
  const info = await chrome.runtime.getPlatformInfo();
  const os = info.os || "unknown";
  const deep = localSettingsUrl(os);
  const bridge = chrome.runtime.getURL(
    `setup/open-local.html?id=${encodeURIComponent(serverId || "")}&os=${encodeURIComponent(os)}`
  );
  await openTab(bridge);
  if (deep && deep.startsWith("chrome://")) await openTab(deep);
  await openTab("chrome://settings/security");
  return { os, deep };
}

function isExtensionPage(url) {
  return Boolean(url) && url.startsWith(chrome.runtime.getURL(""));
}

function blockedPageUrl(targetUrl, host, provider) {
  const u = new URL(chrome.runtime.getURL("blocked/blocked.html"));
  if (targetUrl) u.searchParams.set("url", targetUrl);
  u.searchParams.set("host", host || "");
  if (provider) u.searchParams.set("provider", provider);
  return u.toString();
}

const pendingChecks = new Set();

/**
 * No check.html interstitial (that broke POST → GET).
 * - Known blocked host: redirect immediately on beforeNavigate (cache/session).
 * - Unknown host: let navigation proceed (preserves POST); onCommitted runs DoH
 *   and, if blocked, adds a dNR rule + redirects the tab.
 */
chrome.webNavigation.onBeforeNavigate.addListener(async (details) => {
  if (details.frameId !== 0) return;
  if (!/^https?:/i.test(details.url)) return;
  if (isExtensionPage(details.url)) return;

  const state = await getFilterState();
  if (!state.enabled || !state.server?.doh) return;

  let host = "";
  try {
    host = new URL(details.url).hostname.toLowerCase();
  } catch {
    return;
  }

  const cached = await peekFilterCache(host);
  if (cached === true) {
    try {
      await addBlockRuleForHost(host);
      await chrome.tabs.update(details.tabId, {
        url: blockedPageUrl(details.url, host, state.server.name),
      });
    } catch (err) {
      console.warn("cached block redirect failed", err);
    }
  }
  // allow / miss → do nothing here (no interstitial)
});

chrome.webNavigation.onCommitted.addListener(async (details) => {
  if (details.frameId !== 0) return;
  if (!/^https?:/i.test(details.url)) return;
  if (isExtensionPage(details.url)) return;

  const state = await getFilterState();
  if (!state.enabled || !state.server?.doh) return;

  let host = "";
  try {
    host = new URL(details.url).hostname.toLowerCase();
  } catch {
    return;
  }

  const cached = await peekFilterCache(host);
  if (cached === false) return;
  if (cached === true) {
    try {
      await addBlockRuleForHost(host);
      await chrome.tabs.update(details.tabId, {
        url: blockedPageUrl(details.url, host, state.server.name),
      });
    } catch (err) {
      console.warn("committed cached block failed", err);
    }
    return;
  }

  const key = `${details.tabId}|${host}`;
  if (pendingChecks.has(key)) return;
  pendingChecks.add(key);

  try {
    const decision = await shouldBlockNavigation(details.url);
    if (!decision.block) return;

    await addBlockRuleForHost(decision.host || host);
    // Tab may have navigated away; only rewrite if still on same host
    try {
      const tab = await chrome.tabs.get(details.tabId);
      const still =
        tab?.url && new URL(tab.url).hostname.toLowerCase() === host;
      if (still) {
        await chrome.tabs.update(details.tabId, {
          url: blockedPageUrl(
            details.url,
            decision.host || host,
            decision.server?.name || state.server.name
          ),
        });
      }
    } catch {
      /* tab closed */
    }
  } finally {
    pendingChecks.delete(key);
  }
});

chrome.runtime.onInstalled.addListener((details) => {
  refreshBadge();
  if (details.reason === "install") {
    openTab(chrome.runtime.getURL("welcome/welcome.html"));
  }
});

chrome.storage.onChanged.addListener((changes, area) => {
  if (area !== "local") return;
  if (
    changes[STORAGE_KEYS.activeId] ||
    changes[STORAGE_KEYS.filterEnabled]
  ) {
    clearFilterCache();
    clearBlockRules();
    refreshBadge();
  }
});

chrome.runtime.onMessage.addListener((message, _sender, sendResponse) => {
  if (message?.type === "ACTIVATE_DNS") {
    (async () => {
      const server = getServerById(message.serverId);
      if (!server) {
        sendResponse({ ok: false, error: chrome.i18n.getMessage("errUnknownServer") });
        return;
      }
      await chrome.storage.local.set({
        [STORAGE_KEYS.activeId]: server.id,
        [STORAGE_KEYS.answers]: message.answers || null,
        [STORAGE_KEYS.activatedAt]: Date.now(),
        [STORAGE_KEYS.setupDone]: false,
        [STORAGE_KEYS.filterEnabled]: false,
      });
      await clearFilterCache();
      await clearBlockRules();
      await refreshBadge();
      sendResponse({ ok: true, server });
    })();
    return true;
  }

  if (message?.type === "DEACTIVATE_DNS") {
    (async () => {
      await disableBrowserFilter();
      await clearBlockRules();
      await refreshBadge();
      sendResponse({ ok: true });
    })();
    return true;
  }

  if (message?.type === "MARK_SETUP_DONE") {
    (async () => {
      await chrome.storage.local.set({ [STORAGE_KEYS.setupDone]: true });
      sendResponse({ ok: true });
    })();
    return true;
  }

  if (message?.type === "OPEN_CHROME_SECURITY") {
    openTab("chrome://settings/security");
    sendResponse({ ok: true });
    return false;
  }

  if (message?.type === "OPEN_LOCAL_SETTINGS") {
    (async () => {
      const result = await openLocalNetworkSettings(message.serverId || "");
      sendResponse({ ok: true, ...result });
    })();
    return true;
  }

  if (
    message?.type === "EASY_SETUP" ||
    message?.type === "AUTO_SETUP" ||
    message?.type === "ENABLE_BROWSER_FILTER"
  ) {
    (async () => {
      const result = await enableBrowserFilter(
        message.serverId,
        message.answers || null
      );
      await clearBlockRules();
      await refreshBadge();
      if (!result.ok) {
        sendResponse(result);
        return;
      }
      await openTab("chrome://settings/security");
      sendResponse({
        ok: true,
        server: result.server,
        mode: "secure-dns-plus-mask",
      });
    })();
    return true;
  }

  if (message?.type === "GET_FILTER_STATE") {
    (async () => {
      const state = await getFilterState();
      sendResponse({ ok: true, ...state });
    })();
    return true;
  }

  if (message?.type === "VERIFY_PROTECTION") {
    (async () => {
      try {
        const server = getServerById(message.serverId);
        const result = await verifyProtection(server);
        if (result.status === "protected") {
          await chrome.storage.local.set({ lastVerifiedAt: Date.now() });
        }
        sendResponse({ ok: true, ...result });
      } catch (err) {
        sendResponse({ ok: false, error: String(err?.message || err) });
      }
    })();
    return true;
  }

  if (message?.type === "PROBE_DOH") {
    (async () => {
      const server = getServerById(message.serverId);
      if (!server?.doh) {
        sendResponse({ ok: false, error: chrome.i18n.getMessage("errNoDoh") });
        return;
      }
      try {
        const started = performance.now();
        const result = await resolveWithConfirmation(server.doh, "example.com");
        sendResponse({
          ok: !result.error,
          latencyMs: Math.round(performance.now() - started),
          blocked: result.blocked,
          kind: result.kind,
          error: result.error,
        });
      } catch (err) {
        sendResponse({ ok: false, error: String(err?.message || err) });
      }
    })();
    return true;
  }

  return false;
});

refreshBadge();
