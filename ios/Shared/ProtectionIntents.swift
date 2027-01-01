import AppIntents
import Foundation

@available(iOS 17.0, *)
struct SetProtectionIntent: SetValueIntent {
    static var title: LocalizedStringResource = "Turn ISI DNS on or off"
    static var description = IntentDescription("Turns ISI DNS on or off without removing the installed profile.")
    static var openAppWhenRun = false

    @available(iOS 26.0, *)
    static var supportedModes: IntentModes { .background }

    @Parameter(title: "On")
    var value: Bool

    init() {
        value = false
    }

    init(value: Bool) {
        self.value = value
    }

    func perform() async throws -> some IntentResult {
        do {
            try await DNSProfileActions.setProtectionActive(value)
            let status = await DNSProfileActions.readStatus()
            await DNSProfileActions.publish(checkPassed: false)
            WidgetReloader.reload()
            if value && status.loaded && !status.settingsEnabled {
                ProtectionStore.setPending(.showGuide)
            } else {
                ProtectionStore.clearPending()
            }
        } catch {
            ProtectionStore.setPending(value ? .enable : .disable)
        }
        return .result()
    }
}
