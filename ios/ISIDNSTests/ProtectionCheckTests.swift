import XCTest
@testable import ISIDNS

final class ProtectionCheckTests: XCTestCase {
    func testSystemBlocksTreatsMissingAndSinkholeAsBlocked() {
        XCTAssertEqual(ProtectionCheck.systemBlocks(lookup: .missing), true)
        XCTAssertEqual(ProtectionCheck.systemBlocks(lookup: .addresses(["0.0.0.0"])), true)
        XCTAssertEqual(ProtectionCheck.systemBlocks(lookup: .addresses(["1.2.3.4"])), false)
        XCTAssertNil(ProtectionCheck.systemBlocks(lookup: .timedOut))
    }

    func testSummaryPassesOnlyWhenEveryRowPassed() {
        var summary = CheckSummary.pending()
        XCTAssertFalse(summary.allPassed)
        for index in summary.rows.indices {
            summary.rows[index].state = .passed
        }
        summary.finished = true
        XCTAssertTrue(summary.allPassed)
        XCTAssertNil(summary.fix)
    }

    func testFailedEnableRowAsksToOpenSettings() {
        var summary = CheckSummary.pending()
        summary.rows[0].state = .passed
        summary.rows[1].state = .failed
        summary.finished = true
        XCTAssertEqual(summary.firstFailure, .profileEnabled)
        XCTAssertEqual(summary.fix, .openSettings)
        XCTAssertEqual(summary.fixMessageKey, "check_fix_enable")
    }

    func testEveryResolverHasABenefit() {
        for resolver in ResolverCatalog.all {
            XCTAssertFalse(resolver.benefitKey.isEmpty)
        }
    }
}
