# ISI DNS

**Secure DNS setup assistant for Chrome.** Pick a trusted public DNS for your goal, set up Chrome Secure DNS, and **verify that it really works**. Available in English, Spanish and French.

[![CI](https://github.com/0xYisus/isi-dns/actions/workflows/ci.yml/badge.svg)](https://github.com/0xYisus/isi-dns/actions/workflows/ci.yml)
License: MIT · No analytics · No account

## How it works

1. **Pick a goal**: block adult sites, avoid malware or phishing, block ad domains, privacy or speed. Use a preset or answer 3 questions. The catalog has 23 public resolvers.
2. **Set Chrome Secure DNS**: ISI DNS copies the provider's DoH address and opens `chrome://settings/security`. Choose a custom provider and paste. Every request Chrome makes then goes through that DNS. This is the real protection.
3. **Verify**: ISI DNS asks your provider which harmless test domain it blocks (for example OpenDNS's demo site `internetbadguys.com`), checks that Chrome is online, then checks that Chrome itself can't reach that test domain. You get a clear ✅ / ❌.

### Mask (optional)

A light extra layer for the sites you open. Mask asks your chosen DNS about each site; if the DNS flags it, Mask shows a block page and blocks that site's scripts, frames and images from then on (`declarativeNetRequest`).

- A brand-new site can load once before Mask covers it, so Secure DNS stays the real protection.
- No intermediate page: forms and logins work normally.
- Typos aren't shown as "blocked": a missing name is double-checked with Cloudflare DoH.
- Not a parental lock. For kids, set the DNS on your router.

## Privacy

- No account, no analytics, no telemetry, nothing sold. [`scripts/check-no-telemetry.mjs`](scripts/check-no-telemetry.mjs) fails the build if any undocumented host or tracking SDK appears.
- Settings stay in Chrome storage on your device.
- **Mask** sends the names of sites you open to the DNS provider you chose, plus Cloudflare DoH to confirm typos.
- **Verify** sends only fixed test hostnames, never anything about you.
- Full policy: https://isidns.p3n4.com/privacy/

## Develop

```bash
git clone https://github.com/0xYisus/isi-dns.git
cd isi-dns
node scripts/check.mjs      # manifest, syntax, translations, no-telemetry
bash scripts/build.sh       # → dist/ISI-DNS-<version>-webstore.zip
```

Load unpacked: `chrome://extensions` → Developer mode → Load unpacked → this folder.

Translations live in `_locales/{en,es,fr}/messages.json`. `node scripts/i18n-keys.mjs --check` lists any missing key.

## Project

- [CHANGELOG.md](CHANGELOG.md): what changed in each version
- [SECURITY.md](SECURITY.md): how to report a vulnerability
- [docs/MAINTAINING.md](docs/MAINTAINING.md): release checklist and review replies
- License: [MIT](LICENSE)

Made by Jesús Peña García · https://isidns.p3n4.com/
