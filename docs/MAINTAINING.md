# Maintaining ISI DNS

## Release checklist

1. Update `version` in `manifest.json` and `package.json`.
2. Add a dated section to `CHANGELOG.md` (what changed, in plain words).
3. `node scripts/check.mjs` must pass (CI also runs it).
4. `bash scripts/build.sh` → upload `dist/ISI-DNS-<version>-webstore.zip` in the Developer Dashboard.
5. If permissions, contacted hosts or data handling changed: update `store/privacy.html` (and the live copy at isidns.p3n4.com/privacy/), the dashboard Privacy tab, and `store/LISTING.md`.
6. After approval: tag the release on GitHub (`v<version>`) and paste the changelog section into the release notes.

## Reviews: answer every one

Answer within a few days, in the reviewer's language, and never argue. When a review reports a bug, reply with the version that fixes it once it ships.

### Templates

**Bug report (EN)**
> Thanks for reporting this. I reproduced it and the fix is in version X.Y.Z (rolling out now). If anything still looks off, email jesus@p3n4.com and I'll look at it personally.

**Bug report (ES)**
> Gracias por avisar. Lo he reproducido y está corregido en la versión X.Y.Z, que ya se está publicando. Si algo sigue sin ir bien, escríbeme a jesus@p3n4.com y lo miro personalmente.

**Bug report (FR)**
> Merci pour le signalement. Je l'ai reproduit et la correction est dans la version X.Y.Z, en cours de déploiement. Si quelque chose ne va toujours pas, écrivez-moi à jesus@p3n4.com et je regarde personnellement.

**"It doesn't block X" (EN)**
> ISI DNS uses the blocklist of the DNS provider you chose, so what gets blocked is their decision. Click "Verify protection" to check that Chrome is really using that DNS. If it is and X still loads, the provider doesn't list it yet; most providers accept reports on their website.

**"No bloquea X" (ES)**
> ISI DNS usa la lista de bloqueo del proveedor DNS que elegiste, así que lo que se bloquea lo decide él. Pulsa «Verificar protección» para comprobar que Chrome usa de verdad ese DNS. Si es así y X sigue cargando, el proveedor aún no lo tiene en su lista; la mayoría acepta avisos desde su web.

**« Ne bloque pas X » (FR)**
> ISI DNS utilise la liste de blocage du fournisseur DNS choisi : c'est lui qui décide. Cliquez sur « Vérifier la protection » pour vérifier que Chrome utilise vraiment ce DNS. Si c'est le cas et que X s'affiche encore, le fournisseur ne le liste pas encore ; la plupart acceptent des signalements sur leur site.

**Privacy concern (EN)**
> Fair question. ISI DNS has no account, no analytics and sells nothing. Your settings stay in Chrome. Site names are sent only to the DNS provider you picked (plus Cloudflare to confirm typos) and only while Mask or Verify is used. The full code is public: https://github.com/0xYisus/isi-dns

**Positive review (any language)**
> Thank you, that means a lot! / ¡Gracias, de verdad! / Merci beaucoup !

## Promises that must never be broken

- No analytics, telemetry, ads, affiliate links or remote code. Ever.
- No new contacted host without updating the privacy policy and the no-telemetry check first.
- The rating prompt appears once, only after a successful verification.
