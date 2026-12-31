import SafariServices
import SwiftUI
import UIKit

struct MenuSheetView: View {
    @ObservedObject var controller: DNSSettingsController
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    @State private var safariURL: URL?
    @State private var shareItems: [Any] = []
    @State private var showShare = false

    var body: some View {
        NavigationStack {
            List {
                Button(String(localized: "menu_how")) {
                    dismiss()
                    controller.showOnboarding = true
                }
                Button(String(localized: "menu_check_link")) {
                    dismiss()
                    controller.showLinkCheck = true
                }
                Button(String(localized: "menu_about")) { safariURL = URL(string: "https://isidns.p3n4.com") }
                Button(String(localized: "menu_creator")) { safariURL = URL(string: "https://jesus.p3n4.com") }
                Button(String(localized: "menu_privacy")) { safariURL = URL(string: "https://isidns.p3n4.com/privacy/") }
                Button(String(localized: "menu_extension")) { safariURL = URL(string: "https://isidns.p3n4.com") }
                Button(String(localized: "menu_share")) {
                    shareItems = [URL(string: "https://isidns.p3n4.com")!]
                    showShare = true
                }
                Button(String(localized: "menu_contact")) {
                    if let url = URL(string: "mailto:jesus@p3n4.com") {
                        UIApplication.shared.open(url)
                    }
                }
                Text(versionText)
                    .foregroundStyle(BrandTheme.muted(colorScheme))
            }
            .scrollContentBackground(.hidden)
            .background(BrandTheme.background(colorScheme))
            .navigationTitle(String(localized: "menu_title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "action_close")) { dismiss() }
                }
            }
        }
        .sheet(isPresented: Binding(get: { safariURL != nil }, set: { if !$0 { safariURL = nil } })) {
            if let safariURL {
                SafariView(url: safariURL)
            }
        }
        .sheet(isPresented: $showShare) {
            ShareSheet(items: shareItems)
        }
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
            TextField(String(localized: "link_placeholder"), text: $input)
                .textInputAutocapitalization(.never)
                .keyboardType(.URL)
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
