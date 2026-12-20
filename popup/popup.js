import {
  DNS_SERVERS,
  QUESTIONS,
  USE_CASES,
  recommendServers,
  recommendForUseCase,
  getServerById,
} from "../data/servers.js";
import { t, tBrowser, applyI18n, featureLabel } from "../lib/i18n.js";

applyI18n();

const $ = (id) => document.getElementById(id);

const els = {
  title: $("view-title"),
  homeBtn: $("btn-home"),
  views: {
    home: $("view-home"),
    quiz: $("view-quiz"),
    recommend: $("view-recommend"),
    catalog: $("view-catalog"),
    setup: $("view-setup"),
  },
  activeCard: $("active-card"),
  activePill: $("active-pill"),
  activeName: $("active-name"),
  activeIp: $("active-ip"),
  btnHomeVerify: $("btn-home-verify"),
  homeVerifyResult: $("home-verify-result"),
  useCaseList: $("use-case-list"),
  btnStart: $("btn-start"),
  btnBrowse: $("btn-browse"),
  btnManage: $("btn-manage"),
  btnDeactivate: $("btn-deactivate"),
  progressBar: $("progress-bar"),
  stepLabel: $("step-label"),
  questionText: $("question-text"),
  options: $("options"),
  btnBack: $("btn-back"),
  btnNext: $("btn-next"),
  recommendList: $("recommend-list"),
  btnSeeAll: $("btn-see-all"),
  catalogFilter: $("catalog-filter"),
  catalogList: $("catalog-list"),
  setupName: $("setup-name"),
  setupIp: $("setup-ip"),
  setupFeatures: $("setup-features"),
  copyIpv4: $("copy-ipv4"),
  copyIpv42: $("copy-ipv4-2"),
  copyDoh: $("copy-doh"),
  btnEasySetup: $("btn-easy-setup"),
  btnVerify: $("btn-verify"),
  verifyResult: $("verify-result"),
  btnMask: $("btn-preview-filter"),
  btnCopyIp: $("btn-copy-ip"),
  btnCopyDoh: $("btn-copy-doh"),
  btnOpenLocal: $("btn-open-local"),
  btnOpenSecure: $("btn-open-secure"),
  setupStatus: $("setup-status"),
  setupHint: $("setup-hint"),
  rateCard: $("rate-card"),
  btnRate: $("btn-rate"),
  btnRateLater: $("btn-rate-later"),
  linkWelcome: $("link-welcome"),
};

const state = {
  view: "home",
  step: 0,
  answers: {},
  selectedOption: null,
  recommended: [],
  setupServer: null,
  activeId: null,
};

const TITLE_KEYS = {
  home: "titleHome",
  quiz: "titleQuiz",
  recommend: "titleRecommended",
  catalog: "titleCatalog",
  setup: "titleSetup",
};

function showView(name) {
  state.view = name;
  Object.entries(els.views).forEach(([key, node]) => {
    node.hidden = key !== name;
  });
  els.title.textContent = t(TITLE_KEYS[name] || "extShortName");
  els.title.hidden = name === "home";
  els.homeBtn.hidden = name === "home";
}

async function loadActive() {
  const data = await chrome.storage.local.get([
    "activeDnsId",
    "filterEnabled",
    "lastVerifiedId",
  ]);
  state.activeId = data.activeDnsId || null;
  const server = state.activeId ? getServerById(state.activeId) : null;
  if (!server) {
    els.activeCard.hidden = true;
    return;
  }
  els.activeCard.hidden = false;
  const verified = data.lastVerifiedId === server.id;
  if (verified && data.filterEnabled) els.activePill.textContent = t("pillMaskVerified");
  else if (verified) els.activePill.textContent = t("pillVerified");
  else els.activePill.textContent = data.filterEnabled ? t("pillMaskOn") : t("pillSelected");
  els.activeName.textContent = server.name;
  els.activeIp.textContent = server.ipv4;
  els.btnHomeVerify.hidden = !server.doh;
}

/* ---------- Quiz ---------- */

function renderQuestion() {
  const q = QUESTIONS[state.step];
  const total = QUESTIONS.length;
  els.stepLabel.textContent = `${state.step + 1} / ${total}`;
  els.progressBar.style.width = `${((state.step + 1) / total) * 100}%`;
  els.questionText.textContent = t(q.textKey);
  state.selectedOption = state.answers[q.id] || null;
  els.btnNext.disabled = !state.selectedOption;
  els.btnNext.textContent = state.step === total - 1 ? t("btnRecommend") : t("btnNext");
  els.btnBack.style.visibility = state.step === 0 ? "hidden" : "visible";

  els.options.replaceChildren();
  q.options.forEach((opt) => {
    const btn = document.createElement("button");
    btn.type = "button";
    btn.className = "option" + (state.selectedOption === opt.id ? " selected" : "");
    btn.textContent = t(opt.labelKey);
    btn.addEventListener("click", () => {
      state.selectedOption = opt.id;
      state.answers[q.id] = opt.id;
      [...els.options.children].forEach((c) => c.classList.remove("selected"));
      btn.classList.add("selected");
      els.btnNext.disabled = false;
    });
    els.options.appendChild(btn);
  });
}

/* ---------- Cards / lists ---------- */

function serverCard(server, { recommended = false, rank = null } = {}) {
  const card = document.createElement("article");
  card.className = "card";
  const top = document.createElement("div");
  top.className = "card-top";
  const left = document.createElement("div");
  const title = document.createElement("h3");
  title.textContent = rank ? `${rank}. ${server.name}` : server.name;
  const ip = document.createElement("code");
  ip.textContent = server.ipv4;
  left.append(title, ip);
  top.appendChild(left);

  if (recommended) {
    const badge = document.createElement("span");
    badge.className = "pill on";
    badge.textContent = t("pillMatch");
    top.appendChild(badge);
  }

  const tags = document.createElement("div");
  tags.className = "tags";
  server.features.forEach((f) => {
    const tag = document.createElement("span");
    tag.className = "tag";
    tag.textContent = featureLabel(f);
    tags.appendChild(tag);
  });

  const actions = document.createElement("div");
  actions.className = "row gap";
  const pick = document.createElement("button");
  pick.type = "button";
  pick.className = "primary sm";
  pick.textContent = t("btnUse");
  pick.addEventListener("click", () => openSetup(server));
  actions.appendChild(pick);

  card.append(top, tags, actions);
  return card;
}

function renderRecommendations(servers = null) {
  state.recommended = servers || recommendServers(state.answers);
  els.recommendList.replaceChildren();
  state.recommended.forEach((server, i) => {
    els.recommendList.appendChild(serverCard(server, { recommended: true, rank: i + 1 }));
  });
}

function applyUseCase(useCase) {
  state.answers = { ...useCase.answers };
  state.selectedOption = null;
  state.step = QUESTIONS.length - 1;
  showView("recommend");
  renderRecommendations(recommendForUseCase(useCase));
}

function renderUseCases() {
  els.useCaseList.replaceChildren();
  USE_CASES.forEach((uc) => {
    const btn = document.createElement("button");
    btn.type = "button";
    btn.className = "use-case";
    const names = (uc.preferIds || [])
      .map((id) => getServerById(id)?.name)
      .filter(Boolean)
      .slice(0, 2)
      .join(" · ");
    const strong = document.createElement("strong");
    strong.textContent = t(uc.titleKey);
    const span = document.createElement("span");
    span.textContent = t(uc.exampleKey);
    const em = document.createElement("em");
    em.textContent = names;
    btn.append(strong, span, em);
    btn.addEventListener("click", () => applyUseCase(uc));
    els.useCaseList.appendChild(btn);
  });
}

function renderCatalog(filter = "") {
  const q = filter.trim().toLowerCase();
  els.catalogList.replaceChildren();
  DNS_SERVERS.filter((s) => {
    if (!q) return true;
    const hay = `${s.name} ${s.ipv4} ${s.features.join(" ")} ${s.features
      .map(featureLabel)
      .join(" ")}`.toLowerCase();
    return hay.includes(q);
  }).forEach((server) => {
    els.catalogList.appendChild(serverCard(server));
  });
}

/* ---------- Setup ---------- */

function openSetup(server) {
  state.setupServer = server;
  els.setupName.textContent = server.name;
  els.setupIp.textContent = server.ipv4;
  els.setupFeatures.textContent = server.features.map(featureLabel).join(" · ");
  els.copyIpv4.textContent = server.ipv4;
  els.copyIpv42.textContent = server.ipv4Secondary || "—";
  els.copyDoh.textContent = server.chromeDohTemplate || server.doh || t("noDohListed");
  els.setupStatus.hidden = true;
  els.setupStatus.classList.remove("error");
  els.verifyResult.hidden = true;
  els.btnEasySetup.classList.remove("busy");

  const canSecure = Boolean(server.chromeDohTemplate || server.doh);
  const canMask = Boolean(server.doh && server.filtering !== false);
  els.btnEasySetup.textContent = canSecure ? t("btnSetSecureDns") : t("btnOsDnsSetup");
  els.btnEasySetup.disabled = false;
  els.btnVerify.hidden = !canSecure;
  els.btnVerify.disabled = false;
  els.btnVerify.textContent = t("btnVerifyProtection");
  els.btnMask.hidden = !canMask;
  els.btnMask.disabled = !canMask;
  els.btnMask.textContent = t("btnMaskOn");
  els.btnCopyDoh.disabled = !canSecure;
  els.setupHint.textContent = canMask
    ? t("maskHint")
    : canSecure
      ? t("maskUnavailableUnfiltered")
      : t("noDohHint");
  showView("setup");
}

function clipboardBundle(server) {
  const lines = [`${t("labelIpv4")}: ${server.ipv4}`];
  if (server.ipv4Secondary) lines.push(`${t("labelIpv4Secondary")}: ${server.ipv4Secondary}`);
  if (server.chromeDohTemplate || server.doh) {
    lines.push(`DoH: ${server.chromeDohTemplate || server.doh}`);
  }
  return lines.join("\n");
}

async function copyText(text) {
  if (!text || text === "—") return false;
  try {
    await navigator.clipboard.writeText(text);
    return true;
  } catch {
    const ta = document.createElement("textarea");
    ta.value = text;
    document.body.appendChild(ta);
    ta.select();
    document.execCommand("copy");
    ta.remove();
    return true;
  }
}

function startQuiz() {
  state.step = 0;
  state.answers = {};
  state.selectedOption = null;
  showView("quiz");
  renderQuestion();
}

function setStatus(text, isError = false) {
  els.setupStatus.hidden = false;
  els.setupStatus.classList.toggle("error", isError);
  els.setupStatus.textContent = text;
}

function flash(btn) {
  const prev = btn.textContent;
  btn.textContent = t("copied");
  setTimeout(() => {
    btn.textContent = prev;
  }, 900);
}

async function runSecureDnsSetup() {
  const server = state.setupServer;
  if (!server) return;

  els.btnEasySetup.classList.add("busy");
  els.btnEasySetup.textContent = t("opening");

  await chrome.runtime.sendMessage({
    type: "ACTIVATE_DNS",
    serverId: server.id,
    answers: state.answers,
  });

  if (!server.doh && !server.chromeDohTemplate) {
    setStatus(t("statusNoDohOpeningOs"));
    await copyText(clipboardBundle(server));
    await chrome.runtime.sendMessage({ type: "OPEN_LOCAL_SETTINGS", serverId: server.id });
    els.btnEasySetup.textContent = t("done");
    els.btnEasySetup.classList.remove("busy");
    await loadActive();
    return;
  }

  const template = server.chromeDohTemplate || server.doh;
  await copyText(template);
  await chrome.runtime.sendMessage({ type: "OPEN_CHROME_SECURITY" });
  setStatus(tBrowser("statusDohCopied", [server.name]));
  els.btnEasySetup.textContent = tBrowser("btnCopiedSetInChrome");
  els.btnEasySetup.classList.remove("busy");
  await loadActive();
}

/* ---------- Verify ---------- */

function renderVerify(container, result, server) {
  container.hidden = false;
  container.replaceChildren();
  const statusClass = {
    protected: "ok",
    "not-active": "bad",
    offline: "neutral",
    inconclusive: "neutral",
    "cannot-auto": "neutral",
  }[result.status] || "neutral";
  container.className = `verify-result ${statusClass}`;

  const title = document.createElement("strong");
  const body = document.createElement("p");
  const name = server?.name || "";

  if (!result.ok) {
    title.textContent = t("verifyErrorTitle");
    body.textContent = result.error || "";
  } else if (result.status === "protected") {
    title.textContent = t("verifyProtectedTitle");
    body.textContent = t("verifyProtectedBody", [name, result.canary]);
  } else if (result.status === "not-active") {
    title.textContent = t("verifyNotActiveTitle");
    body.textContent = t("verifyNotActiveBody", [name, result.canary]);
  } else if (result.status === "offline") {
    title.textContent = t("verifyOfflineTitle");
    body.textContent = t("verifyOfflineBody");
  } else if (result.status === "inconclusive") {
    title.textContent = t("verifyInconclusiveTitle");
    body.textContent = t("verifyInconclusiveHttp", [name]);
  } else {
    title.textContent = t("verifyCannotTitle");
    body.textContent =
      result.reason === "no-doh"
        ? t("verifyCannotNoDoh", [name])
        : result.reason === "unfiltered"
          ? t("verifyCannotUnfiltered", [name])
          : t("verifyCannotNoCanary", [name]);
  }
  container.append(title, body);

  if (result.officialTestUrl) {
    const a = document.createElement("a");
    a.href = result.officialTestUrl;
    a.target = "_blank";
    a.rel = "noopener";
    a.textContent = t("verifyOfficialTest", [name]);
    container.appendChild(a);
  }
}

async function runVerify(server, button, container) {
  if (!server) return;
  const prev = button.textContent;
  button.disabled = true;
  button.classList.add("busy");
  button.textContent = t("verifying");
  let result;
  try {
    result = await chrome.runtime.sendMessage({ type: "VERIFY_PROTECTION", serverId: server.id });
  } catch (err) {
    result = { ok: false, error: String(err?.message || err) };
  }
  renderVerify(container, result || { ok: false }, server);
  container.scrollIntoView({ block: "start" });
  button.disabled = false;
  button.classList.remove("busy");
  button.textContent = prev;
  await loadActive();
  if (result?.ok && result.status === "protected") {
    await maybeAskForRating();
  }
}

/* ---------- Rating prompt: once, only after a verified success ---------- */

async function maybeAskForRating() {
  const { ratePromptDone } = await chrome.storage.local.get("ratePromptDone");
  if (ratePromptDone) return;
  els.rateCard.hidden = false;
}

async function closeRating() {
  els.rateCard.hidden = true;
  await chrome.storage.local.set({ ratePromptDone: true });
}

/* ---------- Mask ---------- */

async function runMask() {
  const server = state.setupServer;
  if (!server) return;

  els.btnMask.classList.add("busy");
  els.btnMask.textContent = t("enabling");
  setStatus(t("statusMaskEnabling"));

  try {
    const ok = await chrome.permissions.request({
      permissions: ["tabs", "webNavigation"],
      origins: ["http://*/*", "https://*/*"],
    });
    if (!ok) {
      setStatus(t("statusMaskDenied"), true);
      els.btnMask.classList.remove("busy");
      els.btnMask.textContent = t("btnMaskOn");
      return;
    }
  } catch (err) {
    setStatus(String(err?.message || err), true);
    els.btnMask.classList.remove("busy");
    els.btnMask.textContent = t("btnMaskOn");
    return;
  }

  const activate = await chrome.runtime.sendMessage({
    type: "ENABLE_BROWSER_FILTER",
    serverId: server.id,
    answers: state.answers,
  });

  if (!activate?.ok) {
    setStatus(activate?.error || t("statusMaskFailed"), true);
    els.btnMask.classList.remove("busy");
    els.btnMask.textContent = t("btnMaskOn");
    return;
  }

  let probeLine = "";
  const probe = await chrome.runtime.sendMessage({ type: "PROBE_DOH", serverId: server.id });
  if (probe?.ok) probeLine = " " + t("statusDohLatency", [String(probe.latencyMs)]);

  setStatus(t("statusMaskOn", [server.name]) + probeLine);
  els.btnMask.textContent = t("pillMaskOn");
  els.btnMask.classList.remove("busy");
  await loadActive();
}

/* ---------- Events ---------- */

els.homeBtn.addEventListener("click", () => {
  showView("home");
  loadActive();
});

els.btnStart.addEventListener("click", startQuiz);
els.btnBrowse.addEventListener("click", () => {
  showView("catalog");
  renderCatalog();
});
els.btnSeeAll.addEventListener("click", () => {
  showView("catalog");
  renderCatalog();
});

els.btnBack.addEventListener("click", () => {
  if (state.step === 0) return;
  state.step -= 1;
  renderQuestion();
});

els.btnNext.addEventListener("click", () => {
  if (!state.selectedOption) return;
  const q = QUESTIONS[state.step];
  state.answers[q.id] = state.selectedOption;
  if (state.step < QUESTIONS.length - 1) {
    state.step += 1;
    renderQuestion();
    return;
  }
  showView("recommend");
  renderRecommendations();
});

els.catalogFilter.addEventListener("input", (e) => renderCatalog(e.target.value));

els.btnManage.addEventListener("click", () => {
  const server = getServerById(state.activeId);
  if (server) openSetup(server);
});

els.btnDeactivate.addEventListener("click", async () => {
  await chrome.runtime.sendMessage({ type: "DEACTIVATE_DNS" });
  els.homeVerifyResult.hidden = true;
  await loadActive();
});

els.btnHomeVerify.addEventListener("click", () => {
  runVerify(getServerById(state.activeId), els.btnHomeVerify, els.homeVerifyResult);
});

els.btnEasySetup.addEventListener("click", runSecureDnsSetup);
els.btnVerify.addEventListener("click", () => {
  runVerify(state.setupServer, els.btnVerify, els.verifyResult);
});
els.btnMask.addEventListener("click", runMask);

els.btnCopyIp.addEventListener("click", async () => {
  const server = state.setupServer;
  if (server && (await copyText(server.ipv4))) {
    setStatus(t("statusCopiedIp", [server.ipv4]));
    flash(els.btnCopyIp);
  }
});

els.btnCopyDoh.addEventListener("click", async () => {
  const server = state.setupServer;
  if (!server) return;
  const value = server.chromeDohTemplate || server.doh;
  if (!value) {
    setStatus(t("errNoDoh"), true);
    return;
  }
  if (await copyText(value)) {
    setStatus(t("statusCopiedDoh"));
    flash(els.btnCopyDoh);
  }
});

els.btnOpenLocal.addEventListener("click", async () => {
  await chrome.runtime.sendMessage({
    type: "OPEN_LOCAL_SETTINGS",
    serverId: state.setupServer?.id || "",
  });
  setStatus(t("statusOpeningLocal"));
});

els.btnOpenSecure.addEventListener("click", () => {
  chrome.runtime.sendMessage({ type: "OPEN_CHROME_SECURITY" });
});

els.btnRate.addEventListener("click", async () => {
  chrome.tabs.create({
    url: `https://chromewebstore.google.com/detail/${chrome.runtime.id}/reviews`,
  });
  await closeRating();
});
els.btnRateLater.addEventListener("click", closeRating);

els.linkWelcome.addEventListener("click", (e) => {
  e.preventDefault();
  chrome.tabs.create({ url: chrome.runtime.getURL("welcome/welcome.html") });
});

renderUseCases();
showView("home");
loadActive();
chrome.runtime.sendMessage({ type: "SILENT_REVERIFY" }).then(() => loadActive()).catch(() => {});
