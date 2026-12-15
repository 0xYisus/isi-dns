# Changelog

All notable changes to ISI DNS are listed here. Format based on [Keep a Changelog](https://keepachangelog.com/); versions follow [Semantic Versioning](https://semver.org/).

## [1.5.0] — 2026-12-15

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

## [1.4.2] — 2026-12-15

### Fixed
- Block page redirect: block-page files are now `web_accessible_resources`, so Mask rules show the ISI DNS page instead of a Chrome error.
- Mask rules no longer overwrite each other after the service worker restarts (IDs derived from the rules Chrome holds).
- DoH latency probe: replaced a dynamic `import()` that Chrome forbids in service workers.

### Changed
- "Preview filter" renamed **Mask**.
- Unused `alarms` permission removed; unused interstitial page removed.

## [1.4.1] — 2026-12-15

### Changed
- Mask no longer uses an interstitial check page, so form submissions (POST) are never rewritten. Unknown hosts are checked after load and blocked with `declarativeNetRequest`.
- Allow/block cache moved to `chrome.storage.session`.

### Fixed
- Removed `146.112.59.12` from the sinkhole list: it is the real address of the OpenDNS test site, not a block page.

### Privacy
- Privacy policy discloses NXDOMAIN confirmation queries to Cloudflare DoH.

## [1.4.0] — 2026-12-15

### Changed
- NXDOMAIN is confirmed against an unfiltered resolver, so typos are not shown as "blocked".
- Filtering endpoints for DNS4EU (Protective) and CIRA (Protected).
- Chrome Secure DNS became the recommended setup; the in-browser filter became optional.
