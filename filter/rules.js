/**
 * Dynamic declarativeNetRequest rules for hosts confirmed blocked.
 * No check.html interstitial — first visit may briefly load, then we rule + redirect.
 *
 * Rule IDs are derived from the dynamic rules Chrome already holds, never from
 * an in-memory counter: dynamic rules survive service-worker restarts and
 * browser restarts, so an in-memory map would reuse IDs and silently overwrite
 * rules for hosts blocked earlier. All updates are serialized through one queue.
 */

const RULE_ID_BASE = 10000;
const SUB_OFFSET = 50000; // sub-resource rule id = main id + SUB_OFFSET
const MAX_DYNAMIC_HOSTS = 400;

const SUB_TYPES = [
  "sub_frame",
  "script",
  "xmlhttprequest",
  "image",
  "media",
  "font",
  "stylesheet",
  "ping",
  "websocket",
];

let queue = Promise.resolve();

/** Run DNR updates one at a time so concurrent navigations cannot race on IDs. */
function serialize(task) {
  const run = queue.then(task, task);
  queue = run.catch(() => {});
  return run;
}

function isMainRule(rule) {
  return rule.id >= RULE_ID_BASE && rule.id < RULE_ID_BASE + SUB_OFFSET;
}

export function clearBlockRules() {
  return serialize(async () => {
    try {
      const existing = await chrome.declarativeNetRequest.getDynamicRules();
      const removeRuleIds = existing
        .map((r) => r.id)
        .filter((id) => id >= RULE_ID_BASE);
      if (removeRuleIds.length) {
        await chrome.declarativeNetRequest.updateDynamicRules({ removeRuleIds });
      }
    } catch (err) {
      console.warn("clearBlockRules", err);
    }
  });
}

/**
 * main_frame → extension blocked page; other types → block.
 * Idempotent: a host that already has a rule is left untouched.
 */
export function addBlockRuleForHost(host) {
  return serialize(async () => {
    if (!host || host.length > 200) return;
    host = host.toLowerCase();

    try {
      const existing = await chrome.declarativeNetRequest.getDynamicRules();
      const mains = existing.filter(isMainRule);

      if (mains.some((r) => r.condition?.requestDomains?.[0] === host)) {
        return; // already blocked
      }

      const removeRuleIds = [];
      // Evict the oldest (lowest id) hosts when at capacity
      if (mains.length >= MAX_DYNAMIC_HOSTS) {
        const sorted = [...mains].sort((a, b) => a.id - b.id);
        const excess = mains.length - MAX_DYNAMIC_HOSTS + 1;
        for (const r of sorted.slice(0, excess)) {
          removeRuleIds.push(r.id, r.id + SUB_OFFSET);
        }
      }

      const maxId = mains.reduce((m, r) => Math.max(m, r.id), RULE_ID_BASE - 1);
      let id = maxId + 1;
      if (id >= RULE_ID_BASE + SUB_OFFSET) {
        // ID space exhausted after many evictions: reuse the lowest free id
        const used = new Set(mains.map((r) => r.id));
        id = RULE_ID_BASE;
        while (used.has(id) && !removeRuleIds.includes(id)) id++;
      }

      const mainRule = {
        id,
        priority: 1,
        action: {
          type: "redirect",
          redirect: { extensionPath: "/blocked/blocked.html" },
        },
        condition: {
          requestDomains: [host],
          resourceTypes: ["main_frame"],
        },
      };

      const subRule = {
        id: id + SUB_OFFSET,
        priority: 1,
        action: { type: "block" },
        condition: {
          requestDomains: [host],
          resourceTypes: SUB_TYPES,
        },
      };

      await chrome.declarativeNetRequest.updateDynamicRules({
        removeRuleIds,
        addRules: [mainRule, subRule],
      });
    } catch (err) {
      console.warn("addBlockRuleForHost", host, err);
    }
  });
}
