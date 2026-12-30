import XCTest
@testable import ISIDNS

final class ResolverCatalogTests: XCTestCase {
    func testDefaultIsQuad9() {
        XCTAssertEqual(ResolverCatalog.defaultID, "quad9")
        XCTAssertEqual(ResolverCatalog.defaultResolver.dohURL.absoluteString, "https://dns.quad9.net/dns-query")
        XCTAssertFalse(ResolverCatalog.defaultResolver.isFamily)
    }

    func testDoesNotDefaultToCloudflare() {
        XCTAssertNotEqual(ResolverCatalog.defaultResolver.id, "cloudflare")
        XCTAssertFalse(ResolverCatalog.all.contains { $0.id == "cloudflare" })
        XCTAssertFalse(ResolverCatalog.referenceDoH.host?.contains("cloudflare") ?? true)
    }

    func testFamilyModeExists() {
        let family = ResolverCatalog.all.filter(\.isFamily)
        XCTAssertEqual(family.count, 1)
        XCTAssertEqual(family.first?.id, "adguard-family")
    }

    func testEveryResolverHasDoHAndCanary() {
        for resolver in ResolverCatalog.all {
            XCTAssertEqual(resolver.dohURL.scheme, "https")
            XCTAssertFalse(resolver.servers.isEmpty)
            XCTAssertFalse(resolver.canaries.isEmpty)
        }
    }
}
