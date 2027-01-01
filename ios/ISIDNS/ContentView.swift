import SwiftUI

struct ContentView: View {
    @StateObject private var controller = DNSSettingsController()
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            switch controller.screen {
            case .home:
                home
            case .providers:
                ProviderPickerView(controller: controller)
            case .install:
                InstallGuideView(controller: controller)
            }
        }
        .background(BrandTheme.background(colorScheme).ignoresSafeArea())
        .task {
            if !controller.screenshotLocksState {
                await controller.refresh()
            }
        }
        .onChange(of: scenePhase) { phase in
            if phase == .active && !controller.screenshotLocksState && !controller.isChecking {
                Task { await controller.refresh() }
            }
        }
        .sheet(isPresented: $controller.showCheck) {
            CheckSheetView(controller: controller)
        }
        .sheet(isPresented: $controller.showMenu, onDismiss: {
            controller.runMenuFollowUp()
        }) {
            MenuSheetView(controller: controller)
        }
        .sheet(isPresented: $controller.showLinkCheck) {
            LinkCheckView(controller: controller)
        }
        .sheet(isPresented: Binding(get: { controller.safariURL != nil }, set: { if !$0 { controller.safariURL = nil } })) {
            if let url = controller.safariURL {
                SafariView(url: url)
            }
        }
        .sheet(isPresented: $controller.showShare) {
            ShareSheet(items: [AppLinks.site])
        }
        .fullScreenCover(isPresented: $controller.showOnboarding) {
            OnboardingView(startPage: controller.onboardingPage) {
                controller.finishOnboarding()
            }
        }
        .sheet(isPresented: $controller.showHowToInstall) {
            HowToInstallView {
                controller.showHowToInstall = false
            }
        }
        .onAppear {
            controller.presentOnboardingIfNeeded()
        }
        .onOpenURL { url in
            controller.handleIncomingURL(url)
        }
        .sheet(isPresented: $controller.showWidgetGuide) {
            WidgetGuideView {
                controller.dismissWidgetGuide()
            }
        }
    }

    private var home: some View {
        ScrollView {
        VStack(spacing: 0) {
            header
            Spacer(minLength: 18)
            ZStack {
                if controller.protection == .protected {
                    ProtectionAura(reduceMotion: reduceMotion)
                }
                BrandMark(tone: controller.protection == .protected ? .on : .off, size: 148)
            }
            .frame(height: 220)
            .padding(.bottom, 8)

            Text(statusText)
                .font(.system(size: 34, weight: .bold))
                .tracking(-0.6)
                .foregroundStyle(statusColor)
                .multilineTextAlignment(.center)

            Text(messageText)
                .font(.system(size: 15))
                .foregroundStyle(BrandTheme.muted(colorScheme))
                .multilineTextAlignment(.center)
                .padding(.top, 12)
                .padding(.horizontal, 8)

            Spacer()

            if !controller.widgetInstalled && !AppGroup.defaults.bool(forKey: ProtectionStore.guideDismissedKey) {
                Button {
                    controller.showWidgetGuide = true
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(String(localized: "widget_card_title"))
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(BrandTheme.text(colorScheme))
                        Text(String(localized: "widget_card_body"))
                            .font(.system(size: 13))
                            .foregroundStyle(BrandTheme.muted(colorScheme))
                            .multilineTextAlignment(.leading)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .contentShape(Rectangle())
                    .overlay(Rectangle().stroke(BrandTheme.line, lineWidth: 1))
                }
                .buttonStyle(BrandPressStyle())
                .padding(.bottom, 14)
            }

            BrandPrimaryButton(title: buttonTitle, enabled: !controller.isBusy && !controller.isChecking) {
                if controller.protectionPaused && controller.settingsEnabled {
                    Task { await controller.setProtectionActive(true) }
                } else if controller.isEnabled {
                    controller.startCheck()
                } else {
                    controller.startProtection()
                }
            }

            if !controller.isEnabled {
                Button {
                    controller.startCheck()
                } label: {
                    Text(String(localized: "action_verify"))
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(BrandTheme.cyan)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .contentShape(Rectangle())
                }
                .buttonStyle(BrandPressStyle())
                .padding(.top, 8)
            }

            LinkCheckCard(controller: controller)
                .padding(.top, 16)

            Button {
                controller.showHowToInstall = true
            } label: {
                Text(String(localized: "menu_how"))
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(BrandTheme.cyan)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .contentShape(Rectangle())
            }
            .buttonStyle(BrandPressStyle())
            .padding(.top, 10)

            Button {
                controller.openProviders()
            } label: {
                Text(LocalizedStringKey(controller.resolver.nameKey))
                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                    .tracking(1.2)
                    .foregroundStyle(BrandTheme.cyan)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
            }
            .buttonStyle(BrandPressStyle())
            .padding(.top, 18)
            .padding(.bottom, 32)
        }
        .padding(.horizontal, 28)
        }
    }

    private var header: some View {
        HStack(spacing: 8) {
            BrandMark(tone: controller.protection == .protected ? .on : .off, size: 26)
            Text("ISI DNS")
                .font(.system(size: 18, weight: .bold))
                .tracking(0.7)
                .foregroundStyle(BrandTheme.text(colorScheme))
            Spacer()
            Button {
                controller.showMenu = true
            } label: {
                VStack(spacing: 4) {
                    Rectangle().fill(BrandTheme.cyan).frame(width: 18, height: 1.5)
                    Rectangle().fill(BrandTheme.cyan).frame(width: 18, height: 1.5)
                    Rectangle().fill(BrandTheme.cyan).frame(width: 18, height: 1.5)
                }
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(BrandPressStyle())
            .accessibilityLabel(String(localized: "menu_title"))
        }
        .padding(.top, 28)
    }

    private var statusText: String {
        controller.protection == .protected
            ? String(localized: "status_protected")
            : String(localized: "status_not_protected")
    }

    private var statusColor: Color {
        controller.protection == .protected ? BrandTheme.green : BrandTheme.coral
    }

    private var messageText: String {
        if controller.protection == .protected {
            return String(localized: "status_live")
        }
        if let key = controller.statusMessageKey {
            return String(localized: String.LocalizationValue(key))
        }
        return String(localized: "risk_line")
    }

    private var buttonTitle: String {
        if controller.isChecking {
            return String(localized: "action_checking")
        }
        if controller.protectionPaused && controller.settingsEnabled {
            return String(localized: "widget_turn_on_app")
        }
        if controller.isEnabled {
            return String(localized: "action_verify")
        }
        if controller.configurationSaved && !controller.settingsEnabled {
            return String(localized: "action_finish_setup")
        }
        return String(localized: "action_protect")
    }
}

struct ProtectionAura: View {
    var reduceMotion: Bool
    @State private var pulse = false
    @State private var sweep = false

    var body: some View {
        ZStack {
            Circle()
                .stroke(BrandTheme.green.opacity(0.28), lineWidth: 2)
                .frame(width: pulse ? 210 : 176, height: pulse ? 210 : 176)
            Circle()
                .stroke(BrandTheme.cyan.opacity(0.35), lineWidth: 1.5)
                .frame(width: 188, height: 188)
            if !reduceMotion {
                Circle()
                    .trim(from: 0, to: 0.18)
                    .stroke(BrandTheme.cyan, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .frame(width: 188, height: 188)
                    .rotationEffect(.degrees(sweep ? 360 : 0))
            }
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) {
                pulse = true
            }
            withAnimation(.linear(duration: 6).repeatForever(autoreverses: false)) {
                sweep = true
            }
        }
        .accessibilityHidden(true)
    }
}

struct ProviderPickerView: View {
    @ObservedObject var controller: DNSSettingsController
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(String(localized: "providers_title"))
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(BrandTheme.text(colorScheme))
                .padding(.top, 28)
                .padding(.bottom, 18)

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(ResolverCatalog.grouped(), id: \.0) { group, resolvers in
                        Text(String(localized: String.LocalizationValue(group.titleKey)))
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .tracking(1.1)
                            .foregroundStyle(BrandTheme.cyan)
                        ForEach(resolvers) { resolver in
                            Button {
                                controller.choose(resolver)
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(LocalizedStringKey(resolver.nameKey))
                                        .font(.system(size: 17, weight: .bold))
                                        .foregroundStyle(BrandTheme.text(colorScheme))
                                    Text(LocalizedStringKey(resolver.benefitKey))
                                        .font(.system(size: 14))
                                        .foregroundStyle(BrandTheme.muted(colorScheme))
                                        .multilineTextAlignment(.leading)
                                    if let warning = resolver.warningKey {
                                        Text(LocalizedStringKey(warning))
                                            .font(.system(size: 13))
                                            .foregroundStyle(BrandTheme.coral)
                                            .multilineTextAlignment(.leading)
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(14)
                                .contentShape(Rectangle())
                                .overlay(
                                    Rectangle()
                                        .stroke(resolver.id == controller.resolver.id ? BrandTheme.cyan : BrandTheme.line, lineWidth: 1)
                                )
                            }
                            .buttonStyle(BrandPressStyle())
                        }
                    }
                }
            }

            Button(String(localized: "action_back")) {
                controller.screen = .home
            }
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(BrandTheme.cyan)
            .padding(.vertical, 18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .buttonStyle(BrandPressStyle())
        }
        .padding(.horizontal, 28)
    }
}

struct InstallGuideView: View {
    @ObservedObject var controller: DNSSettingsController
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(String(localized: "install_title"))
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(BrandTheme.text(colorScheme))
                .padding(.top, 28)

            Text(LocalizedStringKey(controller.resolver.nameKey))
                .font(.system(size: 13, weight: .medium, design: .monospaced))
                .foregroundStyle(BrandTheme.cyan)
                .padding(.top, 8)
                .padding(.bottom, 22)

            step(number: "1", text: String(localized: "install_step_1"), done: controller.configurationSaved)
            step(number: "2", text: String(localized: "install_step_2"), done: controller.isEnabled)
            step(number: "3", text: String(localized: "install_step_3"), done: controller.isEnabled)

            SettingsPathGuide()
                .padding(.top, 4)
                .padding(.bottom, 8)

            Text(String(localized: "settings_open_note"))
                .font(.system(size: 14))
                .foregroundStyle(BrandTheme.muted(colorScheme))
                .padding(.bottom, 8)

            Button(String(localized: "menu_how")) {
                controller.showHowToInstall = true
            }
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(BrandTheme.cyan)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 8)
            .contentShape(Rectangle())
            .buttonStyle(BrandPressStyle())

            if let warning = controller.resolver.warningKey {
                Text(LocalizedStringKey(warning))
                    .font(.system(size: 14))
                    .foregroundStyle(BrandTheme.coral)
                    .padding(.top, 8)
            }

            if let key = controller.statusMessageKey, !controller.isEnabled {
                Text(String(localized: String.LocalizationValue(key)))
                    .font(.system(size: 14))
                    .foregroundStyle(BrandTheme.muted(colorScheme))
                    .padding(.top, 16)
            }

            Spacer()

            BrandPrimaryButton(
                title: controller.isBusy ? String(localized: "status_installing") : String(localized: "action_install"),
                enabled: !controller.isBusy
            ) {
                Task { await controller.install() }
            }

            Button(String(localized: "action_open_settings")) {
                controller.openSettings()
            }
            .font(.system(size: 16, weight: .bold))
            .foregroundStyle(BrandTheme.cyan)
            .frame(maxWidth: .infinity)
            .padding(.top, 14)
            .contentShape(Rectangle())
            .buttonStyle(BrandPressStyle())

            Button(String(localized: "action_back")) {
                controller.screen = .home
            }
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(BrandTheme.muted(colorScheme))
            .padding(.top, 12)
            .padding(.bottom, 28)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
            .buttonStyle(BrandPressStyle())
        }
        .padding(.horizontal, 28)
    }

    private func step(number: String, text: String, done: Bool) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(done ? "OK" : number)
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundStyle(done ? BrandTheme.green : BrandTheme.cyan)
                .frame(width: 28, alignment: .leading)
            Text(text)
                .font(.system(size: 16))
                .foregroundStyle(BrandTheme.text(colorScheme))
        }
        .padding(.bottom, 14)
    }
}

struct CheckSheetView: View {
    @ObservedObject var controller: DNSSettingsController
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(String(localized: "check_title"))
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(BrandTheme.text(colorScheme))
                .padding(.top, 24)
                .padding(.bottom, 18)

            ForEach(controller.check.rows) { row in
                HStack(spacing: 12) {
                    statusMark(row.state)
                    Text(rowTitle(row))
                        .font(.system(size: 16))
                        .foregroundStyle(BrandTheme.text(colorScheme))
                    Spacer()
                }
                .padding(.vertical, 10)
            }

            if controller.check.finished {
                Text(controller.controls.verifyExplainsPause ? String(localized: "hint_paused") : (controller.check.allPassed ? String(localized: "check_overall_ok") : String(localized: String.LocalizationValue(controller.check.fixMessageKey ?? "status_check_failed"))))
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(controller.check.allPassed ? BrandTheme.green : BrandTheme.coral)
                    .padding(.top, 16)
            } else {
                Text(String(localized: "action_checking"))
                    .font(.system(size: 15))
                    .foregroundStyle(BrandTheme.muted(colorScheme))
                    .padding(.top, 16)
            }

            Spacer()

            if controller.check.finished && controller.controls.verifyExplainsPause {
                BrandPrimaryButton(title: String(localized: "widget_turn_on_app"), enabled: true) {
                    controller.turnOnFromCheck()
                }
            } else if controller.check.finished && !controller.check.allPassed {
                BrandPrimaryButton(title: fixTitle, enabled: true) {
                    controller.applyFix()
                }
            }

            Button(String(localized: "action_close")) {
                controller.showCheck = false
            }
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(BrandTheme.cyan)
            .frame(maxWidth: .infinity)
            .padding(.top, 12)
            .padding(.bottom, 20)
            .contentShape(Rectangle())
            .buttonStyle(BrandPressStyle())
        }
        .padding(.horizontal, 28)
        .background(BrandTheme.background(colorScheme))
    }

    private var fixTitle: String {
        switch controller.check.fix {
        case .install:
            return String(localized: "action_install")
        case .openSettings:
            return String(localized: "action_open_settings")
        case .retry, .none:
            return String(localized: "action_check")
        case .turnOn:
            return String(localized: "widget_turn_on_app")
        }
    }

    @ViewBuilder
    private func statusMark(_ state: CheckRowState) -> some View {
        switch state {
        case .pending:
            Text("·")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(BrandTheme.muted(colorScheme))
                .frame(width: 28)
        case .running:
            ProgressView()
                .frame(width: 28)
        case .passed:
            Text("OK")
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundStyle(BrandTheme.green)
                .frame(width: 28)
        case .failed:
            Text("X")
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundStyle(BrandTheme.coral)
                .frame(width: 28)
        case .notApplicable:
            Text("NA")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundStyle(BrandTheme.muted(colorScheme))
                .frame(width: 28)
        }
    }

    private func rowTitle(_ row: CheckRow) -> String {
        if row.id == .testDomainBlocked && !controller.resolver.filtering {
            return String(localized: "check_row_no_filter")
        }
        return String(localized: String.LocalizationValue(row.id.titleKey))
    }
}

struct SettingsPathGuide: View {
    @Environment(\.colorScheme) private var colorScheme

    private var steps: [String] {
        [
            String(localized: "settings_path_1"),
            String(localized: "settings_path_2"),
            String(localized: "settings_path_3"),
            String(localized: "settings_path_4"),
            String(localized: "settings_path_5"),
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(String(localized: "settings_path_title"))
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .tracking(1.1)
                .foregroundStyle(BrandTheme.cyan)
            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                HStack(spacing: 10) {
                    Text("\(index + 1)")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundStyle(BrandTheme.cyan)
                        .frame(width: 18, alignment: .leading)
                    Text(step)
                        .font(.system(size: 15, weight: index == steps.count - 1 ? .bold : .regular))
                        .foregroundStyle(BrandTheme.text(colorScheme))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .overlay(Rectangle().stroke(BrandTheme.line, lineWidth: 1))
    }
}

struct WidgetGuideView: View {
    var onDone: () -> Void
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(String(localized: "widget_guide_title"))
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(BrandTheme.text(colorScheme))
                .padding(.top, 24)
                .padding(.bottom, 10)

            Text(String(localized: "widget_guide_limit"))
                .font(.system(size: 14))
                .foregroundStyle(BrandTheme.muted(colorScheme))
                .padding(.bottom, 16)

            guideStep("1", String(localized: "widget_guide_1"))
            guideStep("2", String(localized: "widget_guide_2"))
            guideStep("3", String(localized: "widget_guide_3"))
            guideStep("4", String(localized: "widget_guide_4"))

            Text(String(localized: "widget_guide_lock"))
                .font(.system(size: 14))
                .foregroundStyle(BrandTheme.text(colorScheme))
                .padding(.top, 8)
            Text(String(localized: "widget_guide_control"))
                .font(.system(size: 14))
                .foregroundStyle(BrandTheme.muted(colorScheme))
                .padding(.top, 8)

            Spacer()

            BrandPrimaryButton(title: String(localized: "widget_guide_done"), enabled: true, action: onDone)
                .padding(.bottom, 24)
        }
        .padding(.horizontal, 28)
        .background(BrandTheme.background(colorScheme))
    }

    private func guideStep(_ number: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(number)
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundStyle(BrandTheme.cyan)
                .frame(width: 22, alignment: .leading)
            Text(text)
                .font(.system(size: 16))
                .foregroundStyle(BrandTheme.text(colorScheme))
        }
        .padding(.bottom, 12)
    }
}
