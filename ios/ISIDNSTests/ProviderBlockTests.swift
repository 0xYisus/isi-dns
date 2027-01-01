import XCTest
@testable import ISIDNS

final class ProviderBlockTests: XCTestCase {
    func testEveryFilteringProviderHasAKnownBlockSignature() {
        let signatures: [String: BlockSignature] = [
            "quad9": .nxdomain,
            "dns4eu": .sinkhole(["51.15.69.11", "2001:bc8:1640:3ffd:dc00:ff:fe4a:3ec9"]),
            "cleanbrowsing": .nxdomain,
            "cira": .sinkhole(["99.83.179.4", "75.2.78.236"]),
            "dnsforge": .sinkhole(["0.0.0.0", "::"]),
            "adguard-family": .sinkhole(["0.0.0.0", "94.140.14.33"]),
            "opendns-family": .sinkhole(["146.112.61.108", "::ffff:146.112.61.108"]),
            "cleanbrowsing-adult": .nxdomain,
            "cleanbrowsing-family": .nxdomain,
            "adguard": .sinkhole(["0.0.0.0", "94.140.14.33"]),
            "controld": .sinkhole(["0.0.0.0", "::"]),
        ]

        for resolver in ResolverCatalog.all {
            if resolver.filtering {
                guard let signature = signatures[resolver.id] else {
                    XCTFail("Missing block signature for \(resolver.id)")
                    continue
                }
                XCTAssertFalse(resolver.canaries.isEmpty, resolver.id)
                assertBlocked(signature, provider: resolver.id)
            } else {
                XCTAssertTrue(resolver.canaries.isEmpty, resolver.id)
                XCTAssertEqual(ProtectionCheck.systemBlocks(lookup: .addresses(["1.2.3.4"])), false)
            }
        }
    }

    func testQuad9NXDOMAINCountsAsBlocked() {
        XCTAssertEqual(DNSMessage.classify(DNSAnswer(ok: true, rcode: 3, answers: 0, addresses: [])), .nxdomain)
        XCTAssertEqual(ProtectionCheck.systemBlocks(lookup: .missing), true)
    }

    func testCleanBrowsingNXDOMAINCountsAsBlocked() {
        for id in ["cleanbrowsing", "cleanbrowsing-adult", "cleanbrowsing-family"] {
            XCTAssertEqual(ResolverCatalog.resolver(id: id)?.filtering, true)
            XCTAssertEqual(ProtectionCheck.systemBlocks(lookup: .missing), true)
        }
    }

    func testDNS4EUBlockPageAddressesAreSinkholes() {
        XCTAssertTrue(DNSMessage.isSinkhole("51.15.69.11"))
        XCTAssertTrue(DNSMessage.isSinkhole("2001:0bc8:1640:3ffd:dc00:00ff:fe4a:3ec9"))
        XCTAssertEqual(
            ProtectionCheck.systemBlocks(lookup: .addresses(["51.15.69.11", "2001:bc8:1640:3ffd:dc00:ff:fe4a:3ec9"])),
            true
        )
    }

    func testCIRACloudFrontBlockAddressesAreSinkholes() {
        XCTAssertTrue(DNSMessage.isSinkhole("99.83.179.4"))
        XCTAssertTrue(DNSMessage.isSinkhole("75.2.78.236"))
        XCTAssertEqual(ProtectionCheck.systemBlocks(lookup: .addresses(["99.83.179.4", "75.2.78.236"])), true)
    }

    func testAdGuardAndControlDAndDNSForgeNullRoutesAreSinkholes() {
        XCTAssertTrue(DNSMessage.isSinkhole("0.0.0.0"))
        XCTAssertTrue(DNSMessage.isSinkhole("::"))
        XCTAssertTrue(DNSMessage.isSinkhole("94.140.14.33"))
        XCTAssertEqual(ProtectionCheck.systemBlocks(lookup: .addresses(["0.0.0.0", "::"])), true)
        XCTAssertEqual(ProtectionCheck.systemBlocks(lookup: .addresses(["94.140.14.33"])), true)
    }

    func testOpenDNSFamilyShieldBlockPageIsASinkhole() {
        XCTAssertTrue(DNSMessage.isSinkhole("146.112.61.108"))
        XCTAssertTrue(DNSMessage.isSinkhole("::ffff:146.112.61.108"))
        XCTAssertEqual(
            ProtectionCheck.systemBlocks(lookup: .addresses(["146.112.61.108", "::ffff:146.112.61.108"])),
            true
        )
    }

    func testUnfilteredProvidersDoNotTreatARealAddressAsBlocked() {
        for resolver in ResolverCatalog.all where !resolver.filtering {
            XCTAssertFalse(resolver.filtering)
            XCTAssertEqual(ProtectionCheck.systemBlocks(lookup: .addresses(["104.20.23.154"])), false)
        }
    }

    private enum BlockSignature {
        case nxdomain
        case sinkhole([String])
    }

    private func assertBlocked(_ signature: BlockSignature, provider: String) {
        switch signature {
        case .nxdomain:
            XCTAssertEqual(ProtectionCheck.systemBlocks(lookup: .missing), true, provider)
        case .sinkhole(let addresses):
            for address in addresses {
                XCTAssertTrue(DNSMessage.isSinkhole(address), "\(provider) \(address)")
            }
            XCTAssertEqual(ProtectionCheck.systemBlocks(lookup: .addresses(addresses)), true, provider)
        }
    }
}
