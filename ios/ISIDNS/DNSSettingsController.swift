import Foundation
import NetworkExtension
import UIKit
import WidgetKit

enum ProtectionState: Equatable {
    case notProtected
    case protected
}

enum AppScreen: Equatable {
    case home
    case providers
    case install
}

enum MenuFollowUp: Equatable {
    case none
    case howToInstall
    case linkCheck
    case safari(URL)
    case share
    case contact
    case widgetGuide
}

@MainActor
final class DNSSettingsController: ObservableObject {
    @Published var resolver: DNSResolver
    @Published var protection: ProtectionState = .notProtected
    @Published var isBusy = false
    @Published var isChecking = false
    @Published var configurationSaved = false
    @Published var isEnabled = false
    @Published var settingsEnabled = false
    @Published var protectionPaused = false
    @Published var allowPrivateRelay = PrivateRelaySettings.isAllowed()
    @Published var screen: AppScreen = .home
    @Published var showCheck = false
    @Published var showMenu = false
    @Published var showOnboarding = false
    @Published var showHowToInstall = false
    @Published var onboardingPage = 0
    @Published var showLinkCheck = false
    @Published var safariURL: URL?
    @Published var showShare = false
    @Published var showWidgetGuide = false
    @Published var widgetInstalled = false
    @Published var menuFollowUp: MenuFollowUp = .none
    @Published var check = CheckSummary.pending()
    @Published var statusMessageKey: String?

    private let manager = NEDNSSettingsManager.shared()
    private let doh = DoHClient()
    private var checkTask: Task<Void, Never>?

    init() {
        resolver = ResolverCatalog.selected()
        #if DEBUG
        applyScreenshotScreen()
        #endif
    }

    var controls: ProtectionControls {
        ProtectionControls(
            configurationSaved: configurationSaved,
            settingsEnabled: settingsEnabled,
            paused: protectionPaused,
            saveFailed: ProtectionStore.toggleFailed()
        )
    }

    var primaryActionIsCheck: Bool {
        controls.canVerify && (configurationSaved || protectionPaused || isEnabled)
    }

    var protectionActive: Bool {
        settingsEnabled && !protectionPaused
    }

    var installedProfileMatchesSelection: Bool {
        guard let settings = manager.dnsSettings as? NEDNSOverHTTPSSettings else { return false }
        return settings.serverURL == resolver.dohURL
    }

    func refresh() async {
        await loadPreferences()
        if protectionActive {
            await runSilentStatusCheck()
        } else {
            protection = .notProtected
            if ProtectionStore.toggleFailed() {
                statusMessageKey = "hint_toggle_failed"
            } else if protectionPaused {
                statusMessageKey = "hint_paused"
            } else {
                statusMessageKey = configurationSaved ? "hint_enable_dns" : "risk_line"
            }
        }
        publishWidgetStatus()
        await SetupGuideActivity.reconcile(dnsEnabled: settingsEnabled)
        await refreshWidgetInstallState()
        await handlePendingWidgetAction()
    }

    func presentOnboardingIfNeeded() {
        if screenshotLocksState { return }
        if !UserDefaults.standard.bool(forKey: "hasSeenOnboarding") {
            onboardingPage = 0
            showOnboarding = true
        }
    }

    func finishOnboarding() {
        UserDefaults.standard.set(true, forKey: "hasSeenOnboarding")
        showOnboarding = false
        onboardingPage = 0
    }

    func reopenOnboarding() {
        onboardingPage = 0
        showOnboarding = true
    }

    func closeMenu(then followUp: MenuFollowUp) {
        menuFollowUp = followUp
        showMenu = false
    }

    func runMenuFollowUp() {
        let followUp = menuFollowUp
        menuFollowUp = .none
        switch followUp {
        case .none:
            break
        case .howToInstall:
            showHowToInstall = true
        case .linkCheck:
            showLinkCheck = true
        case .safari(let url):
            safariURL = url
        case .share:
            showShare = true
        case .contact:
            UIApplication.shared.open(AppLinks.contact)
        case .widgetGuide:
            showWidgetGuide = true
        }
    }

    func handleIncomingURL(_ url: URL) {
        guard url.scheme == "isidns" else { return }
        Task { await handlePendingWidgetAction(forceGuide: url.host == "widget") }
    }

    func dismissWidgetGuide() {
        showWidgetGuide = false
        AppGroup.defaults.set(true, forKey: ProtectionStore.guideDismissedKey)
    }

    func openProviders() {
        screen = .providers
    }

    func choose(_ next: DNSResolver) {
        resolver = next
        ResolverCatalog.saveSelection(next)
        protection = .notProtected
        if configurationSaved {
            Task { await install(activate: true) }
        } else {
            screen = .install
        }
    }

    func startProtection() {
        if protectionPaused && settingsEnabled {
            Task { await setProtectionActive(true) }
        } else if configurationSaved && !settingsEnabled {
            screen = .install
        } else if protectionActive {
            startCheck()
        } else {
            screen = .providers
        }
    }

    func install(activate: Bool = true) async {
        isBusy = true
        statusMessageKey = "status_installing"
        defer { isBusy = false }
        do {
            try await DNSProfileActions.saveSelectedProfile(active: activate)
            await loadPreferences()
            try? await Task.sleep(nanoseconds: 400_000_000)
            await loadPreferences()
            if protectionActive {
                await runSilentStatusCheck()
                screen = .home
            } else if settingsEnabled && protectionPaused {
                protection = .notProtected
                statusMessageKey = "hint_paused"
                screen = .home
            } else {
                protection = .notProtected
                statusMessageKey = "hint_enable_dns"
                screen = .install
            }
            publishWidgetStatus()
        } catch {
            protection = .notProtected
            statusMessageKey = "hint_save_failed"
        }
    }

    func setAllowPrivateRelay(_ allowed: Bool) {
        allowPrivateRelay = allowed
        PrivateRelaySettings.setAllowed(allowed)
        Task {
            do {
                try await DNSProfileActions.applyPrivateRelaySetting()
            } catch {
                statusMessageKey = "hint_save_failed"
            }
        }
    }

    func setProtectionActive(_ active: Bool) async {
        isBusy = true
        defer { isBusy = false }
        do {
            try await DNSProfileActions.setProtectionActive(active)
            ProtectionStore.setToggleFailed(false)
            await loadPreferences()
            if protectionActive {
                await runSilentStatusCheck()
            } else {
                protection = .notProtected
                statusMessageKey = protectionPaused ? "hint_paused" : "hint_enable_dns"
            }
            publishWidgetStatus()
        } catch {
            statusMessageKey = "hint_save_failed"
        }
    }

    func openSettings() {
        SetupGuideActivity.startIfNeeded(dnsEnabled: settingsEnabled)
        SettingsOpener.openAppSettings()
    }

    func publishWidgetStatus() {
        ProtectionStore.save(
            ProtectionSnapshot(
                isEnabled: isEnabled,
                configurationSaved: configurationSaved,
                checkPassed: protection == .protected && isEnabled,
                resolverNameKey: resolver.nameKey,
                updatedAt: Date()
            )
        )
        WidgetReloader.reload()
    }

    func refreshWidgetInstallState() async {
        let installed = await withCheckedContinuation { (continuation: CheckedContinuation<Bool, Never>) in
            WidgetCenter.shared.getCurrentConfigurations { result in
                switch result {
                case .success(let widgets):
                    continuation.resume(returning: widgets.contains { $0.kind == ProtectionStore.widgetKind })
                case .failure:
                    continuation.resume(returning: false)
                }
            }
        }
        widgetInstalled = installed
    }

    func handlePendingWidgetAction(forceGuide: Bool = false) async {
        let action = ProtectionStore.pendingAction()
        if action == .none && !forceGuide { return }
        ProtectionStore.clearPending()
        switch action {
        case .disable:
            await setProtectionActive(false)
        case .enable:
            await setProtectionActive(true)
            if !settingsEnabled {
                screen = .install
            }
        case .showGuide, .none:
            await loadPreferences()
            if isEnabled || (settingsEnabled && protectionPaused) {
                screen = .home
            } else {
                screen = .install
                statusMessageKey = "hint_enable_dns"
            }
        }
        publishWidgetStatus()
    }

    func startCheck() {
        showCheck = true
        check = CheckSummary.pending()
        isChecking = true
        checkTask?.cancel()
        checkTask = Task { await runVisibleCheck() }
    }

    func turnOnFromCheck() {
        showCheck = false
        Task { await setProtectionActive(true) }
    }

    func applyFix() {
        switch check.fix {
        case .install:
            showCheck = false
            screen = .install
        case .openSettings:
            openSettings()
        case .retry, .none:
            startCheck()
        case .turnOn:
            turnOnFromCheck()
        }
    }

    private func runVisibleCheck() async {
        await loadPreferences()
        if controls.verifyExplainsPause {
            check = CheckSummary.paused()
            isChecking = false
            protection = .notProtected
            statusMessageKey = "hint_paused"
            return
        }
        for id in CheckRowID.allCases {
            if Task.isCancelled { return }
            setRow(id, .running)
            let state = await evaluate(id)
            setRow(id, state)
            try? await Task.sleep(nanoseconds: 280_000_000)
        }
        check.finished = true
        isChecking = false
        protection = check.allPassed ? .protected : .notProtected
        statusMessageKey = check.allPassed ? nil : (check.fixMessageKey ?? "status_check_failed")
        if check.allPassed {
            screen = .home
        }
        publishWidgetStatus()
    }

    private func runSilentStatusCheck() async {
        var summary = CheckSummary.pending()
        for id in CheckRowID.allCases {
            let state = await evaluate(id)
            if let index = summary.rows.firstIndex(where: { $0.id == id }) {
                summary.rows[index].state = state
            }
            if state == .failed { break }
        }
        summary.finished = true
        let remaining = CheckRowID.allCases.filter { id in
            summary.rows.first { $0.id == id }?.state == .pending
        }
        for id in remaining {
            if let index = summary.rows.firstIndex(where: { $0.id == id }) {
                summary.rows[index].state = .failed
            }
        }
        protection = summary.rows.allSatisfy { $0.state == .passed || $0.state == .notApplicable } ? .protected : .notProtected
        if protection == .protected {
            statusMessageKey = nil
        } else if !isEnabled {
            statusMessageKey = "hint_enable_dns"
        } else {
            statusMessageKey = "status_check_failed"
        }
        publishWidgetStatus()
    }

    private func evaluate(_ id: CheckRowID) async -> CheckRowState {
        switch id {
        case .profileInstalled:
            await loadPreferences()
            return configurationSaved && installedProfileMatchesSelection ? .passed : .failed
        case .profileEnabled:
            await loadPreferences()
            return protectionActive ? .passed : .failed
        case .resolverReachable:
            let result = await doh.resolve(dohURL: resolver.dohURL, hostname: SystemResolver.controlHost)
            let ok = result.error == nil && result.kind == .allow && !result.addresses.isEmpty
            return ok ? .passed : .failed
        case .testDomainBlocked:
            guard resolver.filtering else { return .notApplicable }
            guard protectionActive else { return .failed }
            var canary: String?
            for host in resolver.canaries {
                let result = await doh.resolveWithConfirmation(dohURL: resolver.dohURL, hostname: host)
                if result.error == nil && result.blocked {
                    canary = host
                    break
                }
            }
            guard let canary else { return .failed }
            let safe = await SystemResolver.lookup(SystemResolver.controlHost)
            guard case .addresses = safe else { return .failed }
            for attempt in 0..<4 {
                let lookup = await SystemResolver.lookup(canary)
                if ProtectionCheck.systemBlocks(lookup: lookup) == true {
                    return .passed
                }
                if attempt < 3 {
                    try? await Task.sleep(nanoseconds: 450_000_000)
                }
            }
            return .failed
        case .safeDomainResolves:
            if case .addresses(let addresses) = await SystemResolver.lookup(SystemResolver.controlHost) {
                return addresses.isEmpty ? .failed : .passed
            }
            return .failed
        }
    }

    private func setRow(_ id: CheckRowID, _ state: CheckRowState) {
        if let index = check.rows.firstIndex(where: { $0.id == id }) {
            check.rows[index].state = state
        }
    }

    private func loadPreferences() async {
        do {
            try await loadPreferencesThrowing()
            configurationSaved = manager.dnsSettings != nil
            settingsEnabled = manager.isEnabled
            protectionPaused = DNSProfileActions.isPaused(manager)
            isEnabled = settingsEnabled && !protectionPaused
        } catch {
            configurationSaved = manager.dnsSettings != nil
            settingsEnabled = manager.isEnabled
            protectionPaused = DNSProfileActions.isPaused(manager)
            isEnabled = settingsEnabled && !protectionPaused
        }
    }

    private func loadPreferencesThrowing() async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            manager.loadFromPreferences { error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            }
        }
    }

    private func savePreferences() async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            manager.saveToPreferences { error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            }
        }
    }

    #if DEBUG
    private func applyScreenshotScreen() {
        let args = ProcessInfo.processInfo.arguments
        guard let index = args.firstIndex(of: "-ScreenshotScreen"), args.indices.contains(index + 1) else {
            return
        }
        switch args[index + 1] {
        case "protected":
            protection = .protected
            isEnabled = true
            configurationSaved = true
            statusMessageKey = nil
            screen = .home
        case "providers":
            screen = .providers
        case "menu":
            screen = .home
            showMenu = true
        case "onboarding":
            screen = .home
            onboardingPage = 0
            showOnboarding = true
        case "howToInstall":
            screen = .home
            showHowToInstall = true
        case "onboarding2":
            screen = .home
            onboardingPage = 1
            showOnboarding = true
        case "onboarding3":
            screen = .home
            onboardingPage = 2
            showOnboarding = true
        case "check":
            screen = .home
            startCheck()
        case "checkPassed":
            protection = .protected
            isEnabled = true
            settingsEnabled = true
            configurationSaved = true
            statusMessageKey = nil
            screen = .home
            var summary = CheckSummary.pending()
            for index in summary.rows.indices {
                summary.rows[index].state = .passed
            }
            summary.finished = true
            check = summary
            showCheck = true
        case "install":
            configurationSaved = true
            screen = .install
            statusMessageKey = "hint_enable_dns"
        case "widgetGuide":
            screen = .home
            showWidgetGuide = true
        case "liveActivity":
            configurationSaved = true
            screen = .install
            statusMessageKey = "hint_enable_dns"
            SetupGuideActivity.startIfNeeded(dnsEnabled: false)
        default:
            protection = .notProtected
            statusMessageKey = "risk_line"
            screen = .home
        }
        if protection == .protected {
            publishWidgetStatus()
        }
    }
    #endif

    var screenshotLocksState: Bool {
        #if DEBUG
        ProcessInfo.processInfo.arguments.contains("-ScreenshotScreen")
        #else
        false
        #endif
    }
}
