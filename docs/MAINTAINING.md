# Maintaining ISI DNS

## Release

1. Bump `version` in `manifest.json` and `package.json`.
2. Add a section to `CHANGELOG.md`.
3. Run `npm run check` and `npm run build`.
4. Upload `dist/ISI-DNS-<version>-webstore.zip` to the Chrome Web Store and Edge Add-ons.
5. If permissions or contacted hosts changed, update `site/privacy/index.html` and `store-assets/LISTING.md`. If the store name, summary, or long description changed, update `_locales/*/messages.json` and `store/listing-copy.md`.
6. Tag `v<version>` on GitHub.

Live resolver probes are optional: `LIVE_CANARIES=1 node scripts/check-canaries.mjs`.

## Promises

- No analytics, telemetry, ads, affiliate links, or remote code.
- No new contacted host without updating the privacy policy and `scripts/check-no-telemetry.mjs`.
