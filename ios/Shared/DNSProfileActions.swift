import Foundation
import NetworkExtension

struct DNSProfileStatus {
    var loaded: Bool
    var saved: Bool
    var settingsEnabled: Bool
    var paused: Bool
    var matchesSelection: Bool

    var protectionActive: Bool {
        settingsEnabled && !paused
    }
}

enum DNSProfileActions {
    static func readStatus() async -> DNSProfileStatus {
        let manager = NEDNSSettingsManager.shared()
        do {
            try await loadThrowing(manager)
            return DNSProfileStatus(
                loaded: true,
                saved: manager.dnsSettings != nil,
                settingsEnabled: manager.isEnabled,
                paused: isPaused(manager),
                matchesSelection: installedProfileMatchesSelection(manager)
            )
        } catch {
            DNSLog.logger.error("Load DNS settings failed: \(error.localizedDescription, privacy: .public)")
            return DNSProfileStatus(loaded: false, saved: false, settingsEnabled: false, paused: false, matchesSelection: false)
        }
    }

    /// Updates the existing DNS configuration in place. Never clears dnsSettings,
    /// so iOS does not ask the user to select ISI DNS again.
    static func saveSelectedProfile(active: Bool) async throws {
        let manager = NEDNSSettingsManager.shared()
        let resolver = ResolverCatalog.selected()
        try await loadThrowing(manager)
        let settings = NEDNSOverHTTPSSettings(servers: resolver.servers)
        settings.serverURL = resolver.dohURL
        manager.localizedDescription = "ISI DNS"
        manager.dnsSettings = settings
        manager.onDemandRules = DNSOnDemandRules.make(
            active: active,
            allowPrivateRelay: PrivateRelaySettings.isAllowed()
        )
        try await saveThrowing(manager)
        try await loadThrowing(manager)
    }

    static func setProtectionActive(_ active: Bool) async throws {
        let manager = NEDNSSettingsManager.shared()
        try await loadThrowing(manager)
        if manager.dnsSettings == nil {
            try await saveSelectedProfile(active: active)
            return
        }
        if !installedProfileMatchesSelection(manager) {
            try await saveSelectedProfile(active: active)
            return
        }
        manager.onDemandRules = DNSOnDemandRules.make(
            active: active,
            allowPrivateRelay: PrivateRelaySettings.isAllowed()
        )
        try await saveThrowing(manager)
        try await loadThrowing(manager)
    }

    /// Rewrites on demand rules in place so Private Relay can be turned on or off
    /// without removing the profile or asking the user to select ISI DNS again.
    static func applyPrivateRelaySetting() async throws {
        let manager = NEDNSSettingsManager.shared()
        try await loadThrowing(manager)
        guard manager.dnsSettings != nil else { return }
        manager.onDemandRules = DNSOnDemandRules.make(
            active: !isPaused(manager),
            allowPrivateRelay: PrivateRelaySettings.isAllowed()
        )
        try await saveThrowing(manager)
        try await loadThrowing(manager)
    }

    static func publish(checkPassed: Bool) async {
        let status = await readStatus()
        guard status.loaded else { return }
        let resolver = ResolverCatalog.selected()
        ProtectionStore.save(
            ProtectionSnapshot(
                isEnabled: status.protectionActive,
                configurationSaved: status.saved,
                checkPassed: checkPassed && status.protectionActive,
                resolverNameKey: resolver.nameKey,
                updatedAt: Date()
            )
        )
    }

    static func isPaused(_ manager: NEDNSSettingsManager) -> Bool {
        guard let rules = manager.onDemandRules else { return false }
        return rules.contains { rule in
            rule is NEOnDemandRuleDisconnect && rule.interfaceTypeMatch == .any
        }
    }

    private static func installedProfileMatchesSelection(_ manager: NEDNSSettingsManager) -> Bool {
        guard let settings = manager.dnsSettings as? NEDNSOverHTTPSSettings else { return false }
        return settings.serverURL == ResolverCatalog.selected().dohURL
    }

    private static func loadThrowing(_ manager: NEDNSSettingsManager) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            manager.loadFromPreferences { error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            }
        }
    }

    private static func saveThrowing(_ manager: NEDNSSettingsManager) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            manager.saveToPreferences { error in
                if let error {
                    DNSLog.logger.error("Save DNS settings failed: \(error.localizedDescription, privacy: .public)")
                    continuation.resume(throwing: error)
                } else {
                    DNSLog.logger.info("Save DNS settings succeeded")
                    continuation.resume()
                }
            }
        }
    }
}
