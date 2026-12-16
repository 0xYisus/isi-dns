// Unit-tests Mask listener registration without Chrome.
// The service worker must addListener during its initial turn when the
// optional permission is already granted, and again when it is granted later.
import { installMaskNavigation } from "../filter/mask-listeners.js";

function fail(msg) {
  console.error(msg);
  process.exit(1);
}

function navApi() {
  const before = [];
  const committed = [];
  return {
    before,
    committed,
    api: {
      onBeforeNavigate: {
        addListener(fn) {
          before.push(fn);
        },
        removeListener(fn) {
          const i = before.indexOf(fn);
          if (i >= 0) before.splice(i, 1);
        },
      },
      onCommitted: {
        addListener(fn) {
          committed.push(fn);
        },
        removeListener(fn) {
          const i = committed.indexOf(fn);
          if (i >= 0) committed.splice(i, 1);
        },
      },
    },
  };
}

function harness({ grantedAtStart = false } = {}) {
  const nav = grantedAtStart ? navApi() : null;
  const contains = [];
  const added = [];
  const removed = [];
  const startup = [];
  const removedEvents = [];
  const handlers = {
    onBeforeNavigate() {},
    onCommitted() {},
    onPermissionRemoved(info) {
      removedEvents.push(info);
    },
  };
  const chromeApi = {
    runtime: {
      lastError: null,
      onStartup: { addListener(fn) { startup.push(fn); } },
    },
    permissions: {
      contains(_query, cb) {
        contains.push(cb);
      },
      onAdded: { addListener(fn) { added.push(fn); } },
      onRemoved: { addListener(fn) { removed.push(fn); } },
    },
    webNavigation: nav?.api,
  };
  const installed = installMaskNavigation(chromeApi, handlers);
  return { chromeApi, nav, contains, added, removed, startup, removedEvents, handlers, installed, navApi };
}

// 1. Permission already granted: listeners exist before any callback runs.
{
  const h = harness({ grantedAtStart: true });
  if (!h.installed.isAttached()) fail("startup grant: not attached synchronously");
  if (h.nav.before.length !== 1 || h.nav.committed.length !== 1) {
    fail("startup grant: listeners were not added at the top level");
  }
  if (h.nav.before[0] !== h.handlers.onBeforeNavigate) fail("startup grant: wrong before listener");
  h.contains[0]?.(true);
  if (h.nav.before.length !== 1) fail("startup grant: contains() attached a second listener");
  console.log("mask listeners: synchronous when permission is already granted");
}

// 2. Not granted yet: nothing attached. onAdded then attaches exactly once.
{
  const h = harness({ grantedAtStart: false });
  if (h.installed.isAttached()) fail("no permission: attached too early");
  h.contains[0]?.(false);
  if (h.installed.isAttached()) fail("contains(false) attached listeners");
  const later = h.navApi();
  h.chromeApi.webNavigation = later.api;
  h.added[0]?.({ permissions: ["webNavigation"] });
  if (!h.installed.isAttached() || later.before.length !== 1 || later.committed.length !== 1) {
    fail("onAdded did not attach webNavigation listeners");
  }
  h.added[0]?.({ permissions: ["webNavigation"] });
  if (later.before.length !== 1) fail("onAdded attached twice");
  console.log("mask listeners: attach when the permission is granted later");
}

// 3. Browser restart: onStartup attaches if the API is present.
{
  const h = harness({ grantedAtStart: false });
  const later = h.navApi();
  h.chromeApi.webNavigation = later.api;
  h.startup[0]?.();
  if (!h.installed.isAttached()) fail("onStartup did not attach");
  console.log("mask listeners: attach on browser startup");
}

// 4. Revoking webNavigation detaches and tells the caller.
{
  const h = harness({ grantedAtStart: true });
  h.removed[0]?.({ permissions: ["webNavigation"], origins: [] });
  if (h.installed.isAttached()) fail("onRemoved left listeners attached");
  if (h.nav.before.length !== 0) fail("onRemoved did not remove the listener");
  if (!h.removedEvents[0]?.lostNav) fail("onRemoved did not notify");
  console.log("mask listeners: detach when the permission is removed");
}

// 5. Losing only host access notifies without requiring webNavigation to be gone.
{
  const h = harness({ grantedAtStart: true });
  h.removed[0]?.({ permissions: [], origins: ["https://*/*"] });
  if (!h.installed.isAttached()) fail("host removal should keep navigation listeners");
  if (!h.removedEvents[0]?.lostHosts) fail("host removal was not reported");
  console.log("mask listeners: host revocation is reported");
}

console.log("mask listeners ok");
