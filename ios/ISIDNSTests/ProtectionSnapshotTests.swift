import XCTest
@testable import ISIDNS

final class ProtectionSnapshotTests: XCTestCase {
    override func tearDown() {
        ProtectionStore.save(.empty)
        ProtectionStore.clearPending()
        super.tearDown()
    }

    func testProtectedOnlyWhenEnabledAndChecked() {
        var snapshot = ProtectionSnapshot.empty
        snapshot.isEnabled = true
        snapshot.checkPassed = false
        XCTAssertFalse(snapshot.showsProtected)

        snapshot.checkPassed = true
        XCTAssertTrue(snapshot.showsProtected)

        snapshot.isEnabled = false
        XCTAssertFalse(snapshot.showsProtected)
    }

    func testStoreRoundTripKeepsProviderAndStatus() {
        let snapshot = ProtectionSnapshot(
            isEnabled: true,
            configurationSaved: true,
            checkPassed: true,
            resolverNameKey: "resolver_dns4eu",
            updatedAt: Date(timeIntervalSince1970: 1_800_000_000)
        )
        ProtectionStore.save(snapshot)
        let loaded = ProtectionStore.load()
        XCTAssertEqual(loaded.isEnabled, true)
        XCTAssertEqual(loaded.configurationSaved, true)
        XCTAssertEqual(loaded.checkPassed, true)
        XCTAssertEqual(loaded.resolverNameKey, "resolver_dns4eu")
        XCTAssertTrue(loaded.showsProtected)
    }

    func testDisabledSnapshotNeverStaysProtected() {
        ProtectionStore.save(
            ProtectionSnapshot(
                isEnabled: false,
                configurationSaved: true,
                checkPassed: true,
                resolverNameKey: "resolver_quad9",
                updatedAt: Date()
            )
        )
        XCTAssertFalse(ProtectionStore.load().showsProtected)
        XCTAssertFalse(ProtectionStore.load().checkPassed)
    }

    func testPendingActionRoundTrip() {
        ProtectionStore.setPending(.showGuide)
        XCTAssertEqual(ProtectionStore.pendingAction(), .showGuide)
        ProtectionStore.clearPending()
        XCTAssertEqual(ProtectionStore.pendingAction(), .none)
    }

    func testWidgetActionURL() {
        XCTAssertEqual(AppLinks.widgetAction.scheme, "isidns")
        XCTAssertEqual(AppLinks.widgetAction.host, "widget")
    }
}
