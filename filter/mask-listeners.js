/**
 * Register Mask's webNavigation listeners.
 *
 * Call this once from the service worker's top level, before any await.
 * Chrome only wakes a worker for events whose listeners were added during
 * that initial turn, so when the optional permission is already granted the
 * addListener calls below run synchronously. permissions.contains repeats
 * the attach on startup in case the API object is not ready on the first
 * line, permissions.onAdded covers turning Mask on later, and
 * runtime.onStartup covers the next browser start.
 */

export function installMaskNavigation(chromeApi, handlers) {
  const state = { attached: false };

  function attach() {
    if (state.attached) return true;
    const nav = chromeApi.webNavigation;
    if (!nav?.onBeforeNavigate?.addListener || !nav?.onCommitted?.addListener) {
      return false;
    }
    try {
      nav.onBeforeNavigate.addListener(handlers.onBeforeNavigate);
      nav.onCommitted.addListener(handlers.onCommitted);
      state.attached = true;
      return true;
    } catch {
      return false;
    }
  }

  function detach() {
    if (!state.attached) return;
    try {
      chromeApi.webNavigation?.onBeforeNavigate?.removeListener?.(handlers.onBeforeNavigate);
      chromeApi.webNavigation?.onCommitted?.removeListener?.(handlers.onCommitted);
    } catch {
      /* permission already gone */
    }
    state.attached = false;
  }

  // Synchronous top-level registration when the permission is already held.
  attach();

  try {
    chromeApi.permissions.contains({ permissions: ["webNavigation"] }, (granted) => {
      if (chromeApi.runtime?.lastError) return;
      if (granted) attach();
    });
  } catch {
    /* permissions API unavailable */
  }

  try {
    chromeApi.permissions.onAdded.addListener((added) => {
      if (added?.permissions?.includes("webNavigation")) attach();
    });
  } catch {
    /* ignore */
  }

  try {
    chromeApi.runtime.onStartup.addListener(() => {
      attach();
    });
  } catch {
    /* ignore */
  }

  try {
    chromeApi.permissions.onRemoved.addListener((removed) => {
      const lostNav = Boolean(removed?.permissions?.includes("webNavigation"));
      const lostHosts = (removed?.origins || []).some((origin) => String(origin).includes("*"));
      if (!lostNav && !lostHosts) return;
      if (lostNav) detach();
      handlers.onPermissionRemoved?.({ lostNav, lostHosts });
    });
  } catch {
    /* ignore */
  }

  return {
    attach,
    detach,
    isAttached: () => state.attached,
  };
}
