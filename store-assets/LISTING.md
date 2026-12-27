# Chrome Web Store listing: ISI DNS 1.6.2

Paste-ready names, short descriptions, and long descriptions for English, Spanish, and French are in [`store/listing-copy.md`](../store/listing-copy.md). The extension name and short description also live in `_locales/*/messages.json` (`extName`, `extDescription`), so the installed extension matches the listing.

Assets in this folder were captured from the 1.6.1 build loaded in Chrome for Testing. Recapture after a UI change if the screenshots no longer match.

## Names and short descriptions (from the package)

**English name (52/75):** ISI DNS: DNS Changer, Private DNS & Phishing Blocker

**English summary (132/132):** DNS changer: private DNS over HTTPS (DoH). Phishing blocker. Block malicious sites. Family safe DNS. OpenDNS or 1.1.1.1 alternative.

**Nombre (58/75):** ISI DNS: Cambiar DNS, DNS privado y bloqueador de phishing

**Resumen (132/132):** Cambiar DNS a DNS privado con DoH. Bloqueador de phishing: bloquea sitios maliciosos. DNS familiar. Alternativa a OpenDNS o 1.1.1.1.

**Nom (52/75) :** ISI DNS : changer de DNS, DNS privé et anti-phishing

**Résumé (125/132) :** Changer de DNS vers un DNS privé (DoH). Anti-phishing des sites malveillants. DNS familial. Alternative à OpenDNS ou 1.1.1.1.

Long descriptions: see `store/listing-copy.md`.

## Dashboard fields

- **Category:** Privacy & Security (if not offered: Tools)
- **Homepage URL:** https://isidns.p3n4.com/
- **Support URL:** https://github.com/0xYisus/isi-dns/issues
- **Privacy policy URL:** https://isidns.p3n4.com/privacy/
- **Support email:** jesus@p3n4.com
- **Visibility:** Public

## Single purpose

Help users select a public DNS provider, configure Chrome Secure DNS for it and verify it is active, with an optional DNS-based layer (Mask) that uses the same provider.

## Permissions justification

- **storage**: saves the selected DNS provider, Mask on/off, which provider was last verified, and a short-lived per-session allow/block cache.
- **declarativeNetRequest**: required, because Chrome does not allow this permission to be optional. It adds no rules until Mask is on, and removes them when Mask is turned off. Chrome may show "Block content on any page" at install for this reason.
- **tabs** and **webNavigation** (optional): requested only when the user turns Mask on, so install does not warn "Read your browsing history". Used to see the hostname of a top-level navigation and to redirect that tab to the block page.
- **Host permissions (listed DoH endpoints)**: DNS-over-HTTPS queries to the resolvers in the catalog, plus Cloudflare DoH to confirm non-existent domains. Used by Mask and Verify.
- **Optional host permissions (http/https)**: requested together with tabs and webNavigation when the user turns Mask on, so block rules can apply.
- **Remote code:** none.

## Assets

| File | Size | Use |
|---|---|---|
| `screenshot-1-{en,es,fr}.png` | 1280×800 | Block malware in 30 seconds, no VPN |
| `screenshot-2-{en,es,fr}.png` | 1280×800 | Configure Chrome Secure DNS |
| `screenshot-3-{en,es,fr}.png` | 1280×800 | One-click Verify |
| `screenshot-4-{en,es,fr}.png` | 1280×800 | Privacy: no account, no analytics, open source |
| `screenshot-5-{en,es,fr}.png` | 1280×800 | Catalog |
| `promo-small-440x280.png` | 440×280 | Small promo tile |
| `marquee-1400x560.png` | 1400×560 | Marquee |
| `configure-verify.mp4` | ~12 s | Configure, then Verify (LinkedIn) |
| `configure-verify.gif` | ~12 s | Same flow, GIF |

Screenshots show the real popup from the 1.6.1 build. The Verify frame is a successful check with Chrome Secure DNS set to Quad9: Chrome cannot reach `https://malware.wicar.org/`, the harmless malware-test name Quad9 blocks, while a normal site still loads.
