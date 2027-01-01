import SwiftUI

struct HowToInstallView: View {
    var onDone: (() -> Void)?
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Text(String(localized: "howto_title"))
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(BrandTheme.text(colorScheme))
                    .padding(.top, 24)

                step(
                    number: "1",
                    text: String(localized: "howto_step_1"),
                    illustration: AnyView(InstallStepArt())
                )
                step(
                    number: "2",
                    text: String(localized: "howto_step_2"),
                    illustration: AnyView(SettingsStepArt())
                )
                step(
                    number: "3",
                    text: String(localized: "howto_step_3"),
                    illustration: AnyView(DNSStepArt())
                )

                Text(String(localized: "howto_once"))
                    .font(.system(size: 14))
                    .foregroundStyle(BrandTheme.muted(colorScheme))
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 20)
        }

        BrandPrimaryButton(title: String(localized: "action_close"), enabled: true) {
            if let onDone {
                onDone()
            } else {
                dismiss()
            }
        }
        .padding(.horizontal, 28)
        .padding(.bottom, 24)
        .background(BrandTheme.background(colorScheme))
    }

    private func step(number: String, text: String, illustration: AnyView) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                Text(number)
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundStyle(BrandTheme.cyan)
                    .frame(width: 18, alignment: .leading)
                Text(text)
                    .font(.system(size: 16))
                    .foregroundStyle(BrandTheme.text(colorScheme))
            }
            illustration
        }
    }
}

private struct PhoneFrame<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            content
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(Rectangle().stroke(BrandTheme.line, lineWidth: 1))
    }
}

private struct InstallStepArt: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        PhoneFrame {
            Text("ISI DNS")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(BrandTheme.text(colorScheme))
            Text(String(localized: "howto_art_provider"))
                .font(.system(size: 12))
                .foregroundStyle(BrandTheme.muted(colorScheme))
            Text(String(localized: "action_install"))
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(BrandTheme.cyanInk)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(BrandTheme.cyan)
            Text(String(localized: "howto_tap_first"))
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(BrandTheme.cyan)
        }
    }
}

private struct SettingsStepArt: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        PhoneFrame {
            row(String(localized: "settings_path_1"), highlight: false)
            row(String(localized: "settings_path_2"), highlight: true)
            row(String(localized: "settings_path_3"), highlight: true)
            row(String(localized: "settings_path_4"), highlight: true)
        }
    }

    private func row(_ title: String, highlight: Bool) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 13, weight: highlight ? .bold : .regular))
                .foregroundStyle(highlight ? BrandTheme.cyan : BrandTheme.text(colorScheme))
            Spacer()
            Text(">")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(BrandTheme.muted(colorScheme))
        }
    }
}

private struct DNSStepArt: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        PhoneFrame {
            Text(String(localized: "settings_path_4"))
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(BrandTheme.muted(colorScheme))
            HStack {
                Text("ISI DNS")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(BrandTheme.text(colorScheme))
                Spacer()
                Text(String(localized: "howto_selected"))
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(BrandTheme.green)
            }
            .padding(.vertical, 6)
            .overlay(alignment: .bottom) {
                Rectangle().fill(BrandTheme.cyan).frame(height: 1)
            }
            Text(String(localized: "howto_tap_dns"))
                .font(.system(size: 11, weight: medium))
                .foregroundStyle(BrandTheme.cyan)
        }
    }

    private var medium: Font.Weight { .medium }
}
