import SwiftUI
import UIKit
import UniformTypeIdentifiers

final class ShareViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 5 / 255, green: 6 / 255, blue: 10 / 255, alpha: 1)
                : UIColor(red: 244 / 255, green: 247 / 255, blue: 251 / 255, alpha: 1)
        }

        let model = ShareCheckModel()
        let host = UIHostingController(rootView: ShareResultView(model: model, onDone: { [weak self] in
            self?.extensionContext?.completeRequest(returningItems: nil)
        }))
        addChild(host)
        host.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(host.view)
        NSLayoutConstraint.activate([
            host.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            host.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            host.view.topAnchor.constraint(equalTo: view.topAnchor),
            host.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
        host.didMove(toParent: self)

        Task {
            let hostname = await Self.hostname(from: extensionContext)
            await model.check(hostname: hostname)
        }
    }

    private static func hostname(from context: NSExtensionContext?) async -> String? {
        guard let items = context?.inputItems as? [NSExtensionItem] else { return nil }
        for item in items {
            for provider in item.attachments ?? [] {
                if provider.hasItemConformingToTypeIdentifier(UTType.url.identifier),
                   let host = await loadURLHost(provider) {
                    return host
                }
            }
            if let text = item.attributedContentText?.string, let host = DomainParser.hostname(from: text) {
                return host
            }
            for provider in item.attachments ?? [] {
                if provider.hasItemConformingToTypeIdentifier(UTType.plainText.identifier),
                   let host = await loadTextHost(provider) {
                    return host
                }
            }
        }
        return nil
    }

    private static func loadURLHost(_ provider: NSItemProvider) async -> String? {
        await withCheckedContinuation { continuation in
            provider.loadItem(forTypeIdentifier: UTType.url.identifier, options: nil) { item, _ in
                if let url = item as? URL {
                    continuation.resume(returning: DomainParser.hostname(from: url.absoluteString))
                } else if let text = item as? String {
                    continuation.resume(returning: DomainParser.hostname(from: text))
                } else {
                    continuation.resume(returning: nil)
                }
            }
        }
    }

    private static func loadTextHost(_ provider: NSItemProvider) async -> String? {
        await withCheckedContinuation { continuation in
            provider.loadItem(forTypeIdentifier: UTType.plainText.identifier, options: nil) { item, _ in
                if let text = item as? String {
                    continuation.resume(returning: DomainParser.hostname(from: text))
                } else {
                    continuation.resume(returning: nil)
                }
            }
        }
    }
}

@MainActor
final class ShareCheckModel: ObservableObject {
    @Published var hostname: String?
    @Published var verdict: LinkVerdict?
    @Published var isChecking = true

    func check(hostname: String?) async {
        self.hostname = hostname
        guard let hostname else {
            verdict = .failed
            isChecking = false
            return
        }
        let resolver = ResolverCatalog.selected()
        verdict = await DoHClient().checkLink(hostname: hostname, resolver: resolver)
        isChecking = false
    }
}

struct ShareResultView: View {
    @ObservedObject var model: ShareCheckModel
    @Environment(\.colorScheme) private var colorScheme
    var onDone: () -> Void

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

            BrandMark(tone: markTone, size: 132)
                .padding(.bottom, 20)

            if let hostname = model.hostname {
                Text(hostname)
                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                    .foregroundStyle(BrandTheme.muted(colorScheme))
                    .padding(.bottom, 10)
            }

            Text(resultText)
                .font(.system(size: 32, weight: .bold))
                .tracking(-0.5)
                .foregroundStyle(resultColor)
                .multilineTextAlignment(.center)

            Spacer()

            BrandPrimaryButton(
                title: String(localized: "share_done"),
                enabled: !model.isChecking,
                action: onDone
            )
            .padding(.horizontal, 28)
            .padding(.bottom, 28)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(BrandTheme.background(colorScheme))
    }

    private var markTone: BrandMarkTone {
        if model.isChecking { return .muted }
        switch model.verdict {
        case .blocked: return .on
        case .notBlocked: return .off
        case .nonexistent, .failed, .none: return .muted
        }
    }

    private var resultText: String {
        if model.isChecking {
            return String(localized: "share_checking")
        }
        switch model.verdict {
        case .blocked:
            return String(localized: "share_blocked")
        case .notBlocked:
            return String(localized: "share_not_blocked")
        case .nonexistent:
            return String(localized: "share_unknown")
        case .failed, .none:
            return String(localized: "share_unknown")
        }
    }

    private var resultColor: Color {
        if model.verdict == .blocked && !model.isChecking {
            return BrandTheme.green
        }
        return BrandTheme.text(colorScheme)
    }
}
