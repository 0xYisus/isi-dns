import AppIntents
import SwiftUI
import WidgetKit

struct ProtectionEntry: TimelineEntry {
    let date: Date
    let snapshot: ProtectionSnapshot
}

struct ProtectionProvider: TimelineProvider {
    func placeholder(in context: Context) -> ProtectionEntry {
        ProtectionEntry(date: Date(), snapshot: .empty)
    }

    func getSnapshot(in context: Context, completion: @escaping (ProtectionEntry) -> Void) {
        Task {
            completion(ProtectionEntry(date: Date(), snapshot: await currentSnapshot()))
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ProtectionEntry>) -> Void) {
        Task {
            let snapshot = await currentSnapshot()
            let refresh: TimeInterval = SetupGuideActivity.isActive ? 60 : 15 * 60
            let next = Date().addingTimeInterval(refresh)
            completion(Timeline(entries: [ProtectionEntry(date: Date(), snapshot: snapshot)], policy: .after(next)))
        }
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
        .supportedFamilies([.systemSmall, .accessoryCircular, .accessoryRectangular])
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
            default:
                small
            }
        }
        .widgetURL(AppLinks.widgetAction)
    }

    private var small: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("ISI DNS")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(BrandTheme.cyan)
                Spacer()
                Circle()
                    .fill(statusColor)
                    .frame(width: 10, height: 10)
            }
            Spacer(minLength: 0)
            Text(statusText)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(statusColor)
                .minimumScaleFactor(0.7)
            Text(providerName)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(BrandTheme.text(colorScheme))
                .lineLimit(1)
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

    @available(iOS 17.0, *)
    private var toggleButton: some View {
        Button(intent: SetProtectionIntent(value: !entry.snapshot.isEnabled)) {
            Text(entry.snapshot.isEnabled ? String(localized: "widget_turn_off") : String(localized: "widget_turn_on"))
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(BrandTheme.cyanInk)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .background(entry.snapshot.isEnabled ? BrandTheme.coral : BrandTheme.cyan)
        }
        .buttonStyle(.plain)
    }

    private var statusText: String {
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
