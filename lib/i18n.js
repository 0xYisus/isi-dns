/**
 * Tiny i18n helper on top of chrome.i18n (locales in /_locales).
 * Chrome picks the locale from the browser UI language (en / es / fr),
 * falling back to default_locale "en".
 */

/** Microsoft Edge Chromium includes "Edg/" in the user agent. */
export function isMicrosoftEdge() {
  return typeof navigator !== "undefined" && String(navigator.userAgent || "").includes("Edg/");
}

/** Chrome-oriented keys that have Edge wording. Values are the Edge message keys. */
export const EDGE_I18N = {
  setupStep1: "setupStep1Edge",
  setupStep2: "setupStep2Edge",
  btnSetSecureDns: "btnSetSecureDnsEdge",
  btnSecureDnsShort: "btnSecureDnsShortEdge",
  setupLead: "setupLeadEdge",
  btnOpenChromeSecure: "btnOpenChromeSecureEdge",
  welcomeLede: "welcomeLedeEdge",
  welcomeStep2Title: "welcomeStep2TitleEdge",
  welcomeStep2Body: "welcomeStep2BodyEdge",
  localDohLabel: "localDohLabelEdge",
  btnOffHint: "btnOffHintEdge",
  statusDohCopied: "statusDohCopiedEdge",
  btnCopiedSetInChrome: "btnCopiedSetInChromeEdge",
};

export function t(key, substitutions) {
  const msg = chrome.i18n.getMessage(key, substitutions);
  return msg || key;
}

/** Same as t(), but uses Edge copy when the browser is Microsoft Edge. */
export function tBrowser(key, substitutions) {
  if (isMicrosoftEdge() && EDGE_I18N[key]) return t(EDGE_I18N[key], substitutions);
  return t(key, substitutions);
}

function applyEdgeCopy(root) {
  if (!isMicrosoftEdge()) return;
  root.querySelectorAll("[data-i18n]").forEach((el) => {
    const edgeKey = EDGE_I18N[el.dataset.i18n];
    if (edgeKey) el.textContent = t(edgeKey);
  });
  root.querySelectorAll("[data-i18n-title]").forEach((el) => {
    const edgeKey = EDGE_I18N[el.dataset.i18nTitle];
    if (edgeKey) el.setAttribute("title", t(edgeKey));
  });
}

/** Fill every element marked with data-i18n* attributes. */
export function applyI18n(root = document) {
  root.querySelectorAll("[data-i18n]").forEach((el) => {
    el.textContent = t(el.dataset.i18n);
  });
  root.querySelectorAll("[data-i18n-placeholder]").forEach((el) => {
    el.setAttribute("placeholder", t(el.dataset.i18nPlaceholder));
  });
  root.querySelectorAll("[data-i18n-title]").forEach((el) => {
    el.setAttribute("title", t(el.dataset.i18nTitle));
  });
  root.querySelectorAll("[data-i18n-aria]").forEach((el) => {
    el.setAttribute("aria-label", t(el.dataset.i18nAria));
  });
  applyEdgeCopy(root);
  if (root === document) {
    const lang = (chrome.i18n.getUILanguage() || "en").split("-")[0];
    document.documentElement.lang = ["en", "es", "fr"].includes(lang) ? lang : "en";
    const titleKey = document.documentElement.dataset.i18nDocTitle;
    if (titleKey) document.title = t(titleKey);
  }
}

/** Translate a provider feature label (data stays in English as the key). */
export function featureLabel(feature) {
  const key = "feat_" + feature.toLowerCase().replace(/[^a-z0-9]+/g, "_");
  const msg = chrome.i18n.getMessage(key);
  return msg || feature;
}
