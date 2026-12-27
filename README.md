# ISI DNS

**Secure DNS setup assistant for Chrome and Edge.** Pick a trusted public DNS for your goal, set up Secure DNS, and **verify that it really works**. Available in English, Spanish and French.

[![CI](https://github.com/0xYisus/isi-dns/actions/workflows/ci.yml/badge.svg)](https://github.com/0xYisus/isi-dns/actions/workflows/ci.yml)
License: MIT · No analytics · No account

## How it works

1. **Pick a goal**: avoid malware or phishing, block ad domains, privacy, speed, or block adult sites. Use a preset or answer 3 questions. The catalog has 23 public resolvers.
2. **Set Secure DNS**: ISI DNS copies the provider's DoH address and opens `chrome://settings/security` (on Microsoft Edge it opens `edge://settings/privacy/security`). Choose a custom provider and paste. Every request the browser makes then goes through that DNS. This is the real protection.
3. **Verify**: ISI DNS asks your provider which of its harmless test domains it blocks (Quad9's `isitblocked.org`, OpenDNS's `internetbadguys.com`, a malware-test host, and others), checks that the browser is online, then checks that the browser itself can't reach that test domain. You get a clear yes or no. The toolbar badge says OK when that check succeeds.

### Mask (optional)

A light extra layer for the sites you open. Mask asks your chosen DNS about each site; if the DNS flags it, Mask shows a block page and blocks that site's scripts, frames and images from then on (`declarativeNetRequest`).

- Mask is off until you turn it on. The browser then asks for permission to see site addresses and block flagged ones. Those permissions are not requested at install.
- A brand-new site can load once before Mask covers it, so Secure DNS stays the real protection.
- No intermediate page: forms and logins work normally.
- Typos aren't shown as "blocked": a missing name is double-checked with Cloudflare DoH.
- Not a parental lock. For kids, set the DNS on your router.

## Privacy

- No account, no analytics, no telemetry, nothing sold. [`scripts/check-no-telemetry.mjs`](scripts/check-no-telemetry.mjs) fails the build if any undocumented host or tracking SDK appears.
- Settings stay in browser storage on your device.
- **Mask** sends the names of sites you open to the DNS provider you chose, plus Cloudflare DoH to confirm typos.
- **Verify** sends only fixed test hostnames, never anything about you.
- Full policy: https://isidns.p3n4.com/privacy/

## Develop

```bash
git clone https://github.com/0xYisus/isi-dns.git
cd isi-dns
npm run check    # manifest, syntax, translations, no-telemetry
npm run build    # dist/ISI-DNS-<version>-webstore.zip
```

Load unpacked: `chrome://extensions` (or `edge://extensions`) → Developer mode → Load unpacked → this folder.

Translations live in `_locales/{en,es,fr}/messages.json`. `npm run check` fails if a key is missing in any locale.

Store listing copy and graphics are in [`store-assets/`](store-assets/). Paste-ready long descriptions for each language are in [`store/listing-copy.md`](store/listing-copy.md). The public site is in [`site/`](site/).

## Project

- [CHANGELOG.md](CHANGELOG.md): what changed in each version
- [SECURITY.md](SECURITY.md): how to report a vulnerability
- [docs/MAINTAINING.md](docs/MAINTAINING.md): release checklist
- License: [MIT](LICENSE)

Made by Jesús Peña García · https://isidns.p3n4.com/
