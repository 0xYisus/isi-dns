/**
 * Tiny i18n helper on top of chrome.i18n (locales in /_locales).
 * Chrome picks the locale from the browser UI language (en / es / fr),
 * falling back to default_locale "en".
 */

export function t(key, substitutions) {
  const msg = chrome.i18n.getMessage(key, substitutions);
  return msg || key;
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
