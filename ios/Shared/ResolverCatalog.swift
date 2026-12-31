import Foundation

struct DNSResolver: Equatable, Identifiable, Hashable {
    let id: String
    let nameKey: String
    let dohURL: URL
    let servers: [String]
    let canaries: [String]
    let isFamily: Bool
    let benefitKey: String
}

enum ResolverCatalog {
    /// Unfiltered confirmation resolver. DNS.SB is used instead of Cloudflare
    /// because Cloudflare 1.1.1.1 stops answering Belgian IPs on 9 January 2027.
    static let referenceDoH = URL(string: "https://doh.dns.sb/dns-query")!

    static let defaultID = "quad9"

    static let all: [DNSResolver] = [
        DNSResolver(
            id: "quad9",
            nameKey: "resolver_quad9",
            dohURL: URL(string: "https://dns.quad9.net/dns-query")!,
            servers: ["9.9.9.9", "149.112.112.112"],
            canaries: ["malware.wicar.org", "isitblocked.org"],
            isFamily: false,
            benefitKey: "benefit_quad9"
        ),
        DNSResolver(
            id: "dns4eu",
            nameKey: "resolver_dns4eu",
            dohURL: URL(string: "https://protective.joindns4.eu/dns-query")!,
            servers: ["86.54.11.1", "86.54.11.211"],
            canaries: ["malware.wicar.org"],
            isFamily: false,
            benefitKey: "benefit_dns4eu"
        ),
        DNSResolver(
            id: "cleanbrowsing",
            nameKey: "resolver_cleanbrowsing",
            dohURL: URL(string: "https://doh.cleanbrowsing.org/doh/security-filter/")!,
            servers: ["185.228.168.9", "185.228.169.9"],
            canaries: ["internetbadguys.com", "malware.wicar.org"],
            isFamily: false,
            benefitKey: "benefit_cleanbrowsing"
        ),
        DNSResolver(
            id: "adguard",
            nameKey: "resolver_adguard",
            dohURL: URL(string: "https://dns.adguard-dns.com/dns-query")!,
            servers: ["94.140.14.14", "94.140.15.15"],
            canaries: ["doubleclick.net", "malware.wicar.org"],
            isFamily: false,
            benefitKey: "benefit_adguard"
        ),
        DNSResolver(
            id: "adguard-family",
            nameKey: "resolver_family",
            dohURL: URL(string: "https://family.adguard-dns.com/dns-query")!,
            servers: ["94.140.14.15", "94.140.15.16"],
            canaries: ["doubleclick.net", "malware.wicar.org"],
            isFamily: true,
            benefitKey: "benefit_family"
        ),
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
}
