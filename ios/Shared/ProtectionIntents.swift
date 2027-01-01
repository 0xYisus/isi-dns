import AppIntents
import Foundation

@available(iOS 17.0, *)
struct SetProtectionIntent: SetValueIntent {
    static var title: LocalizedStringResource = "Turn ISI DNS on or off"
    static var description = IntentDescription("Turns ISI DNS off, or saves the DNS profile and opens the setup guide when iOS still needs you to enable it.")
    static var openAppWhenRun = true

    @Parameter(title: "On")
    var value: Bool

    init() {
        value = false
    }

    init(value: Bool) {
        self.value = value
    }

    func perform() async throws -> some IntentResult {
        if value {
            await turnOn()
        } else {
            await turnOff()
        }
        return .result()
    }

    private func turnOff() async {
        do {
            try await DNSProfileActions.removeProfile()
            await DNSProfileActions.publish(checkPassed: false)
            WidgetReloader.reload()
            let status = await DNSProfileActions.readStatus()
            if !status.loaded || status.enabled || status.saved {
                ProtectionStore.setPending(.disable)
            } else {
                ProtectionStore.clearPending()
            }
        } catch {
            ProtectionStore.setPending(.disable)
        }
    }

    private func turnOn() async {
        do {
            try await DNSProfileActions.saveSelectedProfile()
            let status = await DNSProfileActions.readStatus()
            await DNSProfileActions.publish(checkPassed: false)
            WidgetReloader.reload()
            if status.loaded && status.enabled {
                ProtectionStore.clearPending()
            } else {
                ProtectionStore.setPending(.showGuide)
            }
        } catch {
            ProtectionStore.setPending(.enable)
        }
    }
}

@available(iOS 17.0, *)
struct OpenProtectionGuideIntent: AppIntent {
    static var title: LocalizedStringResource = "Open ISI DNS setup"
    static var openAppWhenRun = true

    func perform() async throws -> some IntentResult {
        ProtectionStore.setPending(.showGuide)
        return .result()
    }
}
