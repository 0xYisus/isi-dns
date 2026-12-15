# Chrome Web Store listing — ISI DNS 1.5.0

Name and short description come from `_locales/*/messages.json` (`extName`, `extDescription`), so the store shows them in the user's language automatically. Paste the long descriptions below into the dashboard for each language (Store listing → Add language).

---

## English (default)

**Name:** ISI DNS — Secure DNS setup
**Summary:** Pick a safe public DNS for your goal, set up Chrome Secure DNS and verify it works. Optional Mask adds a light layer.

**Description**

ISI DNS helps you choose a trusted public DNS (Quad9, CleanBrowsing, AdGuard, OpenDNS FamilyShield, Control D, DNS4EU and more) and set it up in Chrome, then proves that it works.

HOW IT WORKS
1. Pick a goal: block adult sites, avoid malware, avoid phishing, block ad domains, privacy or speed. Or answer 3 quick questions.
2. Click "Set Chrome Secure DNS". ISI DNS copies the right address and opens Chrome's settings. Choose a custom provider and paste. Every request Chrome makes now goes through that DNS.
3. Click "Verify protection". ISI DNS checks that Chrome really can't reach a harmless test domain your DNS blocks. ✅ or ❌, no guessing.

OPTIONAL: MASK
A light extra layer that checks the sites you open against your DNS and covers the ones it flags, blocking their scripts and frames from then on. A brand-new site can load once before Mask covers it, so Secure DNS remains the real protection.

HONEST LIMITS
• Not a parental lock and not an ad blocker like uBlock.
• Chrome extensions can't change your operating system's DNS; ISI DNS copies the addresses and opens your network settings if you want that too.

PRIVACY
No account, no analytics, nothing sold. Settings stay on your device. Mask sends the names of sites you open to the DNS you chose (and Cloudflare, to confirm typos). Verify sends only fixed test domains. Open source (MIT): https://github.com/0xYisus/isi-dns

Available in English, Español and Français.

---

## Español

**Nombre:** ISI DNS — Configura el DNS seguro
**Resumen:** Elige un DNS público seguro, configura el DNS seguro de Chrome y comprueba que funciona. Mask añade una capa extra ligera.

**Descripción**

ISI DNS te ayuda a elegir un DNS público de confianza (Quad9, CleanBrowsing, AdGuard, OpenDNS FamilyShield, Control D, DNS4EU y más), a configurarlo en Chrome y a comprobar que funciona.

CÓMO FUNCIONA
1. Elige un objetivo: bloquear webs para adultos, evitar malware, evitar phishing, bloquear dominios de anuncios, privacidad o velocidad. O responde 3 preguntas rápidas.
2. Pulsa «Configurar DNS seguro de Chrome». ISI DNS copia la dirección correcta y abre los ajustes de Chrome. Elige un proveedor personalizado y pega. A partir de ahí, todo lo que Chrome pide pasa por ese DNS.
3. Pulsa «Verificar protección». ISI DNS comprueba que Chrome de verdad no llega a un dominio de prueba inofensivo que tu DNS bloquea. ✅ o ❌, sin adivinar.

OPCIONAL: MASK
Una capa extra ligera que consulta a tu DNS los sitios que abres y tapa los que marca, bloqueando desde entonces sus scripts y marcos. Un sitio nuevo puede cargarse una vez antes de que Mask lo tape, así que la protección real sigue siendo el DNS seguro.

LÍMITES, CON HONESTIDAD
• No es un control parental ni un bloqueador de anuncios como uBlock.
• Las extensiones de Chrome no pueden cambiar el DNS del sistema; ISI DNS copia las direcciones y abre los ajustes de red si también lo quieres ahí.

PRIVACIDAD
Sin cuenta, sin analítica, nada se vende. Tus ajustes se quedan en tu dispositivo. Mask envía los nombres de los sitios que abres al DNS que elegiste (y a Cloudflare, para confirmar errores de escritura). Verificar solo envía dominios de prueba fijos. Código abierto (MIT): https://github.com/0xYisus/isi-dns

---

## Français

**Nom :** ISI DNS — Configurer le DNS sécurisé
**Résumé :** Choisissez un DNS public sûr, configurez le DNS sécurisé de Chrome et vérifiez qu'il fonctionne. Mask ajoute une couche légère.

**Description**

ISI DNS vous aide à choisir un DNS public de confiance (Quad9, CleanBrowsing, AdGuard, OpenDNS FamilyShield, Control D, DNS4EU et d'autres), à le configurer dans Chrome, puis à vérifier qu'il fonctionne.

COMMENT ÇA MARCHE
1. Choisissez un objectif : bloquer les sites pour adultes, éviter les malwares, éviter le phishing, bloquer les domaines publicitaires, confidentialité ou vitesse. Ou répondez à 3 questions rapides.
2. Cliquez sur « Configurer le DNS sécurisé ». ISI DNS copie la bonne adresse et ouvre les paramètres de Chrome. Choisissez un fournisseur personnalisé et collez. Toutes les requêtes de Chrome passent ensuite par ce DNS.
3. Cliquez sur « Vérifier la protection ». ISI DNS vérifie que Chrome ne peut vraiment pas joindre un domaine de test inoffensif bloqué par votre DNS. ✅ ou ❌, sans deviner.

FACULTATIF : MASK
Une couche légère en plus, qui interroge votre DNS sur les sites que vous ouvrez et masque ceux qui sont signalés, en bloquant ensuite leurs scripts et cadres. Un site tout nouveau peut s'afficher une fois avant d'être masqué : la vraie protection reste le DNS sécurisé.

LIMITES, EN TOUTE HONNÊTETÉ
• Ce n'est ni un contrôle parental ni un bloqueur de pubs comme uBlock.
• Les extensions Chrome ne peuvent pas modifier le DNS du système ; ISI DNS copie les adresses et ouvre les réglages réseau si vous le souhaitez.

CONFIDENTIALITÉ
Pas de compte, pas d'analytique, rien n'est vendu. Vos réglages restent sur votre appareil. Mask envoie les noms des sites ouverts au DNS choisi (et à Cloudflare, pour confirmer les fautes de frappe). Vérifier n'envoie que des domaines de test fixes. Code ouvert (MIT) : https://github.com/0xYisus/isi-dns

---

## Dashboard fields

- **Category:** Privacy & Security (if not offered: Tools)
- **Homepage URL:** https://isidns.p3n4.com/
- **Support URL:** https://github.com/0xYisus/isi-dns/issues
- **Privacy policy URL:** https://isidns.p3n4.com/privacy/ ← must be live before submitting (publish `store/privacy.html`)
- **Support email:** jesus@p3n4.com
- **Visibility:** Public

## Single purpose

Help users select a public DNS provider, configure Chrome Secure DNS for it and verify it is active, with an optional DNS-based protection layer (Mask) that uses the same provider.

## Permissions justification

- **storage**: saves the selected DNS provider, Mask on/off, last successful verification time, whether the one-time rating prompt was shown, and a short-lived per-session allow/block cache (`chrome.storage.session`).
- **tabs**: opens Chrome's security settings, the OS network-settings helper, the welcome page and the rating page; checks that a tab is still on the same host before showing the block page; redirects a tab to the block page.
- **webNavigation**: only while Mask is on, reads the hostname of top-level navigations so it can be checked against the chosen DNS provider.
- **declarativeNetRequest**: only while Mask is on, adds rules for hosts the chosen DNS provider flags. Their pages redirect to the extension's block page and their sub-resources are blocked. All rules are removed when Mask is turned off.
- **Host permissions (listed DoH endpoints)**: DNS-over-HTTPS queries to the resolvers in the catalog, plus Cloudflare DoH to confirm non-existent domains. Used by Mask and Verify.
- **Optional host permissions (http/https)**: requested at runtime only when the user turns on Mask, because Chrome requires host access for `declarativeNetRequest` redirect rules.
- **Remote code:** none. All code is in the package.

## Privacy tab (data usage)

- Collected: **Web history**, meaning hostnames of visited pages, only while Mask is on, sent to the user-selected DNS provider and Cloudflare DoH. Not stored by the developer.
- Certify: not sold, used only for the single purpose, not used for creditworthiness or lending.

## Store assets (`store/assets/`)

- `screenshot-1..4-{en,es,fr}.png`: 1280×800 (upload the set that matches each language)
- `promo-small-440x280.png`: small promo tile
- Icon: `icons/icon128.png`
