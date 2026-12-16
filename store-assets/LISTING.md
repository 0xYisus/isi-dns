# Chrome Web Store listing — ISI DNS 1.6.0

Paste these into the dashboard for each language (Store listing → Add language). The extension name and short description also live in `_locales/*/messages.json` (`extName`, `extDescription`), so the installed extension matches the listing.

Assets in this folder were captured from the 1.6.0 build loaded in Chrome for Testing.

---

## English (default)

**Name (47/75):** ISI DNS — Secure DNS (DoH), DNS changer & check

**Summary (124/132):** Secure DNS over HTTPS (DoH): pick Quad9 or another DNS changer for malware and phishing blocking or privacy, then verify it.

**Description**

Secure DNS, set up and checked. ISI DNS helps you choose a public DNS-over-HTTPS (DoH) provider — Quad9 for malware, CleanBrowsing or DNS4EU for phishing, AdGuard or Control D for ad domains, or an EU resolver for privacy — then configure Chrome Secure DNS and verify that it is really on.

HOW IT WORKS
1. Pick a goal: avoid malware, avoid phishing, block ad domains, privacy, speed, or a family filter. Or answer 3 questions.
2. Click "Set Chrome Secure DNS". ISI DNS copies the DoH address and opens Chrome's settings. Choose a custom provider and paste. Chrome's lookups then go through that DNS.
3. Click "Verify protection". ISI DNS asks your provider which harmless test domain it blocks, checks that Chrome is online, and checks that Chrome itself can't reach that domain. You get a clear yes or no. The toolbar badge says OK when the check succeeds.

WHO IT IS FOR
Anyone who wants encrypted DNS (DoH) and a filter for malware and phishing, without an account. It is a DNS changer with a check, not a replacement for an antivirus or for uBlock.

HONEST LIMITS
• Not a parental control. A determined person can turn it off. Family filters are a light extra layer, not a lock.
• Not an in-page ad blocker. DNS can only refuse whole domains.
• Chrome extensions cannot change the operating system's DNS. ISI DNS copies the addresses and opens your network settings if you want that too.

PRIVACY
No account. No analytics. Nothing sold. Settings stay on your device. Verify sends only fixed test domains. The optional Mask feature, off unless you turn it on, sends hostnames you open to the DNS you chose (and to Cloudflare, to tell a typo from a block). Open source (MIT): https://github.com/0xYisus/isi-dns

Available in English, Español and Français.

---

## Español

**Nombre (53/75):** ISI DNS — DNS seguro (DoH): configúralo y compruébalo

**Resumen (118/132):** DNS seguro con DoH: elige Quad9, bloquea malware y phishing o gana privacidad. Cambia el DNS y comprueba que funciona.

**Descripción**

DNS seguro (DNS over HTTPS, DoH), configurado y comprobado. ISI DNS te ayuda a elegir un DNS público — Quad9 contra malware, CleanBrowsing o DNS4EU contra phishing, AdGuard o Control D contra dominios de anuncios, o un resolver de la UE para privacidad — a activar el DNS seguro de Chrome y a verificar que de verdad está en marcha.

CÓMO FUNCIONA
1. Elige un objetivo: evitar malware, evitar phishing, bloquear dominios de anuncios, privacidad, velocidad o un filtro familiar. O responde 3 preguntas.
2. Pulsa «Configurar DNS seguro de Chrome». ISI DNS copia la dirección DoH y abre los ajustes de Chrome. Elige un proveedor personalizado y pega. Las consultas de Chrome pasan por ese DNS.
3. Pulsa «Verificar protección». ISI DNS pregunta a tu proveedor qué dominio de prueba inofensivo bloquea, comprueba que Chrome tiene conexión y comprueba que Chrome no llega a ese dominio. Sí o no, sin adivinar. La insignia de la barra dice OK cuando la comprobación sale bien.

PARA QUIÉN ES
Para quien quiera DNS cifrado (DoH) y un filtro de malware y phishing, sin cuenta. Es un cambiador de DNS con comprobación, no un antivirus ni un sustituto de uBlock.

LÍMITES, CON HONESTIDAD
• No es un control parental. Quien se lo proponga puede apagarlo. El filtro familiar es una capa ligera, no un candado.
• No es un bloqueador de anuncios dentro de la página. El DNS solo puede rechazar dominios enteros.
• Las extensiones de Chrome no pueden cambiar el DNS del sistema. ISI DNS copia las direcciones y abre los ajustes de red si también lo quieres ahí.

PRIVACIDAD
Sin cuenta. Sin analítica. Nada se vende. Los ajustes se quedan en tu dispositivo. Verificar solo envía dominios de prueba fijos. Mask, apagado salvo que lo actives, envía los nombres de los sitios que abres al DNS que elegiste (y a Cloudflare, para distinguir una errata de un bloqueo). Código abierto (MIT): https://github.com/0xYisus/isi-dns

Disponible en English, Español y Français.

---

## Français

**Nom (53/75) :** ISI DNS — DNS sécurisé (DoH) : configurer et vérifier

**Résumé (115/132) :** DNS sécurisé (DoH) : Quad9 ou un autre, blocage malware et phishing, vie privée. Changeur DNS, vérifiez en un clic.

**Description**

DNS sécurisé (DNS over HTTPS, DoH), configuré et vérifié. ISI DNS vous aide à choisir un DNS public — Quad9 contre les malwares, CleanBrowsing ou DNS4EU contre le phishing, AdGuard ou Control D contre les domaines publicitaires, ou un résolveur de l'UE pour la vie privée — à activer le DNS sécurisé de Chrome et à vérifier qu'il est vraiment en service.

COMMENT ÇA MARCHE
1. Choisissez un objectif : éviter les malwares, éviter le phishing, bloquer les domaines publicitaires, confidentialité, vitesse ou un filtre familial. Ou répondez à 3 questions.
2. Cliquez sur « Configurer le DNS sécurisé ». ISI DNS copie l'adresse DoH et ouvre les paramètres de Chrome. Choisissez un fournisseur personnalisé et collez. Les requêtes de Chrome passent ensuite par ce DNS.
3. Cliquez sur « Vérifier la protection ». ISI DNS demande à votre fournisseur quel domaine de test inoffensif il bloque, vérifie que Chrome est en ligne, puis vérifie que Chrome ne peut pas joindre ce domaine. Oui ou non, sans deviner. Le badge de la barre affiche OK quand la vérification réussit.

POUR QUI
Pour qui veut un DNS chiffré (DoH) et un filtre malware et phishing, sans compte. C'est un changeur de DNS avec une vérification, pas un antivirus et pas un remplaçant d'uBlock.

LIMITES, EN TOUTE HONNÊTETÉ
• Ce n'est pas un contrôle parental. Quelqu'un de déterminé peut le désactiver. Le filtre familial est une couche légère, pas un verrou.
• Ce n'est pas un bloqueur de pubs dans la page. Le DNS ne peut refuser que des domaines entiers.
• Les extensions Chrome ne peuvent pas modifier le DNS du système. ISI DNS copie les adresses et ouvre les réglages réseau si vous le souhaitez aussi.

CONFIDENTIALITÉ
Pas de compte. Pas d'analytique. Rien n'est vendu. Les réglages restent sur l'appareil. Vérifier n'envoie que des domaines de test fixes. Mask, éteint tant que vous ne l'activez pas, envoie les noms des sites ouverts au DNS choisi (et à Cloudflare, pour distinguer une faute de frappe d'un blocage). Code ouvert (MIT) : https://github.com/0xYisus/isi-dns

Disponible en English, Español et Français.

---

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
| `screenshot-1-{en,es,fr}.png` | 1280×800 | Choose a DNS by goal (malware and phishing first) |
| `screenshot-2-{en,es,fr}.png` | 1280×800 | Configure Chrome Secure DNS |
| `screenshot-3-{en,es,fr}.png` | 1280×800 | One-click Verify |
| `screenshot-4-{en,es,fr}.png` | 1280×800 | Privacy: no account, no analytics, open source |
| `screenshot-5-{en,es,fr}.png` | 1280×800 | Catalog |
| `promo-small-440x280.png` | 440×280 | Small promo tile |
| `marquee-1400x560.png` | 1400×560 | Marquee |
| `configure-verify.mp4` | ~12 s | Configure, then Verify (LinkedIn) |
| `configure-verify.gif` | ~12 s | Same flow, GIF |

Screenshots show the real popup from the 1.6.0 build. The Verify frame was taken with Chrome unable to resolve Quad9's test name `isitblocked.org`, which is the same outcome Verify reports when Secure DNS is on. An unfiltered profile reports "Not active yet" for the same providers.
