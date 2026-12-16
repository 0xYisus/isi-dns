// Regenerates store-assets/ from the extension loaded in Chrome for Testing.
// Not part of CI. Needs playwright-core, Pillow, ffmpeg and Chrome for Testing.
//   CHROME=/tmp/chrome-linux64/chrome node scripts/capture-store.mjs
import { createRequire } from "node:module";
import { mkdirSync, rmSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";

const { chromium } = createRequire("/tmp/package.json")("playwright-core");
const CHROME = process.env.CHROME || "/tmp/chrome-linux64/chrome";
const EXT = "/workspace";
const OUT = "/workspace/store-assets";

const COPY = {
  en: {
    lang: "en",
    malware: "Avoid malware",
    privacy: "Privacy",
    use: "Use",
    shots: [
      ["Block malware in 30 seconds — no VPN", "Pick Quad9, set Chrome Secure DNS, and verify it with one click."],
      ["Set up Chrome Secure DNS", "One click copies the DoH address and opens Chrome's settings."],
      ["Verify protection in one click", "ISI DNS checks that Chrome is really using your filtering DNS."],
      ["No account. No analytics. Open source.", "Nothing is sold. Settings stay on your device. The code is MIT licensed."],
      ["A curated catalog of public DNS", "23 resolvers chosen for security, privacy and where they operate."],
    ],
  },
  es: {
    lang: "es",
    malware: "Evitar malware",
    privacy: "Privacidad",
    use: "Usar",
    shots: [
      ["Bloquea el malware en 30 segundos — sin VPN", "Elige Quad9, configura el DNS seguro de Chrome y compruébalo en un clic."],
      ["Configura el DNS seguro de Chrome", "Un clic copia la dirección DoH y abre los ajustes de Chrome."],
      ["Comprueba la protección en un clic", "ISI DNS mira si Chrome usa de verdad tu DNS con filtro."],
      ["Sin cuenta. Sin analítica. Código abierto.", "Nada se vende. Los ajustes se quedan en tu dispositivo. Licencia MIT."],
      ["Un catálogo de DNS públicos", "23 resolvers elegidos por seguridad, privacidad y jurisdicción."],
    ],
  },
  fr: {
    lang: "fr",
    malware: "Éviter les malwares",
    privacy: "Confidentialité",
    use: "Utiliser",
    shots: [
      ["Bloquez les malwares en 30 secondes — sans VPN", "Choisissez Quad9, configurez le DNS sécurisé de Chrome et vérifiez en un clic."],
      ["Configurez le DNS sécurisé de Chrome", "Un clic copie l'adresse DoH et ouvre les paramètres de Chrome."],
      ["Vérifiez la protection en un clic", "ISI DNS contrôle que Chrome utilise vraiment votre DNS filtrant."],
      ["Pas de compte. Pas d'analytique. Code ouvert.", "Rien n'est vendu. Les réglages restent sur l'appareil. Licence MIT."],
      ["Un catalogue de DNS publics", "23 résolveurs choisis pour la sécurité, la vie privée et le pays."],
    ],
  },
};

function chromeArgs(lang, useDoh) {
  const args = [
    "--no-sandbox",
    "--disable-dev-shm-usage",
    "--disable-gpu",
    "--disable-features=DisableLoadExtensionCommandLineSwitch",
    `--disable-extensions-except=${EXT}`,
    `--load-extension=${EXT}`,
    `--lang=${lang}`,
    "--window-size=900,900",
    "--window-position=0,0",
  ];
  if (useDoh) {
    args.push("--dns-over-https-mode=secure");
    args.push("--dns-over-https-templates=https://dns.quad9.net/dns-query{?dns}");
  }
  return args;
}

async function boot(lang, { useDoh = false, videoDir = null, viewport = null } = {}) {
  const userData = `/tmp/isi-cap-${lang}-${useDoh ? "doh" : "plain"}-${Date.now()}`;
  rmSync(userData, { recursive: true, force: true });
  const opts = {
    executablePath: CHROME,
    headless: false,
    ignoreDefaultArgs: ["--disable-extensions"],
    locale: lang,
    args: chromeArgs(lang, useDoh),
    viewport: viewport || { width: 360, height: 600 },
    deviceScaleFactor: videoDir ? 1 : 2,
  };
  if (videoDir) opts.recordVideo = { dir: videoDir, size: { width: 1280, height: 800 } };
  const context = await chromium.launchPersistentContext(userData, opts);
  const sw = context.serviceWorkers()[0] || (await context.waitForEvent("serviceworker"));
  const extId = new URL(sw.url()).host;
  context.setDefaultTimeout(12000);
  const page = await context.newPage();
  await page.goto(`chrome-extension://${extId}/popup/popup.html`);
  await page.waitForSelector(".use-case");
  for (const other of context.pages()) {
    if (other !== page && other.url().includes("welcome")) await other.close().catch(() => {});
  }
  await page.bringToFront();
  return { context, page, extId };
}

async function shot(page, file) {
  const later = page.locator("#btn-rate-later");
  if (await later.isVisible().catch(() => false)) {
    await later.click();
    await page.waitForTimeout(200);
  }
  await page.bringToFront();
  await page.waitForTimeout(150);
  const client = await page.context().newCDPSession(page);
  const { data } = await client.send("Page.captureScreenshot", {
    format: "png",
    captureBeyondViewport: true,
    clip: { x: 0, y: 0, width: 360, height: 600, scale: 2 },
  });
  await client.detach();
  writeFileSync(file, Buffer.from(data, "base64"));
}

async function openMalware(page, copy) {
  await page.locator("#btn-home").click().catch(() => {});
  await page.waitForSelector(".use-case");
  await page.locator(".use-case", { hasText: copy.malware }).click();
  await page.locator("#recommend-list button", { hasText: copy.use }).first().click();
  await page.waitForSelector("#btn-verify");
}

async function runVerify(page) {
  await page.click("#btn-verify");
  await page.locator("#verify-result strong").waitFor({ state: "visible", timeout: 25000 });
  const title = await page.locator("#verify-result strong").innerText();
  const body = await page.locator("#verify-result p").innerText();
  return { title, body };
}

mkdirSync(OUT, { recursive: true });
mkdirSync("/tmp/isi-popup-shots", { recursive: true });

// 1. Unfiltered audit: DNS4EU and CIRA must find a canary (not "no automatic check").
{
  const { context, page } = await boot("en");
  for (const q of ["DNS4EU", "CIRA"]) {
    await page.click("#btn-home").catch(() => {});
    await page.waitForSelector("#btn-browse");
    await page.click("#btn-browse");
    await page.fill("#catalog-filter", q);
    await page.locator("#catalog-list button", { hasText: "Use" }).first().click();
    const name = await page.locator("#setup-name").innerText();
    const result = await runVerify(page);
    console.log(`AUDIT ${name}: ${result.title} | ${result.body}`);
    if (/no automatic check/i.test(result.title)) {
      throw new Error(`${name} still has no automatic check`);
    }
  }
  await context.close();
}

const raw = {};
for (const code of ["en", "es", "fr"]) {
  const copy = COPY[code];
  const { context, page } = await boot(code, { useDoh: true });
  const base = `/tmp/isi-popup-shots/${code}`;
  mkdirSync(base, { recursive: true });

  await shot(page, `${base}/1.png`);
  await page.locator(".use-case", { hasText: copy.privacy }).click();
  await page.waitForSelector("#recommend-list .card");
  await shot(page, `${base}/4.png`);

  await openMalware(page, copy);
  await shot(page, `${base}/2.png`);
  const result = await runVerify(page);
  console.log(`VERIFY ${code}: ${result.title} | ${result.body}`);
  if (!result.title.includes("✅")) {
    throw new Error(`${code} verify did not report protection active: ${result.title}`);
  }
  await shot(page, `${base}/3.png`);

  await page.click("#btn-home");
  await page.click("#btn-browse");
  await page.waitForSelector("#catalog-list .card");
  await shot(page, `${base}/5.png`);
  const text = await page.locator(".shell").innerText();
  if (/yandex|secure dns switcher|redtube|livejasmin/i.test(text)) {
    throw new Error(`${code} popup still shows banned store copy`);
  }
  await context.close();
  raw[code] = base;
}

const jobs = [];
for (const code of ["en", "es", "fr"]) {
  COPY[code].shots.forEach(([title, sub], i) => {
    const n = i + 1;
    jobs.push({
      kind: "shot",
      title,
      sub,
      popup: `${raw[code]}/${n}.png`,
      out: `${OUT}/screenshot-${n}-${code}.png`,
    });
  });
}
jobs.push({
  kind: "promo",
  popup: `${raw.en}/3.png`,
  out: `${OUT}/promo-small-440x280.png`,
  title: "Secure DNS.\nThen prove it.",
  kicker: "ISI DNS",
});
jobs.push({
  kind: "marquee",
  popup: `${raw.en}/3.png`,
  out: `${OUT}/marquee-1400x560.png`,
  kicker: "ISI DNS",
  title: "Verify secure DNS\nin one click",
  sub: "Quad9, DNS4EU and more. No account. No analytics. Open source.",
});
writeFileSync("/tmp/isi-compose-jobs.json", JSON.stringify(jobs));
const composed = spawnSync("python3", ["/workspace/scripts/compose-store.py", "/tmp/isi-compose-jobs.json"], {
  stdio: "inherit",
});
if (composed.status !== 0) throw new Error("compose failed");

console.log("assets written to", OUT);
