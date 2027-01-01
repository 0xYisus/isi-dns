import SwiftUI

struct OnboardingView: View {
    var startPage: Int = 0
    var onDone: () -> Void
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page = 0

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Button(String(localized: "onboarding_skip")) { onDone() }
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(BrandTheme.cyan)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                    .buttonStyle(BrandPressStyle())
            }
            .padding(.horizontal, 28)
            .padding(.top, 20)

            TabView(selection: $page) {
                pageView(
                    title: String(localized: "onboarding_1_title"),
                    body: String(localized: "onboarding_1_body")
                ).tag(0)
                pageView(
                    title: String(localized: "onboarding_2_title"),
                    body: String(localized: "onboarding_2_body")
                ).tag(1)
                pageView(
                    title: String(localized: "onboarding_3_title"),
                    body: String(localized: "onboarding_3_body")
                ).tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { index in
                    Circle()
                        .fill(index == page ? BrandTheme.cyan : BrandTheme.muted(colorScheme).opacity(0.45))
                        .frame(width: 7, height: 7)
                }
            }
            .padding(.bottom, 18)
            .accessibilityHidden(true)

            BrandPrimaryButton(
                title: page == 2 ? String(localized: "onboarding_done") : String(localized: "onboarding_next"),
                enabled: true
            ) {
                if page == 2 {
                    onDone()
                } else {
                    page += 1
                }
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 28)
        }
        .background(BrandTheme.background(colorScheme).ignoresSafeArea())
        .onAppear {
            page = min(max(startPage, 0), 2)
        }
    }

    private func pageView(title: String, body: String) -> some View {
        VStack(spacing: 18) {
            Spacer()
            ZStack {
                ProtectionAura(reduceMotion: reduceMotion)
                BrandMark(tone: .on, size: 132)
            }
            .frame(height: 200)
            Text(title)
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(BrandTheme.text(colorScheme))
                .multilineTextAlignment(.center)
            Text(body)
                .font(.system(size: 16))
                .foregroundStyle(BrandTheme.muted(colorScheme))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
            Spacer()
        }
    }
}
