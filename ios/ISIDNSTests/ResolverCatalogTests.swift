import XCTest
@testable import ISIDNS

final class ResolverCatalogTests: XCTestCase {
    func testDefaultIsQuad9() {
        XCTAssertEqual(ResolverCatalog.defaultID, "quad9")
        XCTAssertEqual(ResolverCatalog.defaultResolver.dohURL.absoluteString, "https://dns.quad9.net/dns-query")
        XCTAssertTrue(ResolverCatalog.defaultResolver.filtering)
    }

    func testCloudflareIsListedButNotDefault() {
        XCTAssertNotEqual(ResolverCatalog.defaultResolver.id, "cloudflare")
        let cloudflare = ResolverCatalog.resolver(id: "cloudflare")
        XCTAssertNotNil(cloudflare)
        XCTAssertEqual(cloudflare?.warningKey, "warning_cloudflare")
        XCTAssertFalse(cloudflare?.filtering ?? true)
    }

    func testFamilyResolversExist() {
        let family = ResolverCatalog.all.filter(\.isFamily)
        XCTAssertGreaterThanOrEqual(family.count, 4)
    }

    func testCatalogCoversEncryptedResolvers() {
        XCTAssertEqual(ResolverCatalog.all.count, 21)
        XCTAssertNil(ResolverCatalog.resolver(id: "dnswatch"))
        XCTAssertNil(ResolverCatalog.resolver(id: "alternate"))
    }

    func testEveryResolverHasDoH() {
        for resolver in ResolverCatalog.all {
            XCTAssertEqual(resolver.dohURL.scheme, "https")
            XCTAssertFalse(resolver.servers.isEmpty)
            XCTAssertFalse(resolver.benefitKey.isEmpty)
            if resolver.filtering {
                XCTAssertFalse(resolver.canaries.isEmpty)
            }
        }
    }

    func testUnfilteredCheckDoesNotRequireABlock() {
        var summary = CheckSummary.pending()
        for index in summary.rows.indices {
            summary.rows[index].state = summary.rows[index].id == .testDomainBlocked ? .notApplicable : .passed
        }
        summary.finished = true
        XCTAssertTrue(summary.allPassed)
    }
}
