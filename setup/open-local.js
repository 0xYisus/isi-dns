/**
 * Bridge page: opens OS network / DNS settings (not just instructions).
 * Deep links work best from a real click; we also try automatically.
 */
import { getServerById } from "../data/servers.js";
import { t, applyI18n } from "../lib/i18n.js";

applyI18n();

const params = new URLSearchParams(location.search);
const serverId = params.get("id");
const server = serverId ? getServerById(serverId) : null;
const osHint = params.get("os") || "unknown";

const DEEP_LINKS = {
  win: "ms-settings:network",
  mac: "x-apple.systempreferences:com.apple.preference.network",
  cros: "chrome://settings/internet",
};
const deepLink = DEEP_LINKS[osHint] ?? null;

const OS_LABEL_KEYS = {
  win: "osWin",
  mac: "osMac",
  cros: "osCros",
  linux: "osLinux",
  android: "osAndroid",
};
const STEP_KEYS = {
  win: ["stepsWin1", "stepsWin2", "stepsWin3"],
  mac: ["stepsMac1", "stepsMac2", "stepsMac3"],
  cros: ["stepsCros1", "stepsCros2", "stepsCros3"],
};

const $ = (id) => document.getElementById(id);
const status = $("status");

$("lede").textContent = t("localLede", [t(OS_LABEL_KEYS[osHint] || "osUnknown")]);

if (server) {
  $("name").textContent = server.name;
  $("ipv4").textContent = server.ipv4;
  $("ipv4-2").textContent = server.ipv4Secondary || "—";
  $("doh").textContent = server.chromeDohTemplate || server.doh || "—";
} else {
  $("name").textContent = t("localSelectedDns");
}

const steps = STEP_KEYS[osHint] || ["stepsOther1", "stepsOther2", "stepsOther3"];
$("steps").replaceChildren(
  ...steps.map((key) => {
    const li = document.createElement("li");
    li.textContent = t(key);
    return li;
  })
);

const openBtn = $("btn-open-local");
if (deepLink) {
  openBtn.hidden = false;
  openBtn.href = deepLink;
} else {
  openBtn.hidden = true;
  status.textContent = t("localNoDeepLink");
}

async function copyText(text) {
  if (!text || text === "—") return;
  try {
    await navigator.clipboard.writeText(text);
  } catch {
    const ta = document.createElement("textarea");
    ta.value = text;
    document.body.appendChild(ta);
    ta.select();
    document.execCommand("copy");
    ta.remove();
  }
}

openBtn.addEventListener("click", (e) => {
  if (!deepLink) return;
  e.preventDefault();
  window.location.href = deepLink;
  status.textContent = t("statusOpeningLocal");
});

$("btn-open-chrome").addEventListener("click", () => {
  chrome.runtime.sendMessage({ type: "OPEN_CHROME_SECURITY" });
});

$("btn-copy-ip").addEventListener("click", async () => {
  if (!server) return;
  await copyText(server.ipv4);
  status.textContent = t("statusCopiedIp", [server.ipv4]);
});

// Try to open the OS settings automatically once the page has painted.
if (deepLink) {
  status.textContent = t("statusOpeningLocal");
  setTimeout(() => {
    try {
      window.location.href = deepLink;
    } catch {
      status.textContent = t("localCouldNotOpen");
    }
  }, 250);
} else if (server) {
  status.textContent = t("localIpReady", [server.ipv4]);
}
