import SwiftUI
import UIKit
import UniformTypeIdentifiers

final class ShareViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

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
    var onDone: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Text("ISI DNS")
                .font(.title2.weight(.semibold))
                .padding(.top, 28)

            Spacer()

            if let hostname = model.hostname {
                Text(hostname)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.bottom, 12)
            }

            Text(resultText)
                .font(.system(size: 36, weight: .semibold))
                .multilineTextAlignment(.center)

            Spacer()

            Button(action: onDone) {
                Text(String(localized: "share_done"))
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
            }
            .buttonStyle(.borderedProminent)
            .tint(Color(red: 0.937, green: 0.267, blue: 0.267))
            .padding(.horizontal, 28)
            .padding(.bottom, 28)
            .disabled(model.isChecking)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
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
}
