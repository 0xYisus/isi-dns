import NetworkExtension
import UIKit
import XCTest
@testable import ISIDNS

final class ProtectionSnapshotTests: XCTestCase {
    override func tearDown() {
        ProtectionStore.save(.empty)
        ProtectionStore.clearPending()
        PrivateRelaySettings.setAllowed(false)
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

    func testPrivateRelayDefaultsOffAndPersistsInTheAppGroup() {
        PrivateRelaySettings.setAllowed(false)
        XCTAssertFalse(PrivateRelaySettings.isAllowed())
        PrivateRelaySettings.setAllowed(true)
        XCTAssertTrue(PrivateRelaySettings.isAllowed())
        XCTAssertTrue(AppGroup.defaults.bool(forKey: PrivateRelaySettings.key))
    }

    func testPrivateRelayOffUsesOnlyTheConnectRuleWhenActive() {
        let rules = DNSOnDemandRules.make(active: true, allowPrivateRelay: false)
        XCTAssertEqual(rules.count, 1)
        XCTAssertTrue(rules[0] is NEOnDemandRuleConnect)
        XCTAssertEqual(rules[0].interfaceTypeMatch, .any)
        XCTAssertFalse(rules.contains { $0 is NEOnDemandRuleEvaluateConnection })
    }

    func testPrivateRelayOnPutsNeverConnectBeforeTheConnectRule() {
        let rules = DNSOnDemandRules.make(active: true, allowPrivateRelay: true)
        XCTAssertEqual(rules.count, 2)
        let evaluate = rules[0] as? NEOnDemandRuleEvaluateConnection
        XCTAssertNotNil(evaluate)
        XCTAssertEqual(evaluate?.connectionRules?.count, 1)
        XCTAssertEqual(evaluate?.connectionRules?.first?.matchDomains, PrivateRelaySettings.matchDomains)
        XCTAssertEqual(evaluate?.connectionRules?.first?.action, .neverConnect)
        XCTAssertTrue(rules[1] is NEOnDemandRuleConnect)
        XCTAssertEqual(rules[1].interfaceTypeMatch, .any)
    }

    func testPausedRulesStayDisconnectedWhenPrivateRelayIsOnOrOff() {
        for allow in [false, true] {
            let rules = DNSOnDemandRules.make(active: false, allowPrivateRelay: allow)
            XCTAssertEqual(rules.count, 1)
            XCTAssertTrue(rules[0] is NEOnDemandRuleDisconnect)
            XCTAssertEqual(rules[0].interfaceTypeMatch, .any)
            XCTAssertFalse(rules.contains { $0 is NEOnDemandRuleConnect })
            XCTAssertFalse(rules.contains { $0 is NEOnDemandRuleEvaluateConnection })

            let manager = NEDNSSettingsManager.shared()
            manager.onDemandRules = rules
            XCTAssertTrue(DNSProfileActions.isPaused(manager))
        }
    }

    func testDisconnectRulePausesProtectionWithoutClearingTheProfile() {
        let manager = NEDNSSettingsManager.shared()
        let disconnect = NEOnDemandRuleDisconnect()
        disconnect.interfaceTypeMatch = .any
        manager.onDemandRules = [disconnect]
        XCTAssertTrue(DNSProfileActions.isPaused(manager))

        let connect = NEOnDemandRuleConnect()
        connect.interfaceTypeMatch = .any
        manager.onDemandRules = [connect]
        XCTAssertFalse(DNSProfileActions.isPaused(manager))

        manager.onDemandRules = []
        XCTAssertFalse(DNSProfileActions.isPaused(manager))
    }

    func testPausedStateStillAllowsProviderChoiceAndVerify() {
        let controls = ProtectionControls(
            configurationSaved: true,
            settingsEnabled: true,
            paused: true,
            saveFailed: false
        )
        XCTAssertFalse(controls.protectionActive)
        XCTAssertTrue(controls.canChooseProvider)
        XCTAssertTrue(controls.canVerify)
        XCTAssertTrue(controls.choosingProviderTurnsProtectionOn)
        XCTAssertTrue(controls.verifyExplainsPause)
        XCTAssertTrue(controls.primaryTurnsProtectionOn)
    }

    func testOnAndMissingStatesStillAllowProviderChoiceAndVerify() {
        let on = ProtectionControls(configurationSaved: true, settingsEnabled: true, paused: false, saveFailed: false)
        XCTAssertTrue(on.protectionActive)
        XCTAssertTrue(on.canChooseProvider)
        XCTAssertTrue(on.canVerify)
        XCTAssertFalse(on.verifyExplainsPause)

        let missing = ProtectionControls(configurationSaved: false, settingsEnabled: false, paused: false, saveFailed: true)
        XCTAssertFalse(missing.protectionActive)
        XCTAssertTrue(missing.canChooseProvider)
        XCTAssertTrue(missing.canVerify)
        XCTAssertFalse(missing.choosingProviderTurnsProtectionOn)
    }

    func testSetupGuideExpiresAfterTenMinutes() {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertFalse(SetupGuideActivity.isExpired(startedAt: start, now: start.addingTimeInterval(9 * 60)))
        XCTAssertTrue(SetupGuideActivity.isExpired(startedAt: start, now: start.addingTimeInterval(10 * 60)))
    }
}
