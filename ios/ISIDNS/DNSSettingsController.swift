import Foundation
import NetworkExtension

enum ProtectionState: Equatable {
    case notProtected
    case protected
}

enum StatusHint: Equatable {
    case none
    case enableInSettings
    case noConnection
    case saveFailed
}

@MainActor
final class DNSSettingsController: ObservableObject {
    @Published var resolver: DNSResolver
    @Published var protection: ProtectionState = .notProtected
    @Published var hint: StatusHint = .none
    @Published var isBusy = false
    @Published var configurationSaved = false
    @Published var isEnabled = false

    private let manager = NEDNSSettingsManager.shared()
    private let doh = DoHClient()

    init() {
        resolver = ResolverCatalog.selected()
    }

    var primaryActionIsCheck: Bool {
        isEnabled
    }

    func refresh() async {
        await loadPreferences()
        if isEnabled {
            await verify()
        } else {
            protection = .notProtected
            hint = configurationSaved ? .enableInSettings : .none
        }
    }

    func performPrimaryAction() async {
        if isEnabled {
            await verify()
        } else {
            await install()
        }
    }

    func select(_ next: DNSResolver) async {
        resolver = next
        ResolverCatalog.saveSelection(next)
        if configurationSaved {
            await install()
        } else {
            await refresh()
        }
    }

    func install() async {
        isBusy = true
        defer { isBusy = false }
        do {
            try await loadPreferencesThrowing()
            let settings = NEDNSOverHTTPSSettings(servers: resolver.servers)
            settings.serverURL = resolver.dohURL
            manager.localizedDescription = "ISI DNS"
            manager.dnsSettings = settings
            manager.onDemandRules = []
            try await savePreferences()
            configurationSaved = true
            await loadPreferences()
            if isEnabled {
                await verify()
            } else {
                protection = .notProtected
                hint = .enableInSettings
            }
        } catch {
            protection = .notProtected
            hint = .saveFailed
        }
    }

    func verify() async {
        isBusy = true
        defer { isBusy = false }
        await loadPreferences()
        guard isEnabled else {
            protection = .notProtected
            hint = configurationSaved ? .enableInSettings : .none
            return
        }

        var canary: String?
        for host in resolver.canaries {
            let result = await doh.resolveWithConfirmation(dohURL: resolver.dohURL, hostname: host)
            if result.error == nil && result.blocked {
                canary = host
                break
            }
        }
        guard let canary else {
            protection = .notProtected
            hint = .none
            return
        }

        let blocked = await Task.detached(priority: .userInitiated) {
            SystemResolver.isBlockedOnSystem(hostname: canary)
        }.value

        switch blocked {
        case .some(true):
            protection = .protected
            hint = .none
        case .some(false):
            protection = .notProtected
            hint = .none
        case .none:
            protection = .notProtected
            hint = .noConnection
        }
    }

    private func loadPreferences() async {
        do {
            try await loadPreferencesThrowing()
            configurationSaved = manager.dnsSettings != nil
            isEnabled = manager.isEnabled
        } catch {
            configurationSaved = manager.dnsSettings != nil
            isEnabled = manager.isEnabled
        }
    }

    private func loadPreferencesThrowing() async throws {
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

    private func savePreferences() async throws {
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
