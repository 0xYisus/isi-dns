import SwiftUI

struct ContentView: View {
    @StateObject private var controller = DNSSettingsController()
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                BrandMark(tone: .off, size: 26)
                Text("ISI DNS")
                    .font(.system(size: 18, weight: .bold))
                    .tracking(0.7)
                    .foregroundStyle(BrandTheme.text(colorScheme))
            }
            .padding(.top, 28)

            Spacer()

            BrandMark(tone: controller.protection == .protected ? .on : .off, size: 148)
                .padding(.bottom, 22)

            Text(statusText)
                .font(.system(size: 34, weight: .bold))
                .tracking(-0.6)
                .foregroundStyle(statusColor)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.7)

            if let hint = hintText {
                Text(hint)
                    .font(.system(size: 13))
                    .foregroundStyle(BrandTheme.muted(colorScheme))
                    .multilineTextAlignment(.center)
                    .padding(.top, 12)
                    .padding(.horizontal, 8)
            }

            Spacer()

            BrandPrimaryButton(title: buttonTitle, enabled: !controller.isBusy) {
                Task { await controller.performPrimaryAction() }
            }

            Menu {
                ForEach(ResolverCatalog.all) { resolver in
                    Button(LocalizedStringKey(resolver.nameKey)) {
                        Task { await controller.select(resolver) }
                    }
                }
            } label: {
                Text(LocalizedStringKey(controller.resolver.nameKey))
                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                    .tracking(1.2)
                    .foregroundStyle(BrandTheme.cyan)
            }
            .padding(.top, 18)
            .padding(.bottom, 32)
            .disabled(controller.isBusy)
        }
        .padding(.horizontal, 28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(BrandTheme.background(colorScheme))
        .task {
            await controller.refresh()
        }
        .onChange(of: scenePhase) { phase in
            if phase == .active {
                Task { await controller.refresh() }
            }
        }
    }

    private var statusText: String {
        switch controller.protection {
        case .protected:
            return String(localized: "status_protected")
        case .notProtected:
            return String(localized: "status_not_protected")
        }
    }

    private var statusColor: Color {
        controller.protection == .protected ? BrandTheme.green : BrandTheme.text(colorScheme)
    }

    private var buttonTitle: String {
        if controller.primaryActionIsCheck {
            return String(localized: "action_check")
        }
        return String(localized: "action_turn_on")
    }

    private var hintText: String? {
        switch controller.hint {
        case .none:
            return nil
        case .enableInSettings:
            return String(localized: "hint_enable_dns")
        case .noConnection:
            return String(localized: "hint_no_connection")
        case .saveFailed:
            return String(localized: "hint_save_failed")
        }
    }
}
