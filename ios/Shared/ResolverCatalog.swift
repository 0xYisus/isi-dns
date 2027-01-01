import Foundation

enum ResolverGroup: String, CaseIterable, Identifiable {
    case recommended
    case security
    case family
    case ads
    case privacy

    var id: String { rawValue }

    var titleKey: String {
        switch self {
        case .recommended: return "group_recommended"
        case .security: return "group_security"
        case .family: return "group_family"
        case .ads: return "group_ads"
        case .privacy: return "group_privacy"
        }
    }
}

struct DNSResolver: Equatable, Identifiable, Hashable {
    let id: String
    let nameKey: String
    let dohURL: URL
    let servers: [String]
    let canaries: [String]
    let isFamily: Bool
    let filtering: Bool
    let group: ResolverGroup
    let benefitKey: String
    let warningKey: String?
}

enum ResolverCatalog {
    /// Unfiltered confirmation resolvers. DNS.SB is first because Cloudflare
    /// 1.1.1.1 stops answering Belgian IPs on 9 January 2027.
    static let referenceDoHs = [
        URL(string: "https://doh.dns.sb/dns-query")!,
        URL(string: "https://dns.google/dns-query")!,
    ]

    static var referenceDoH: URL { referenceDoHs[0] }

    static let defaultID = "quad9"

    static let all: [DNSResolver] = [
        item("quad9", "resolver_quad9", "https://dns.quad9.net/dns-query", ["9.9.9.9", "149.112.112.112"], ["malware.wicar.org", "isitblocked.org"], group: .security, filtering: true, benefit: "benefit_quad9"),
        item("dns4eu", "resolver_dns4eu", "https://protective.joindns4.eu/dns-query", ["86.54.11.1", "86.54.11.211"], ["malware.wicar.org"], group: .security, filtering: true, benefit: "benefit_dns4eu"),
        item("cleanbrowsing", "resolver_cleanbrowsing", "https://doh.cleanbrowsing.org/doh/security-filter/", ["185.228.168.9", "185.228.169.9"], ["internetbadguys.com", "malware.wicar.org"], group: .security, filtering: true, benefit: "benefit_cleanbrowsing"),
        item("cira", "resolver_cira", "https://protected.canadianshield.cira.ca/dns-query", ["149.112.121.20", "149.112.122.20"], ["malware.wicar.org"], group: .security, filtering: true, benefit: "benefit_cira"),
        item("dnsforge", "resolver_dnsforge", "https://dnsforge.de/dns-query", ["176.9.93.198", "176.9.1.117"], ["internetbadguys.com", "doubleclick.net"], group: .security, filtering: true, benefit: "benefit_dnsforge"),

        item("adguard-family", "resolver_family", "https://family.adguard-dns.com/dns-query", ["94.140.14.15", "94.140.15.16"], ["doubleclick.net", "malware.wicar.org"], group: .family, filtering: true, family: true, benefit: "benefit_family"),
        item("opendns-family", "resolver_opendns_family", "https://doh.familyshield.opendns.com/dns-query", ["208.67.222.123", "208.67.220.123"], ["internetbadguys.com"], group: .family, filtering: true, family: true, benefit: "benefit_opendns_family"),
        item("cleanbrowsing-adult", "resolver_cleanbrowsing_adult", "https://doh.cleanbrowsing.org/doh/adult-filter/", ["185.228.168.10", "185.228.169.11"], ["internetbadguys.com", "malware.wicar.org"], group: .family, filtering: true, family: true, benefit: "benefit_cleanbrowsing_adult"),
        item("cleanbrowsing-family", "resolver_cleanbrowsing_family", "https://doh.cleanbrowsing.org/doh/family-filter/", ["185.228.168.168", "185.228.169.168"], ["internetbadguys.com", "malware.wicar.org"], group: .family, filtering: true, family: true, benefit: "benefit_cleanbrowsing_family"),

        item("adguard", "resolver_adguard", "https://dns.adguard-dns.com/dns-query", ["94.140.14.14", "94.140.15.15"], ["doubleclick.net", "malware.wicar.org"], group: .ads, filtering: true, benefit: "benefit_adguard"),
        item("controld", "resolver_controld", "https://freedns.controld.com/p2", ["76.76.2.2", "76.76.10.2"], ["doubleclick.net", "malware.wicar.org"], group: .ads, filtering: true, benefit: "benefit_controld"),

        item("cloudflare", "resolver_cloudflare", "https://cloudflare-dns.com/dns-query", ["1.1.1.1", "1.0.0.1"], [], group: .privacy, filtering: false, benefit: "benefit_cloudflare", warning: "warning_cloudflare"),
        item("google", "resolver_google", "https://dns.google/dns-query", ["8.8.8.8", "8.8.4.4"], [], group: .privacy, filtering: false, benefit: "benefit_google"),
        item("dnssb", "resolver_dnssb", "https://doh.dns.sb/dns-query", ["185.222.222.222", "185.184.222.222"], [], group: .privacy, filtering: false, benefit: "benefit_dnssb"),
        item("quad101", "resolver_quad101", "https://dns.twnic.tw/dns-query", ["101.101.101.101", "101.102.103.104"], [], group: .privacy, filtering: false, benefit: "benefit_quad101"),
        item("he", "resolver_he", "https://ordns.he.net/dns-query", ["74.82.42.42"], [], group: .privacy, filtering: false, benefit: "benefit_he"),
        item("cznic", "resolver_cznic", "https://odvr.nic.cz/doh", ["193.17.47.1", "185.43.135.1"], [], group: .privacy, filtering: false, benefit: "benefit_cznic"),
        item("freifunk", "resolver_freifunk", "https://doh.ffmuc.net/dns-query", ["5.1.66.255", "185.150.99.255"], [], group: .privacy, filtering: false, benefit: "benefit_freifunk"),
        item("gcore", "resolver_gcore", "https://gcoredns.com/dns-query", ["95.85.95.85", "2.56.220.2"], [], group: .privacy, filtering: false, benefit: "benefit_gcore"),
        item("njalla", "resolver_njalla", "https://dns.njal.la/dns-query", ["95.215.19.53"], [], group: .privacy, filtering: false, benefit: "benefit_njalla"),
        item("dns4all", "resolver_dns4all", "https://doh.dns4all.eu/dns-query", ["194.0.5.3", "194.0.5.4"], [], group: .privacy, filtering: false, benefit: "benefit_dns4all"),
    ]

    static var defaultResolver: DNSResolver {
        resolver(id: defaultID)!
    }

    static func resolver(id: String) -> DNSResolver? {
        all.first { $0.id == id }
    }

    static func selected() -> DNSResolver {
        let stored = AppGroup.defaults.string(forKey: AppGroup.resolverDefaultsKey) ?? defaultID
        return resolver(id: stored) ?? defaultResolver
    }

    static func saveSelection(_ resolver: DNSResolver) {
        AppGroup.defaults.set(resolver.id, forKey: AppGroup.resolverDefaultsKey)
    }

    static func grouped() -> [(ResolverGroup, [DNSResolver])] {
        var sections: [(ResolverGroup, [DNSResolver])] = [(.recommended, [defaultResolver])]
        for group in [ResolverGroup.security, .family, .ads, .privacy] {
            let items = all.filter { $0.group == group && $0.id != defaultID }
            if !items.isEmpty {
                sections.append((group, items))
            }
        }
        return sections
    }

    private static func item(
        _ id: String,
        _ nameKey: String,
        _ doh: String,
        _ servers: [String],
        _ canaries: [String],
        group: ResolverGroup,
        filtering: Bool,
        family: Bool = false,
        benefit: String,
        warning: String? = nil
    ) -> DNSResolver {
        DNSResolver(
            id: id,
            nameKey: nameKey,
            dohURL: URL(string: doh)!,
            servers: servers,
            canaries: canaries,
            isFamily: family,
            filtering: filtering,
            group: group,
            benefitKey: benefit,
            warningKey: warning
        )
    }
}
