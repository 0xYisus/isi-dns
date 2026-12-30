import SwiftUI

struct ContentView: View {
    @StateObject private var controller = DNSSettingsController()
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        VStack(spacing: 0) {
            Text("ISI DNS")
                .font(.title2.weight(.semibold))
                .padding(.top, 36)

            Spacer()

            Text(statusText)
                .font(.system(size: 40, weight: .semibold))
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.7)

            if let hint = hintText {
                Text(hint)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.top, 14)
                    .padding(.horizontal, 12)
            }

            Spacer()

            Button {
                Task { await controller.performPrimaryAction() }
            } label: {
                Text(buttonTitle)
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
            }
            .buttonStyle(.borderedProminent)
            .disabled(controller.isBusy)

            Menu {
                ForEach(ResolverCatalog.all) { resolver in
                    Button(LocalizedStringKey(resolver.nameKey)) {
                        Task { await controller.select(resolver) }
                    }
                }
            } label: {
                Text(LocalizedStringKey(controller.resolver.nameKey))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 22)
            .padding(.bottom, 36)
            .disabled(controller.isBusy)
        }
        .padding(.horizontal, 28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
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
