// Classic script (page is web-accessible; keep it dependency-free).
const msg = (key, subs) => chrome.i18n.getMessage(key, subs) || key;

document.querySelectorAll("[data-i18n]").forEach((el) => {
  el.textContent = msg(el.dataset.i18n);
});
const lang = (chrome.i18n.getUILanguage() || "en").split("-")[0];
document.documentElement.lang = ["en", "es", "fr"].includes(lang) ? lang : "en";
document.title = msg("blockedDocTitle");

const params = new URLSearchParams(location.search);
const host = params.get("host") || msg("blockedUnknownHost");
const provider = params.get("provider") || msg("blockedYourDns");
document.getElementById("host").textContent = host;
document.getElementById("lede").textContent = msg("blockedLede", [provider]);

document.getElementById("btn-back").addEventListener("click", () => {
  if (history.length > 1) history.back();
  else location.href = "about:blank";
});
