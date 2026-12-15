import { t, applyI18n } from "../lib/i18n.js";

applyI18n();

const status = document.getElementById("status");

document.getElementById("btn-open-popup").addEventListener("click", async () => {
  try {
    // Chrome 127+: opens the toolbar popup from a user gesture
    await chrome.action.openPopup();
  } catch {
    status.hidden = false;
    status.textContent = t("welcomePinHint");
  }
});

document.getElementById("btn-open-secure").addEventListener("click", () => {
  chrome.runtime.sendMessage({ type: "OPEN_CHROME_SECURITY" });
});
