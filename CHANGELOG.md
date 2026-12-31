# Changelog

All notable changes to ISI DNS are listed here. Format based on [Keep a Changelog](https://keepachangelog.com/); versions follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Changed
- CI and `npm run check` stay offline. Live resolver probes run only when `LIVE_CANARIES=1`.
- Public site: Instagram videos link, and a localized App Store coming soon banner.

## [1.6.2] 2026-12-27

### Changed
- Store and manifest names now target DNS changer, private DNS, and phishing blocker searches in English, Spanish, and French.
- Short descriptions rewritten per locale with those keywords, still within Chrome's 132 character limit.
- User-facing titles and UI strings no longer use em dashes.
- Paste-ready long descriptions for the Chrome Web Store listing live in `store/listing-copy.md`.

### Removed
- Leftover `store/` copies of older screenshots and a stale privacy page.
- Unused store-capture scripts and `VERSION.txt`.

### Added
- Horizontal 16:9 English explainer on the public site landing page. English playback uses the widescreen cut; Spanish keeps the vertical video.
- English and Spanish 9:16 explainer videos on the public site and the protect page.
- **Microsoft Edge Secure DNS.** On Edge, ISI DNS opens `edge://settings/privacy/security` and uses Edge wording in the setup, welcome, and helper screens. Chrome and other Chromium browsers still open `chrome://settings/security`.
- Shareable protect page at https://isidns.p3n4.com/protect/ for helping someone set up protective DNS in about a minute.
- The public site names Google Chrome and Microsoft Edge as supported browsers, with inline icons, and links each install button to the Chrome Web Store or Microsoft Edge Add-ons.

### Fixed
- Verify recognizes CIRA Canadian Shield blocks again. CIRA Protected now answers blocked names with its block-page addresses instead of NXDOMAIN.

## [1.6.1] 2026-12-16

### Fixed
- **Verify no longer treats a blocked plain-HTTP port as protection.** Quad9 is checked with the HTTPS name `malware.wicar.org`. `isitblocked.org` remains a plain-HTTP fallback; if plain HTTP itself fails (a neutral request to `example.com`), the result is "Can't check on this network" instead of "Protection is working".
- **Mask listeners** are registered on the service worker's first turn when the optional permission is already granted, and again from `permissions.onAdded` and `runtime.onStartup`.
- The home list scrolls above the footer, so the footer no longer covers "Max speed".
- The rating card sits under the full Verify explanation.
- The toolbar badge says OK after any successful Verify, not only after "Set Chrome Secure DNS". Opening the popup, and starting the browser, re-runs that check and clears the badge when protection is no longer active.
- Toolbar and popup titles use the current extension name.

## [1.6.0] 2026-12-16

### Fixed
- **Verify works for every filtering provider** (11): Quad9, DNS4EU Protective and CIRA Canadian Shield included. Each resolver is tested with a canary it actually blocks (Quad9's `isitblocked.org`, the WICAR malware-test host, OpenDNS's demo site, ad-network hosts, the EICAR test site). Providers with no DoH address, and unfiltered resolvers, still say so instead of pretending to check.
- **Install no longer asks to read browsing history.** `tabs` and `webNavigation` are optional and requested only when Mask is turned on, together with site access. Mask keeps working after that grant. `declarativeNetRequest` stays in the manifest because Chrome does not allow it as an optional permission; it adds no rules until Mask is on.
- **System DNS opens one tab** (the instructions page), not an extra Chrome security-settings tab.
- Setup screen leads with Configure → Verify. Addresses, copy buttons and Mask sit under Advanced options. Malware and phishing come before the adult-content goal. The catalog footer no longer covers the cards.
- Privacy goal recommends EU resolvers (Freifunk München, CZ.NIC), matching the "EU first" line.

### Added
- Toolbar icon turns green and the badge says **OK** after a successful Verify of the selected provider. It clears when you switch provider, turn the selection off, or a later check says protection is not active.
- Store listing copy and assets for 1.6.0 under `store-assets/`.

## [1.5.0] 2026-12-15

### Added
- **Verify protection.** One click checks that Chrome really resolves through a filtering DNS: ISI DNS asks your provider which harmless test domain it blocks, makes sure Chrome is online, then checks that Chrome can't reach that test domain. Links to the provider's own test page where one exists (Quad9, OpenDNS, AdGuard, Cloudflare).
- **Welcome page** on install with the three steps: pick a goal, set Chrome Secure DNS, verify.
- **English, Spanish and French.** The whole interface, the block page and the store texts follow Chrome's language.
- One-time, dismissible rating prompt, shown only after a successful verification.
- Footer links to the privacy policy and the source code.
- `scripts/check.mjs` (manifest, syntax, translations, no-telemetry) and CI on every push.

### Changed
- Catalog cleaned: AliDNS, DNSPod, Yandex, 360 Secure DNS and 114DNS removed (23 providers remain).
- Removed host permissions for three DoH endpoints that were no longer used.
- Setup screen shows the three steps inline; Mask moved to its own clearly optional section.

### Removed
- Unused legacy "Easy setup" guide page.

## [1.4.2] 2026-12-15

### Fixed
- Block page redirect: block-page files are now `web_accessible_resources`, so Mask rules show the ISI DNS page instead of a Chrome error.
- Mask rules no longer overwrite each other after the service worker restarts (IDs derived from the rules Chrome holds).
- DoH latency probe: replaced a dynamic `import()` that Chrome forbids in service workers.

### Changed
- "Preview filter" renamed **Mask**.
- Unused `alarms` permission removed; unused interstitial page removed.

## [1.4.1] 2026-12-15

### Changed
- Mask no longer uses an interstitial check page, so form submissions (POST) are never rewritten. Unknown hosts are checked after load and blocked with `declarativeNetRequest`.
- Allow/block cache moved to `chrome.storage.session`.

### Fixed
- Removed `146.112.59.12` from the sinkhole list: it is the real address of the OpenDNS test site, not a block page.

### Privacy
- Privacy policy discloses NXDOMAIN confirmation queries to Cloudflare DoH.

## [1.4.0] 2026-12-15

### Changed
- NXDOMAIN is confirmed against an unfiltered resolver, so typos are not shown as "blocked".
- Filtering endpoints for DNS4EU (Protective) and CIRA (Protected).
- Chrome Secure DNS became the recommended setup; the in-browser filter became optional.
