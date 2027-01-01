import AppIntents
import SwiftUI
import WidgetKit

struct ProtectionEntry: TimelineEntry {
    let date: Date
    let snapshot: ProtectionSnapshot
    let toggleFailed: Bool
}

struct ProtectionProvider: TimelineProvider {
    func placeholder(in context: Context) -> ProtectionEntry {
        ProtectionEntry(date: Date(), snapshot: .empty, toggleFailed: false)
    }

    func getSnapshot(in context: Context, completion: @escaping (ProtectionEntry) -> Void) {
        Task {
            completion(await currentEntry())
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ProtectionEntry>) -> Void) {
        Task {
            let entry = await currentEntry()
            let refresh: TimeInterval = SetupGuideActivity.isActive ? 60 : 15 * 60
            let next = Date().addingTimeInterval(refresh)
            completion(Timeline(entries: [entry], policy: .after(next)))
        }
    }

    private func currentEntry() async -> ProtectionEntry {
        ProtectionEntry(date: Date(), snapshot: await currentSnapshot(), toggleFailed: ProtectionStore.toggleFailed())
    }

    private func currentSnapshot() async -> ProtectionSnapshot {
        var snapshot = ProtectionStore.load()
        let status = await DNSProfileActions.readStatus()
        if status.loaded && (status.protectionActive != snapshot.isEnabled || status.saved != snapshot.configurationSaved) {
            snapshot.isEnabled = status.protectionActive
            snapshot.configurationSaved = status.saved
            if !status.protectionActive {
                snapshot.checkPassed = false
            }
            snapshot.resolverNameKey = ResolverCatalog.selected().nameKey
            snapshot.updatedAt = Date()
            ProtectionStore.save(snapshot)
        }
        if !snapshot.isEnabled {
            snapshot.checkPassed = false
        }
        if status.loaded {
            await SetupGuideActivity.reconcile(dnsEnabled: status.settingsEnabled)
        } else {
            DNSLog.logger.error("Widget could not read DNS settings")
            await SetupGuideActivity.reconcile(dnsEnabled: false)
        }
        return snapshot
    }
}

struct ProtectionWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: ProtectionStore.widgetKind, provider: ProtectionProvider()) { entry in
            ProtectionWidgetView(entry: entry)
        }
        .configurationDisplayName(Text("widget_name"))
        .description(Text("widget_description"))
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .systemLarge,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline,
        ])
    }
}

struct ProtectionWidgetView: View {
    var entry: ProtectionEntry
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Group {
            switch family {
            case .accessoryCircular:
                circular
            case .accessoryRectangular:
                rectangular
            case .accessoryInline:
                inline
            case .systemMedium, .systemLarge:
                wide
            default:
                minimal
            }
        }
        .widgetURL(AppLinks.widgetAction)
    }

    private var minimal: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .stroke(statusColor, lineWidth: 3)
                    .frame(width: 54, height: 54)
                Image(systemName: entry.snapshot.showsProtected ? "checkmark.shield.fill" : "shield")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(statusColor)
            }
            if entry.toggleFailed {
                Text(String(localized: "widget_toggle_failed"))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(BrandTheme.coral)
                    .multilineTextAlignment(.center)
            }
            if #available(iOS 17.0, *) {
                toggleButton
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .widgetBackground(BrandTheme.background(colorScheme))
    }

    private var wide: some View {
        VStack(alignment: .leading, spacing: family == .systemLarge ? 14 : 8) {
            HStack {
                Text("ISI DNS")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(BrandTheme.cyan)
                Spacer()
                Circle()
                    .fill(statusColor)
                    .frame(width: 10, height: 10)
            }
            Text(statusText)
                .font(.system(size: family == .systemLarge ? 28 : 22, weight: .bold))
                .foregroundStyle(statusColor)
            Text(providerName)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(BrandTheme.text(colorScheme))
            Text(lastCheckText)
                .font(.system(size: 13))
                .foregroundStyle(BrandTheme.muted(colorScheme))
            Spacer(minLength: 0)
            if #available(iOS 17.0, *) {
                toggleButton
            }
        }
        .padding(2)
        .widgetBackground(BrandTheme.background(colorScheme))
    }

    private var circular: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 2) {
                Text(entry.snapshot.showsProtected ? "OK" : "OFF")
                    .font(.system(size: 16, weight: .bold, design: .monospaced))
                Text(shortStatus)
                    .font(.system(size: 9, weight: .medium))
                    .minimumScaleFactor(0.6)
            }
        }
    }

    private var rectangular: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("ISI DNS")
                .font(.system(size: 12, weight: .bold))
            Text(statusText)
                .font(.system(size: 15, weight: .bold))
            Text(providerName)
                .font(.system(size: 12))
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var inline: some View {
        Text("ISI DNS \(shortStatus)")
    }

    @available(iOS 17.0, *)
    private var toggleButton: some View {
        Group {
            if entry.snapshot.isEnabled {
                Button(intent: TurnProtectionOffIntent()) {
                    toggleLabel(on: true)
                }
            } else {
                Button(intent: TurnProtectionOnIntent()) {
                    toggleLabel(on: false)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func toggleLabel(on: Bool) -> some View {
        Text(on ? String(localized: "widget_turn_off") : String(localized: "widget_turn_on"))
            .font(.system(size: 13, weight: .bold))
            .foregroundStyle(BrandTheme.cyanInk)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .background(on ? BrandTheme.coral : BrandTheme.cyan)
    }

    private var statusText: String {
        if entry.toggleFailed {
            return String(localized: "widget_toggle_failed")
        }
        if entry.snapshot.showsProtected {
            return String(localized: "status_protected")
        }
        if entry.snapshot.isEnabled {
            return String(localized: "widget_check_needed")
        }
        return String(localized: "status_not_protected")
    }

    private var shortStatus: String {
        entry.snapshot.showsProtected ? String(localized: "widget_on") : String(localized: "widget_off")
    }

    private var statusColor: Color {
        entry.snapshot.showsProtected ? BrandTheme.green : BrandTheme.coral
    }

    private var providerName: String {
        String(localized: String.LocalizationValue(entry.snapshot.resolverNameKey))
    }

    private var lastCheckText: String {
        if entry.snapshot.updatedAt.timeIntervalSince1970 <= 0 {
            return String(localized: "widget_not_checked")
        }
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.dateStyle = .none
        return String(localized: "widget_last_check") + " " + formatter.string(from: entry.snapshot.updatedAt)
    }
}

private extension View {
    @ViewBuilder
    func widgetBackground(_ color: Color) -> some View {
        if #available(iOS 17.0, *) {
            containerBackground(for: .widget) { color }
        } else {
            background(color)
        }
    }
}
