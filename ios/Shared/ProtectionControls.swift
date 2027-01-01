import Foundation

struct ProtectionControls: Equatable {
    var configurationSaved: Bool
    var settingsEnabled: Bool
    var paused: Bool
    var saveFailed: Bool

    var protectionActive: Bool {
        settingsEnabled && !paused
    }

    var canChooseProvider: Bool { true }

    var canVerify: Bool { true }

    var choosingProviderTurnsProtectionOn: Bool {
        configurationSaved && settingsEnabled && paused
    }

    var verifyExplainsPause: Bool {
        settingsEnabled && paused
    }

    var primaryTurnsProtectionOn: Bool {
        settingsEnabled && paused
    }
}
