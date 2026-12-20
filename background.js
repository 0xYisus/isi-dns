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
import { installMaskNavigation } from "./filter/mask-listeners.js";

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

const DEFAULT_ICON = {
  16: "icons/icon16.png",
  32: "icons/icon32.png",
  48: "icons/icon48.png",
};

/** Badge tracks the latest successful Verify, including one done before "Set". */
async function refreshBadge() {
  const data = await chrome.storage.local.get(["lastVerifiedId", "lastVerifiedAt"]);
  const verified = Boolean(data.lastVerifiedId && data.lastVerifiedAt);
  if (verified) {
    await chrome.action.setIcon({ path: iconPaths("on") });
    await chrome.action.setBadgeBackgroundColor({ color: "#16A34A" });
    await chrome.action.setBadgeText({ text: "OK" });
    const title = chrome.i18n.getMessage("badgeVerifiedTitle");
    if (title) await chrome.action.setTitle({ title });
    return;
  }
  await chrome.action.setIcon({ path: DEFAULT_ICON });
  await chrome.action.setBadgeText({ text: "" });
  const title = chrome.i18n.getMessage("actionTitle");
  if (title) await chrome.action.setTitle({ title });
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

/** Edge uses edge:// settings; Chrome and other Chromium browsers keep chrome://. */
function isMicrosoftEdge() {
  return typeof navigator !== "undefined" && String(navigator.userAgent || "").includes("Edg/");
}

function browserSecuritySettingsUrl() {
  return isMicrosoftEdge()
    ? "edge://settings/privacy/security"
    : "chrome://settings/security";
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
  // One tab only. The bridge page opens the OS settings link itself.
  await openTab(bridge);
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
 *
 * webNavigation is an optional permission (Mask only). Register synchronously
 * when it is already granted so Chrome keeps waking the worker; otherwise
 * attach from permissions.onAdded after the user turns Mask on.
 */
async function onBeforeNavigate(details) {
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
}

async function onCommitted(details) {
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
}

// Top-level: no await before this. See filter/mask-listeners.js.
installMaskNavigation(chrome, {
  onBeforeNavigate,
  onCommitted,
  onPermissionRemoved() {
    chrome.storage.local.set({ filterEnabled: false }).catch(() => {});
    clearBlockRules();
    clearFilterCache();
    refreshBadge();
  },
});

let reverifyInFlight = null;

/** Re-run the last successful check. Offline or "can't tell" leaves the badge. */
export async function silentReverify() {
  if (reverifyInFlight) return reverifyInFlight;
  reverifyInFlight = (async () => {
    const { lastVerifiedId } = await chrome.storage.local.get("lastVerifiedId");
    if (!lastVerifiedId) return { status: "none" };
    const server = getServerById(lastVerifiedId);
    if (!server) {
      await chrome.storage.local.remove(["lastVerifiedAt", "lastVerifiedId"]);
      return { status: "cleared" };
    }
    const result = await verifyProtection(server);
    await applyVerifyResult(server.id, result);
    return result;
  })();
  try {
    return await reverifyInFlight;
  } finally {
    reverifyInFlight = null;
  }
}

async function applyVerifyResult(serverId, result) {
  if (result.status === "protected") {
    await chrome.storage.local.set({
      lastVerifiedAt: Date.now(),
      lastVerifiedId: serverId,
    });
    return;
  }
  if (result.status === "not-active" || (result.status === "cannot-auto" && result.reason !== "http-blocked")) {
    const cur = await chrome.storage.local.get("lastVerifiedId");
    if (cur.lastVerifiedId === serverId) {
      await chrome.storage.local.remove(["lastVerifiedAt", "lastVerifiedId"]);
    }
  }
}

chrome.runtime.onStartup.addListener(() => {
  silentReverify();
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
  if (changes.lastVerifiedId || changes.lastVerifiedAt) refreshBadge();
});

chrome.runtime.onMessage.addListener((message, _sender, sendResponse) => {
  if (message?.type === "ACTIVATE_DNS") {
    (async () => {
      const server = getServerById(message.serverId);
      if (!server) {
        sendResponse({ ok: false, error: chrome.i18n.getMessage("errUnknownServer") });
        return;
      }
      const prev = await chrome.storage.local.get("lastVerifiedId");
      await chrome.storage.local.set({
        [STORAGE_KEYS.activeId]: server.id,
        [STORAGE_KEYS.answers]: message.answers || null,
        [STORAGE_KEYS.activatedAt]: Date.now(),
        [STORAGE_KEYS.setupDone]: false,
        [STORAGE_KEYS.filterEnabled]: false,
      });
      if (prev.lastVerifiedId !== server.id) {
        await chrome.storage.local.remove(["lastVerifiedAt", "lastVerifiedId"]);
      }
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
    openTab(browserSecuritySettingsUrl());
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
      await openTab(browserSecuritySettingsUrl());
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
        if (server) await applyVerifyResult(server.id, result);
        sendResponse({ ok: true, ...result });
      } catch (err) {
        sendResponse({ ok: false, error: String(err?.message || err) });
      }
    })();
    return true;
  }

  if (message?.type === "SILENT_REVERIFY") {
    (async () => {
      try {
        const result = await silentReverify();
        sendResponse({ ok: true, ...(result || {}) });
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
