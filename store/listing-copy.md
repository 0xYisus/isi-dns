# Chrome Web Store listing copy (ISI DNS 1.6.2)

Paste each language into the Chrome Web Store dashboard (Store listing, then the language). The extension name and short description also come from `_locales/*/messages.json` (`extName`, `extDescription`), so the installed package and the listing stay aligned.

Character counts below are for the dashboard fields.

## English (default)

**Name (52/75):** ISI DNS: DNS Changer, Private DNS & Phishing Blocker

**Short description (132/132):** DNS changer: private DNS over HTTPS (DoH). Phishing blocker. Block malicious sites. Family safe DNS. OpenDNS or 1.1.1.1 alternative.

**Long description**

ISI DNS is a DNS changer for Chrome and Edge. It helps you switch to private DNS over HTTPS (DoH), pick a phishing blocker or family safe DNS, and check that the change is really active. Use it as an OpenDNS or Cloudflare 1.1.1.1 alternative when you want a guided setup instead of hunting for resolver addresses.

Private DNS encrypts the lookups your browser makes, so the network you are on cannot read every site name in the clear. A filtering resolver can also refuse known malware, phishing, and other malicious sites before the page loads. ISI DNS does not run those servers. It helps you choose one, copy the right address, open the browser setting, and verify the result.

HOW IT WORKS
1. Pick a goal: avoid malware, avoid phishing, block ad domains, privacy, speed, or a family filter. Or answer 3 short questions and get a match from the catalog.
2. Click Set Chrome Secure DNS (on Microsoft Edge: Set Edge Secure DNS). ISI DNS copies the DoH address and opens the browser settings. Choose a custom provider and paste. Lookups then go through that private DNS.
3. Click Verify protection. ISI DNS asks the provider which harmless test domain it blocks, checks that the browser is online, and checks that the browser itself cannot reach that domain. You get a clear yes or no. The toolbar badge says OK when the check succeeds.

WHY PEOPLE USE A DNS CHANGER
Many people search for a DNS changer, private DNS, or a phishing blocker because the default resolver from an internet provider is neither encrypted nor filtered. ISI DNS is built for that job. Quad9 is a common pick against malware. CleanBrowsing or DNS4EU help with phishing. OpenDNS FamilyShield, AdGuard Family, or CleanBrowsing Family are family safe DNS options for shared computers. Cloudflare 1.1.1.1 and other unfiltered resolvers are there when speed or privacy matters more than blocking.

If you already know OpenDNS or Cloudflare 1.1.1.1, ISI DNS still helps: it copies the matching DoH address, opens Secure DNS, and verifies that the browser is using the filter you chose. That check is the part a plain DNS changer usually skips.

WHO IT IS FOR
Anyone who wants to change DNS in the browser, turn on private DNS, and add a phishing blocker without creating an account. It is a setup assistant with a check. It is not an antivirus, and it is not a replacement for an in-page ad blocker such as uBlock.

FAMILY SAFE DNS, WITH HONEST LIMITS
Family filters can refuse adult sites at DNS level. That is useful on a shared computer. It is not a parental lock. A determined person can turn the setting off. For children, set the same DNS on the router as well.

HONEST LIMITS
Not an in-page ad blocker. DNS can only refuse whole domains.
Chrome and Edge extensions cannot change the operating system's DNS. ISI DNS copies the addresses and opens your network settings if you want that too.
Mask, the optional extra layer, is off until you turn it on. A brand-new site can load once before Mask covers it, so Secure DNS remains the real protection.

PRIVACY
No account. No analytics. Nothing sold. Settings stay on your device. Verify sends only fixed test domains. Mask, off unless you turn it on, sends hostnames you open to the DNS you chose (and to Cloudflare, to tell a typo from a block). Open source (MIT): https://github.com/0xYisus/isi-dns

Available in English, Spanish, and French.

## Español

**Nombre (58/75):** ISI DNS: Cambiar DNS, DNS privado y bloqueador de phishing

**Descripción corta (132/132):** Cambiar DNS a DNS privado con DoH. Bloqueador de phishing: bloquea sitios maliciosos. DNS familiar. Alternativa a OpenDNS o 1.1.1.1.

**Descripción larga**

ISI DNS sirve para cambiar DNS en Chrome y Edge. Te ayuda a pasar a un DNS privado con DNS over HTTPS (DoH), elegir un bloqueador de phishing o un DNS familiar, y comprobar que el cambio está activo de verdad. Úsalo como alternativa a OpenDNS o a Cloudflare 1.1.1.1 si prefieres una guía clara en vez de buscar las direcciones a mano.

El DNS privado cifra las consultas del navegador, así que la red no ve en claro cada nombre de sitio. Un resolver con filtro también puede rechazar malware, phishing y otros sitios maliciosos antes de que cargue la página. ISI DNS no es ese servidor. Te ayuda a elegir uno, copiar la dirección correcta, abrir el ajuste del navegador y verificar el resultado.

CÓMO FUNCIONA
1. Elige un objetivo: evitar malware, evitar phishing, bloquear dominios de anuncios, privacidad, velocidad o un filtro familiar. O responde 3 preguntas y recibe una recomendación del catálogo.
2. Pulsa Configurar DNS seguro de Chrome (en Microsoft Edge: Configurar DNS seguro de Edge). ISI DNS copia la dirección DoH y abre los ajustes. Elige un proveedor personalizado y pega. A partir de ahí, las consultas pasan por ese DNS privado.
3. Pulsa Verificar protección. ISI DNS pregunta al proveedor qué dominio de prueba inofensivo bloquea, comprueba que el navegador tiene conexión y comprueba que el propio navegador no llega a ese dominio. Sí o no, sin adivinar. La insignia de la barra dice OK cuando la comprobación sale bien.

PARA QUÉ SIRVE CAMBIAR DNS
Mucha gente busca cómo cambiar DNS, activar un DNS privado o un bloqueador de phishing porque el DNS del operador no va cifrado ni filtrado. ISI DNS está hecho para eso. Quad9 es una opción habitual contra malware. CleanBrowsing o DNS4EU ayudan contra el phishing. OpenDNS FamilyShield, AdGuard Family o CleanBrowsing Family son DNS familiar para ordenadores compartidos. Cloudflare 1.1.1.1 y otros resolvers sin filtro están cuando importan más la velocidad o la privacidad.

Si ya conoces OpenDNS o Cloudflare 1.1.1.1, ISI DNS sigue ayudando: copia la dirección DoH, abre el DNS seguro y verifica que el navegador usa el filtro que elegiste. Esa comprobación es lo que un cambiador de DNS suele saltarse.

PARA QUIÉN ES
Para quien quiera cambiar DNS en el navegador, usar DNS privado y añadir un bloqueador de phishing sin crear una cuenta. Es un asistente de configuración con comprobación. No es un antivirus ni un sustituto de un bloqueador de anuncios dentro de la página, como uBlock.

DNS FAMILIAR, CON LÍMITES CLAROS
El filtro familiar puede rechazar webs para adultos a nivel DNS. Sirve en un ordenador compartido. No es un control parental. Quien se lo proponga puede apagarlo. Para menores, configura el mismo DNS también en el router.

LÍMITES, CON HONESTIDAD
No bloquea anuncios dentro de la página. El DNS solo puede rechazar dominios enteros.
Las extensiones de Chrome y Edge no pueden cambiar el DNS del sistema. ISI DNS copia las direcciones y abre los ajustes de red si también lo quieres ahí.
Mask, la capa extra opcional, está apagada hasta que la actives. Un sitio nuevo puede cargarse una vez antes de que Mask lo tape, así que la protección real sigue siendo el DNS seguro.

PRIVACIDAD
Sin cuenta. Sin analítica. Nada se vende. Los ajustes se quedan en tu dispositivo. Verificar solo envía dominios de prueba fijos. Mask, apagada salvo que la actives, envía los nombres de los sitios que abres al DNS que elegiste (y a Cloudflare, para distinguir una errata de un bloqueo). Código abierto (MIT): https://github.com/0xYisus/isi-dns

Disponible en inglés, español y francés.

## Français

**Nom (52/75) :** ISI DNS : changer de DNS, DNS privé et anti-phishing

**Description courte (125/132) :** Changer de DNS vers un DNS privé (DoH). Anti-phishing des sites malveillants. DNS familial. Alternative à OpenDNS ou 1.1.1.1.

**Description longue**

ISI DNS sert à changer de DNS dans Chrome et Edge. Il vous aide à passer à un DNS privé avec DNS over HTTPS (DoH), à choisir un anti-phishing ou un DNS familial, et à vérifier que le changement est vraiment actif. Utilisez-le comme alternative à OpenDNS ou à Cloudflare 1.1.1.1 si vous préférez un parcours guidé plutôt que de chercher les adresses vous-même.

Le DNS privé chiffre les requêtes du navigateur, pour que le réseau ne lise pas en clair chaque nom de site. Un résolveur filtrant peut aussi refuser les malwares, le phishing et d'autres sites malveillants avant le chargement de la page. ISI DNS n'est pas ce serveur. Il vous aide à en choisir un, à copier la bonne adresse, à ouvrir le réglage du navigateur et à vérifier le résultat.

COMMENT ÇA MARCHE
1. Choisissez un objectif : éviter les malwares, éviter le phishing, bloquer les domaines publicitaires, confidentialité, vitesse ou un filtre familial. Ou répondez à 3 questions et recevez une recommandation du catalogue.
2. Cliquez sur Configurer le DNS sécurisé de Chrome (dans Microsoft Edge : Configurer le DNS sécurisé d'Edge). ISI DNS copie l'adresse DoH et ouvre les paramètres. Choisissez un fournisseur personnalisé et collez. Les requêtes passent ensuite par ce DNS privé.
3. Cliquez sur Vérifier la protection. ISI DNS demande au fournisseur quel domaine de test inoffensif il bloque, vérifie que le navigateur est en ligne, puis vérifie que le navigateur lui-même ne peut pas joindre ce domaine. Oui ou non, sans deviner. Le badge de la barre affiche OK quand la vérification réussit.

POURQUOI CHANGER DE DNS
Beaucoup de personnes cherchent comment changer de DNS, activer un DNS privé ou un anti-phishing, parce que le DNS du fournisseur d'accès n'est ni chiffré ni filtré. ISI DNS est fait pour cela. Quad9 est un choix courant contre les malwares. CleanBrowsing ou DNS4EU aident contre le phishing. OpenDNS FamilyShield, AdGuard Family ou CleanBrowsing Family sont des DNS familiaux pour les ordinateurs partagés. Cloudflare 1.1.1.1 et d'autres résolveurs non filtrés restent disponibles quand la vitesse ou la vie privée comptent davantage.

Si vous connaissez déjà OpenDNS ou Cloudflare 1.1.1.1, ISI DNS aide quand même : il copie l'adresse DoH, ouvre le DNS sécurisé et vérifie que le navigateur utilise le filtre choisi. Cette vérification est l'étape qu'un simple changeur de DNS oublie souvent.

POUR QUI
Pour qui veut changer de DNS dans le navigateur, utiliser un DNS privé et ajouter un anti-phishing sans créer de compte. C'est un assistant de configuration avec une vérification. Ce n'est pas un antivirus, et ce n'est pas un remplaçant d'un bloqueur de pubs dans la page, comme uBlock.

DNS FAMILIAL, AVEC DES LIMITES CLAIRES
Le filtre familial peut refuser les sites pour adultes au niveau DNS. C'est utile sur un ordinateur partagé. Ce n'est pas un contrôle parental. Une personne déterminée peut le désactiver. Pour les enfants, réglez aussi le même DNS sur le routeur.

LIMITES, EN TOUTE HONNÊTETÉ
Ce n'est pas un bloqueur de pubs dans la page. Le DNS ne peut refuser que des domaines entiers.
Les extensions Chrome et Edge ne peuvent pas modifier le DNS du système. ISI DNS copie les adresses et ouvre les réglages réseau si vous le souhaitez aussi.
Mask, la couche facultative, reste éteinte tant que vous ne l'activez pas. Un site tout nouveau peut s'afficher une fois avant d'être masqué : la vraie protection reste le DNS sécurisé.

CONFIDENTIALITÉ
Pas de compte. Pas d'analytique. Rien n'est vendu. Les réglages restent sur l'appareil. Vérifier n'envoie que des domaines de test fixes. Mask, éteint tant que vous ne l'activez pas, envoie les noms des sites ouverts au DNS choisi (et à Cloudflare, pour distinguer une faute de frappe d'un blocage). Code ouvert (MIT) : https://github.com/0xYisus/isi-dns

Disponible en anglais, espagnol et français.

## Dashboard fields

- Category: Privacy & Security (if not offered: Tools)
- Homepage URL: https://isidns.p3n4.com/
- Support URL: https://github.com/0xYisus/isi-dns/issues
- Privacy policy URL: https://isidns.p3n4.com/privacy/
- Support email: jesus@p3n4.com
- Visibility: Public
- Languages to enable: English, Spanish, French (Belgium and Luxembourg use the French listing)

## After upload

The package supplies the name and short description. Paste the long description for each language. Screenshots and promo tiles stay in `store-assets/`.
