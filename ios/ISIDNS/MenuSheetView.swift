import SafariServices
import SwiftUI
import UIKit

struct MenuSheetView: View {
    @ObservedObject var controller: DNSSettingsController
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(String(localized: "menu_title"))
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(BrandTheme.text(colorScheme))
                Spacer()
                Button(String(localized: "action_close")) { dismiss() }
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(BrandTheme.cyan)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                    .buttonStyle(BrandPressStyle())
            }
            .padding(.top, 24)
            .padding(.bottom, 18)

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    menuRow(String(localized: "menu_how")) {
                        controller.closeMenu(then: .howToInstall)
                    }
                    menuRow(String(localized: "menu_widget")) {
                        controller.closeMenu(then: .widgetGuide)
                    }
                    menuRow(String(localized: "menu_check_link")) {
                        controller.closeMenu(then: .linkCheck)
                    }
                    privateRelayRow
                    menuRow(String(localized: "menu_about"), detail: "isidns.p3n4.com") {
                        controller.closeMenu(then: .safari(AppLinks.site))
                    }
                    menuRow(String(localized: "menu_creator"), detail: AppLinks.creatorName) {
                        controller.closeMenu(then: .safari(AppLinks.creator))
                    }
                    menuRow(String(localized: "menu_privacy"), detail: String(localized: "menu_privacy_detail")) {
                        controller.closeMenu(then: .safari(AppLinks.privacy))
                    }
                    menuRow(String(localized: "menu_extension")) {
                        controller.closeMenu(then: .safari(AppLinks.site))
                    }
                    menuRow(String(localized: "menu_share")) {
                        controller.closeMenu(then: .share)
                    }
                    menuRow(String(localized: "menu_contact"), detail: "jesus@p3n4.com") {
                        controller.closeMenu(then: .contact)
                    }

                    Text(versionText)
                        .font(.system(size: 13, weight: .medium, design: .monospaced))
                        .foregroundStyle(BrandTheme.muted(colorScheme))
                        .padding(.top, 22)
                        .padding(.bottom, 28)
                }
            }
        }
        .padding(.horizontal, 28)
        .background(BrandTheme.background(colorScheme).ignoresSafeArea())
    }

    private var privateRelayRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            Toggle(isOn: Binding(
                get: { controller.allowPrivateRelay },
                set: { controller.setAllowPrivateRelay($0) }
            )) {
                Text(String(localized: "menu_private_relay"))
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(BrandTheme.text(colorScheme))
            }
            .tint(BrandTheme.cyan)
            Text(String(localized: "menu_private_relay_detail"))
                .font(.system(size: 13))
                .foregroundStyle(BrandTheme.muted(colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 14)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(BrandTheme.line)
                .frame(height: 1)
        }
    }

    private func menuRow(_ title: String, detail: String? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(BrandTheme.text(colorScheme))
                if let detail {
                    Text(detail)
                        .font(.system(size: 13, weight: .medium, design: .monospaced))
                        .foregroundStyle(BrandTheme.cyan)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(BrandTheme.line)
                    .frame(height: 1)
            }
        }
        .buttonStyle(BrandPressStyle())
    }

    private var versionText: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? ""
        return String(localized: "menu_version") + " " + version + " (" + build + ")"
    }
}

struct SafariView: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }
    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct LinkCheckCard: View {
    @ObservedObject var controller: DNSSettingsController
    @Environment(\.colorScheme) private var colorScheme
    @State private var input = ""
    @State private var resultKey: String?
    @State private var checking = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(String(localized: "menu_check_link"))
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(BrandTheme.text(colorScheme))
            HStack(spacing: 8) {
                TextField(String(localized: "link_placeholder"), text: $input)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.URL)
                    .submitLabel(.go)
                    .font(.system(size: 14))
                    .onSubmit {
                        Task { await run() }
                    }
                Button(String(localized: "action_paste")) {
                    pasteAndCheck()
                }
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(BrandTheme.cyan)
                .contentShape(Rectangle())
                .buttonStyle(BrandPressStyle())
                Button {
                    Task { await run() }
                } label: {
                    Text(checking ? String(localized: "action_checking") : String(localized: "action_check"))
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(BrandTheme.cyan)
                        .contentShape(Rectangle())
                }
                .buttonStyle(BrandPressStyle())
                .disabled(checking || input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            if let resultKey {
                Text(String(localized: String.LocalizationValue(resultKey)))
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(resultColor)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .overlay(Rectangle().stroke(BrandTheme.line, lineWidth: 1))
    }

    private var resultColor: Color {
        switch resultKey {
        case "share_blocked":
            return BrandTheme.green
        case "share_not_blocked":
            return BrandTheme.coral
        default:
            return BrandTheme.muted(colorScheme)
        }
    }

    private func pasteAndCheck() {
        if let pasted = UIPasteboard.general.string, !pasted.isEmpty {
            input = pasted
            Task { await run() }
        }
    }

    private func run() async {
        checking = true
        defer { checking = false }
        guard let host = DomainParser.hostname(from: input) else {
            resultKey = "share_unknown"
            return
        }
        let verdict = await DoHClient().checkLink(hostname: host, resolver: controller.resolver)
        switch verdict {
        case .blocked: resultKey = "share_blocked"
        case .notBlocked: resultKey = "share_not_blocked"
        case .nonexistent, .failed: resultKey = "share_unknown"
        }
    }
}

struct LinkCheckView: View {
    @ObservedObject var controller: DNSSettingsController
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    @State private var input = ""
    @State private var resultKey: String?
    @State private var checking = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(String(localized: "menu_check_link"))
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(BrandTheme.text(colorScheme))
                .padding(.top, 24)
            HStack(spacing: 8) {
                TextField(String(localized: "link_placeholder"), text: $input)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.URL)
                    .submitLabel(.go)
                    .onSubmit {
                        Task { await run() }
                    }
                Button(String(localized: "action_paste")) {
                    if let pasted = UIPasteboard.general.string, !pasted.isEmpty {
                        input = pasted
                        Task { await run() }
                    }
                }
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(BrandTheme.cyan)
                .contentShape(Rectangle())
                .buttonStyle(BrandPressStyle())
            }
            .padding(12)
            .overlay(Rectangle().stroke(BrandTheme.line, lineWidth: 1))
            if let resultKey {
                Text(String(localized: String.LocalizationValue(resultKey)))
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(resultKey == "share_blocked" ? BrandTheme.green : BrandTheme.text(colorScheme))
            }
            Spacer()
            BrandPrimaryButton(title: checking ? String(localized: "action_checking") : String(localized: "action_check"), enabled: !checking) {
                Task { await run() }
            }
            Button(String(localized: "action_close")) { dismiss() }
                .frame(maxWidth: .infinity)
                .foregroundStyle(BrandTheme.cyan)
                .padding(.bottom, 20)
        }
        .padding(.horizontal, 28)
        .background(BrandTheme.background(colorScheme))
    }

    private func run() async {
        checking = true
        defer { checking = false }
        guard let host = DomainParser.hostname(from: input) else {
            resultKey = "share_unknown"
            return
        }
        let verdict = await DoHClient().checkLink(hostname: host, resolver: controller.resolver)
        switch verdict {
        case .blocked: resultKey = "share_blocked"
        case .notBlocked: resultKey = "share_not_blocked"
        case .nonexistent, .failed: resultKey = "share_unknown"
        }
    }
}
