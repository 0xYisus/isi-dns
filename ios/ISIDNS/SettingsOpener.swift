import UIKit

/// Private Settings URLs. Keep every candidate here so the App Store build can swap them.
enum SettingsOpener {
    static let candidates = [
        "App-prefs:root=General&path=ManagedConfigurationList",
        "App-prefs:General&path=ManagedConfigurationList",
        "prefs:root=General&path=ManagedConfigurationList",
        "settings-navigation://com.apple.Settings.General/ManagedConfigurationList",
        "App-prefs:root=General&path=VPN",
        "prefs:root=General&path=VPN",
    ]

    @MainActor
    static func openDNSSettings() {
        openNext(candidates)
    }

    @MainActor
    private static func openNext(_ remaining: [String]) {
        guard let next = remaining.first, let url = URL(string: next) else {
            openPublicSettings()
            return
        }
        UIApplication.shared.open(url, options: [:]) { success in
            if !success {
                openNext(Array(remaining.dropFirst()))
            }
        }
    }

    @MainActor
    private static func openPublicSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }
}
