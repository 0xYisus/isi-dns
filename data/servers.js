/**
 * 23 public DNS resolvers with DoH / secondary where public.
 * Excluded on purpose: resolvers operated under jurisdictions with state
 * access to DNS logs (AliDNS, DNSPod, Yandex, 360, 114DNS).
 */
export const DNS_SERVERS = [
  {
    id: "cloudflare",
    name: "Cloudflare",
    ipv4: "1.1.1.1",
    ipv4Secondary: "1.0.0.1",
    features: ["Unfiltered"],
    tags: ["unfiltered", "privacy", "speed", "doh", "global"],
    filtering: false,
    doh: "https://cloudflare-dns.com/dns-query",
    chromeDohTemplate: "https://cloudflare-dns.com/dns-query{?dns}",
  },
  {
    id: "google",
    name: "Google DNS",
    ipv4: "8.8.8.8",
    ipv4Secondary: "8.8.4.4",
    features: ["DNSSEC", "DoH"],
    tags: ["speed", "doh", "dnssec", "global", "unfiltered"],
    filtering: false,
    doh: "https://dns.google/dns-query",
    chromeDohTemplate: "https://dns.google/dns-query{?dns}",
  },
  {
    id: "quad9",
    name: "Quad9",
    ipv4: "9.9.9.9",
    ipv4Secondary: "149.112.112.112",
    features: ["Malware Block"],
    tags: ["security", "malware", "threat", "doh", "global"],
    filtering: true,
    doh: "https://dns.quad9.net/dns-query",
    chromeDohTemplate: "https://dns.quad9.net/dns-query{?dns}",
  },
  {
    id: "opendns-family",
    name: "OpenDNS FamilyShield",
    ipv4: "208.67.222.123",
    ipv4Secondary: "208.67.220.123",
    features: ["Adult Filter"],
    tags: ["family", "adult", "filter", "global", "doh"],
    filtering: true,
    // Must use FamilyShield DoH — plain doh.opendns.com does NOT block adult sites
    doh: "https://doh.familyshield.opendns.com/dns-query",
    chromeDohTemplate: "https://doh.familyshield.opendns.com/dns-query{?dns}",
  },
  {
    id: "adguard",
    name: "AdGuard DNS",
    ipv4: "94.140.14.14",
    ipv4Secondary: "94.140.15.15",
    features: ["Ads", "Trackers"],
    tags: ["ads", "trackers", "filter", "privacy", "doh", "global"],
    filtering: true,
    doh: "https://dns.adguard-dns.com/dns-query",
    chromeDohTemplate: "https://dns.adguard-dns.com/dns-query{?dns}",
  },
  {
    id: "adguard-family",
    name: "AdGuard Family",
    ipv4: "94.140.14.15",
    ipv4Secondary: "94.140.15.16",
    features: ["Adult Filter", "Ads"],
    tags: ["family", "adult", "ads", "filter", "privacy", "doh", "global"],
    filtering: true,
    doh: "https://family.adguard-dns.com/dns-query",
    chromeDohTemplate: "https://family.adguard-dns.com/dns-query{?dns}",
  },
  {
    id: "controld",
    name: "Control D",
    ipv4: "76.76.2.2",
    ipv4Secondary: "76.76.10.2",
    features: ["Ads", "Trackers"],
    tags: ["ads", "trackers", "filter", "doh", "global"],
    filtering: true,
    doh: "https://freedns.controld.com/p2",
    chromeDohTemplate: "https://freedns.controld.com/p2{?dns}",
  },
  {
    id: "cleanbrowsing",
    name: "CleanBrowsing Security",
    ipv4: "185.228.168.9",
    ipv4Secondary: "185.228.169.9",
    features: ["Threat Block"],
    tags: ["security", "threat", "doh", "global"],
    filtering: true,
    doh: "https://doh.cleanbrowsing.org/doh/security-filter/",
    chromeDohTemplate: "https://doh.cleanbrowsing.org/doh/security-filter/{?dns}",
  },
  {
    id: "cleanbrowsing-adult",
    name: "CleanBrowsing Adult Filter",
    ipv4: "185.228.168.10",
    ipv4Secondary: "185.228.169.11",
    features: ["Adult Filter"],
    tags: ["adult", "family", "filter", "doh", "global"],
    filtering: true,
    doh: "https://doh.cleanbrowsing.org/doh/adult-filter/",
    chromeDohTemplate: "https://doh.cleanbrowsing.org/doh/adult-filter/{?dns}",
  },
  {
    id: "cleanbrowsing-family",
    name: "CleanBrowsing Family",
    ipv4: "185.228.168.168",
    ipv4Secondary: "185.228.169.168",
    features: ["Adult Filter", "Family"],
    tags: ["adult", "family", "filter", "doh", "global"],
    filtering: true,
    doh: "https://doh.cleanbrowsing.org/doh/family-filter/",
    chromeDohTemplate: "https://doh.cleanbrowsing.org/doh/family-filter/{?dns}",
  },
  {
    id: "dns4eu",
    name: "DNS4EU Protective",
    ipv4: "86.54.11.1",
    ipv4Secondary: "86.54.11.211",
    features: ["EU-based", "Threat Block"],
    tags: ["security", "threat", "eu", "privacy", "doh"],
    filtering: true,
    // Not unfiltered.joindns4.eu — that endpoint does not filter threats
    doh: "https://protective.joindns4.eu/dns-query",
    chromeDohTemplate: "https://protective.joindns4.eu/dns-query{?dns}",
  },
  {
    id: "gcore",
    name: "Gcore DNS",
    ipv4: "95.85.95.85",
    ipv4Secondary: "2.56.220.2",
    features: ["Anycast"],
    tags: ["speed", "anycast", "global", "unfiltered"],
    filtering: false,
    doh: null,
    chromeDohTemplate: null,
  },
  {
    id: "dnssb",
    name: "DNS.SB",
    ipv4: "185.222.222.222",
    ipv4Secondary: "185.184.222.222",
    features: ["DNSSEC"],
    tags: ["privacy", "dnssec", "doh", "global"],
    filtering: false,
    doh: "https://doh.dns.sb/dns-query",
    chromeDohTemplate: "https://doh.dns.sb/dns-query{?dns}",
  },
  {
    id: "cira",
    name: "CIRA Canadian Shield",
    ipv4: "149.112.121.20",
    ipv4Secondary: "149.112.122.20",
    features: ["Canada", "Malware"],
    tags: ["security", "threat", "canada", "privacy", "doh"],
    filtering: true,
    // Protected (malware) — private.canadianshield does not filter threats
    doh: "https://protected.canadianshield.cira.ca/dns-query",
    chromeDohTemplate: "https://protected.canadianshield.cira.ca/dns-query{?dns}",
  },
  {
    id: "quad101",
    name: "TWNIC Quad101",
    ipv4: "101.101.101.101",
    ipv4Secondary: "101.102.103.104",
    features: ["Global Nodes"],
    tags: ["speed", "global", "unfiltered"],
    filtering: false,
    doh: "https://dns.twnic.tw/dns-query",
    chromeDohTemplate: "https://dns.twnic.tw/dns-query{?dns}",
  },
  {
    id: "he",
    name: "Hurricane Electric",
    ipv4: "74.82.42.42",
    ipv4Secondary: null,
    features: ["DoH", "DoQ"],
    tags: ["doh", "doq", "privacy", "global", "unfiltered"],
    filtering: false,
    doh: "https://ordns.he.net/dns-query",
    chromeDohTemplate: "https://ordns.he.net/dns-query{?dns}",
  },
  {
    id: "cznic",
    name: "CZ.NIC ODVR",
    ipv4: "193.17.47.1",
    ipv4Secondary: "185.43.135.1",
    features: ["DNSSEC"],
    tags: ["dnssec", "privacy", "eu", "doh"],
    filtering: false,
    doh: "https://odvr.nic.cz/doh",
    chromeDohTemplate: "https://odvr.nic.cz/doh{?dns}",
  },
  {
    id: "dnswatch",
    name: "DNS.WATCH",
    ipv4: "84.200.69.80",
    ipv4Secondary: "84.200.70.40",
    features: ["No Logging"],
    tags: ["privacy", "nolog", "eu", "unfiltered"],
    filtering: false,
    doh: null,
    chromeDohTemplate: null,
  },
  {
    id: "alternate",
    name: "Alternate DNS",
    ipv4: "76.76.19.19",
    ipv4Secondary: "76.223.122.150",
    features: ["Ad Block"],
    tags: ["ads", "filter", "global"],
    filtering: true,
    doh: null,
    chromeDohTemplate: null,
  },
  {
    id: "freifunk",
    name: "Freifunk München",
    ipv4: "5.1.66.255",
    ipv4Secondary: "185.150.99.255",
    features: ["DoH", "DoT"],
    tags: ["privacy", "doh", "dot", "eu", "nolog"],
    filtering: false,
    doh: "https://doh.ffmuc.net/dns-query",
    chromeDohTemplate: "https://doh.ffmuc.net/dns-query{?dns}",
  },
  {
    id: "dnsforge",
    name: "DNS Forge",
    ipv4: "176.9.93.198",
    ipv4Secondary: "176.9.1.117",
    features: ["Ads", "Malware"],
    tags: ["ads", "malware", "security", "filter", "eu", "doh"],
    filtering: true,
    doh: "https://dnsforge.de/dns-query",
    chromeDohTemplate: "https://dnsforge.de/dns-query{?dns}",
  },
  {
    id: "dns4all",
    name: "DNS4All",
    ipv4: "194.0.5.3",
    ipv4Secondary: "194.0.5.4",
    features: ["DoQ", "Beta"],
    tags: ["doq", "privacy", "eu", "unfiltered"],
    filtering: false,
    doh: null,
    chromeDohTemplate: null,
  },
  {
    id: "njalla",
    name: "Njalla DNS",
    ipv4: "95.215.19.53",
    ipv4Secondary: null,
    features: ["No Logging"],
    tags: ["privacy", "nolog", "eu", "unfiltered"],
    filtering: false,
    doh: null,
    chromeDohTemplate: null,
  },
];

export const QUESTIONS = [
  {
    id: "goal",
    textKey: "qGoal",
    options: [
      { id: "security", labelKey: "opt_security" },
      { id: "privacy", labelKey: "opt_privacy" },
      { id: "speed", labelKey: "opt_speed" },
      { id: "filter", labelKey: "opt_filter" },
    ],
  },
  {
    id: "blocking",
    textKey: "qBlocking",
    options: [
      { id: "ads", labelKey: "opt_ads" },
      { id: "adult", labelKey: "opt_adult" },
      { id: "none", labelKey: "opt_none" },
    ],
  },
  {
    id: "region",
    textKey: "qRegion",
    options: [
      { id: "eu", labelKey: "opt_eu" },
      { id: "canada", labelKey: "opt_canada" },
      { id: "global", labelKey: "opt_global" },
    ],
  },
];

/**
 * Concrete usage examples → quiz answers + preferred resolvers.
 * Clicking one skips the quiz and jumps to matching DNS picks.
 */
export const USE_CASES = [
  {
    id: "avoid-malware",
    titleKey: "uc_avoid_malware_title",
    exampleKey: "uc_avoid_malware_example",
    answers: { goal: "security", blocking: "none", region: "global" },
    preferIds: ["quad9", "cleanbrowsing", "dnsforge", "cira"],
  },
  {
    id: "avoid-phishing",
    titleKey: "uc_avoid_phishing_title",
    exampleKey: "uc_avoid_phishing_example",
    answers: { goal: "security", blocking: "none", region: "global" },
    preferIds: ["cleanbrowsing", "quad9", "dns4eu", "cira"],
  },
  {
    id: "block-ads",
    titleKey: "uc_block_ads_title",
    exampleKey: "uc_block_ads_example",
    answers: { goal: "filter", blocking: "ads", region: "global" },
    preferIds: ["adguard", "controld", "dnsforge"],
  },
  {
    id: "privacy",
    titleKey: "uc_privacy_title",
    exampleKey: "uc_privacy_example",
    answers: { goal: "privacy", blocking: "none", region: "eu" },
    preferIds: ["freifunk", "cznic", "dnswatch", "njalla"],
  },
  {
    id: "speed",
    titleKey: "uc_speed_title",
    exampleKey: "uc_speed_example",
    answers: { goal: "speed", blocking: "none", region: "global" },
    preferIds: ["cloudflare", "google", "gcore", "quad101"],
  },
  {
    id: "block-porn",
    titleKey: "uc_block_porn_title",
    exampleKey: "uc_block_porn_example",
    answers: { goal: "filter", blocking: "adult", region: "global" },
    preferIds: [
      "opendns-family",
      "cleanbrowsing-adult",
      "adguard-family",
      "cleanbrowsing-family",
    ],
  },
];

/** Recommend from a use-case: preferred IDs first, then scoring fallback. */
export function recommendForUseCase(useCase) {
  const preferred = (useCase.preferIds || [])
    .map((id) => getServerById(id))
    .filter(Boolean);
  if (preferred.length >= 2) return preferred.slice(0, 2);
  if (preferred.length === 1) {
    const rest = recommendServers(useCase.answers).filter(
      (s) => s.id !== preferred[0].id
    );
    return [preferred[0], ...rest].slice(0, 2);
  }
  return recommendServers(useCase.answers);
}

/**
 * Score servers from questionnaire answers. Returns top picks (1–2).
 */
export function recommendServers(answers) {
  const scored = DNS_SERVERS.map((server) => {
    let score = 0;
    const t = new Set(server.tags);

    switch (answers.goal) {
      case "security":
        if (t.has("security") || t.has("malware") || t.has("threat") || t.has("fraud")) score += 5;
        break;
      case "privacy":
        if (t.has("privacy") || t.has("nolog")) score += 5;
        if (t.has("unfiltered")) score += 1;
        break;
      case "speed":
        if (t.has("speed") || t.has("anycast")) score += 5;
        if (t.has("doh")) score += 1;
        break;
      case "filter":
        if (t.has("filter") || t.has("ads") || t.has("adult") || t.has("family")) score += 5;
        break;
      default:
        break;
    }

    switch (answers.blocking) {
      case "ads":
        if (t.has("ads") || t.has("trackers")) score += 4;
        break;
      case "adult":
        if (t.has("adult")) score += 6;
        else if (t.has("family")) score += 3;
        break;
      case "none":
        if (t.has("unfiltered")) score += 3;
        if (t.has("ads") || t.has("adult") || t.has("family")) score -= 2;
        break;
      default:
        break;
    }

    switch (answers.region) {
      case "eu":
        if (t.has("eu")) score += 4;
        break;
      case "canada":
        if (t.has("canada")) score += 5;
        break;
      case "global":
        if (t.has("global")) score += 1;
        break;
      default:
        break;
    }

    // Prefer servers with DoH when scores tie for Chrome Secure DNS path
    if (server.doh) score += 0.5;

    return { server, score };
  });

  scored.sort((a, b) => b.score - a.score || a.server.name.localeCompare(b.server.name));
  const top = scored.filter((s) => s.score > 0).slice(0, 2);
  if (top.length === 0) {
    return scored.slice(0, 2).map((s) => s.server);
  }
  // If second is far behind, only recommend one
  if (top.length === 2 && top[0].score - top[1].score >= 4) {
    return [top[0].server];
  }
  return top.map((s) => s.server);
}

export function getServerById(id) {
  return DNS_SERVERS.find((s) => s.id === id) || null;
}
