import AppIntents
import SwiftUI
import WidgetKit

@available(iOS 18.0, *)
struct ProtectionControlProvider: ControlValueProvider {
    var previewValue: Bool { false }

    func currentValue() async throws -> Bool {
        let status = await DNSProfileActions.readStatus()
        guard status.loaded else {
            return ProtectionStore.load().isEnabled
        }
        var snapshot = ProtectionStore.load()
        snapshot.isEnabled = status.protectionActive
        snapshot.configurationSaved = status.saved
        if !status.protectionActive {
            snapshot.checkPassed = false
        }
        snapshot.updatedAt = Date()
        ProtectionStore.save(snapshot)
        return status.protectionActive
    }
}

@available(iOS 18.0, *)
struct ProtectionControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: ProtectionStore.controlKind, provider: ProtectionControlProvider()) { isOn in
            ControlWidgetToggle(isOn: isOn, action: ProtectionValueIntent()) {
                Label("ISI DNS", systemImage: isOn ? "checkmark.shield.fill" : "shield")
            } valueLabel: { isOn in
                Text(isOn ? String(localized: "widget_on") : String(localized: "widget_off"))
            }
            .tint(isOn ? BrandTheme.green : BrandTheme.coral)
        }
        .displayName("ISI DNS")
        .description("widget_description")
    }
}
