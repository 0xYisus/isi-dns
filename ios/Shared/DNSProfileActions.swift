import Foundation
import NetworkExtension

enum DNSProfileActions {
    static func readStatus() async -> (loaded: Bool, saved: Bool, enabled: Bool, matchesSelection: Bool) {
        let manager = NEDNSSettingsManager.shared()
        do {
            try await loadThrowing(manager)
            let saved = manager.dnsSettings != nil
            let enabled = manager.isEnabled
            let matches = installedProfileMatchesSelection(manager)
            return (true, saved, enabled, matches)
        } catch {
            return (false, false, false, false)
        }
    }

    static func saveSelectedProfile() async throws {
        let manager = NEDNSSettingsManager.shared()
        let resolver = ResolverCatalog.selected()
        try await loadThrowing(manager)
        if manager.dnsSettings != nil && !installedProfileMatchesSelection(manager) {
            manager.dnsSettings = nil
            try await saveThrowing(manager)
            try await loadThrowing(manager)
        }
        let settings = NEDNSOverHTTPSSettings(servers: resolver.servers)
        settings.serverURL = resolver.dohURL
        manager.localizedDescription = "ISI DNS"
        manager.dnsSettings = settings
        manager.onDemandRules = []
        try await saveThrowing(manager)
        try await loadThrowing(manager)
    }

    static func removeProfile() async throws {
        let manager = NEDNSSettingsManager.shared()
        try await loadThrowing(manager)
        guard manager.dnsSettings != nil else { return }
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            manager.removeFromPreferences { error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            }
        }
        try await loadThrowing(manager)
    }

    static func publish(checkPassed: Bool) async {
        let status = await readStatus()
        guard status.loaded else { return }
        let resolver = ResolverCatalog.selected()
        ProtectionStore.save(
            ProtectionSnapshot(
                isEnabled: status.enabled,
                configurationSaved: status.saved,
                checkPassed: checkPassed && status.enabled,
                resolverNameKey: resolver.nameKey,
                updatedAt: Date()
            )
        )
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
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            }
        }
    }
}
