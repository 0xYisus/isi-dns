import AppIntents
import Foundation

enum ProtectionToggle {
    static func apply(_ on: Bool) async {
        DNSLog.logger.info("Widget toggle requested on=\(on, privacy: .public)")
        do {
            try await DNSProfileActions.setProtectionActive(on)
            let status = await DNSProfileActions.readStatus()
            DNSLog.logger.info("Widget toggle loaded=\(status.loaded, privacy: .public) enabled=\(status.settingsEnabled, privacy: .public) paused=\(status.paused, privacy: .public) active=\(status.protectionActive, privacy: .public)")
            guard status.loaded else {
                throw DNSToggleError.loadFailed
            }
            if !on && status.protectionActive {
                throw DNSToggleError.stateMismatch
            }
            if on && status.settingsEnabled && !status.protectionActive {
                throw DNSToggleError.stateMismatch
            }
            ProtectionStore.setToggleFailed(false)
            await DNSProfileActions.publish(checkPassed: false)
            WidgetReloader.reload()
            if on && !status.settingsEnabled {
                ProtectionStore.setPending(.showGuide)
            } else {
                ProtectionStore.clearPending()
            }
        } catch {
            DNSLog.logger.error("Widget toggle failed: \(error.localizedDescription, privacy: .public)")
            ProtectionStore.setToggleFailed(true)
            ProtectionStore.setPending(on ? .enable : .disable)
            WidgetReloader.reload()
        }
    }
}

@available(iOS 17.0, *)
struct TurnProtectionOnIntent: AppIntent {
    static var title: LocalizedStringResource = "Turn ISI DNS on"
    static var description = IntentDescription("Turns ISI DNS on without removing the installed profile.")
    static var openAppWhenRun = false
    static var isDiscoverable = false

    @available(iOS 26.0, *)
    static var supportedModes: IntentModes { .background }

    @available(iOS 27.0, *)
    static var allowedExecutionTargets: IntentExecutionTargets { .main }

    func perform() async throws -> some IntentResult {
        await ProtectionToggle.apply(true)
        return .result()
    }
}

@available(iOS 17.0, *)
struct TurnProtectionOffIntent: AppIntent {
    static var title: LocalizedStringResource = "Turn ISI DNS off"
    static var description = IntentDescription("Turns ISI DNS off without removing the installed profile.")
    static var openAppWhenRun = false
    static var isDiscoverable = false

    @available(iOS 26.0, *)
    static var supportedModes: IntentModes { .background }

    @available(iOS 27.0, *)
    static var allowedExecutionTargets: IntentExecutionTargets { .main }

    func perform() async throws -> some IntentResult {
        await ProtectionToggle.apply(false)
        return .result()
    }
}

@available(iOS 18.0, *)
struct ProtectionValueIntent: SetValueIntent {
    static var title: LocalizedStringResource = "Turn ISI DNS on or off"
    static var description = IntentDescription("Turns ISI DNS on or off without removing the installed profile.")
    static var openAppWhenRun = false
    static var isDiscoverable = false

    @available(iOS 26.0, *)
    static var supportedModes: IntentModes { .background }

    @available(iOS 27.0, *)
    static var allowedExecutionTargets: IntentExecutionTargets { .main }

    @Parameter(title: "On", default: false)
    var value: Bool

    init() {
        value = false
    }

    init(value: Bool) {
        self.value = value
    }

    func perform() async throws -> some IntentResult {
        await ProtectionToggle.apply(value)
        return .result()
    }
}

enum DNSToggleError: LocalizedError {
    case loadFailed
    case stateMismatch

    var errorDescription: String? {
        switch self {
        case .loadFailed:
            return "Could not read DNS settings."
        case .stateMismatch:
            return "DNS settings did not change."
        }
    }
}
