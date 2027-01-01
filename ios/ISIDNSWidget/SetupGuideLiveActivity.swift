import ActivityKit
import SwiftUI
import WidgetKit

@available(iOS 16.2, *)
struct SetupGuideLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: SetupGuideAttributes.self) { _ in
            SetupGuideLockScreenView()
                .activityBackgroundTint(BrandTheme.bgDark)
                .activitySystemActionForegroundColor(BrandTheme.cyan)
        } dynamicIsland: { _ in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "shield")
                        .foregroundStyle(BrandTheme.cyan)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(String(localized: "live_guide_short"))
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(BrandTheme.cyan)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    SetupGuidePathView(compact: true)
                }
            } compactLeading: {
                Image(systemName: "shield")
                    .foregroundStyle(BrandTheme.cyan)
            } compactTrailing: {
                Text(String(localized: "live_guide_short"))
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(BrandTheme.cyan)
            } minimal: {
                Image(systemName: "shield")
                    .foregroundStyle(BrandTheme.cyan)
            }
            .keylineTint(BrandTheme.cyan)
        }
    }
}

@available(iOS 16.2, *)
private struct SetupGuideLockScreenView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("ISI DNS")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(BrandTheme.cyan)
                Spacer()
                Text(String(localized: "live_guide_title"))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(BrandTheme.mutedDark)
            }
            SetupGuidePathView(compact: false)
        }
        .padding(14)
    }
}

@available(iOS 16.2, *)
private struct SetupGuidePathView: View {
    var compact: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 4 : 6) {
            pathRow(icon: "gearshape", key: "live_guide_general")
            pathRow(icon: "lock.shield", key: "live_guide_vpn")
            pathRow(icon: "network", key: "live_guide_dns")
            pathRow(icon: "checkmark.shield", key: "live_guide_select")
        }
    }

    private func pathRow(icon: String, key: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: compact ? 11 : 12, weight: .semibold))
                .foregroundStyle(BrandTheme.cyan)
                .frame(width: 16)
            Text(String(localized: String.LocalizationValue(key)))
                .font(.system(size: compact ? 12 : 14, weight: .medium))
                .foregroundStyle(BrandTheme.textDark)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
    }
}
