import SwiftUI

enum BrandTheme {
    static let bgDark = Color(red: 5 / 255, green: 6 / 255, blue: 10 / 255)
    static let bgLight = Color(red: 244 / 255, green: 247 / 255, blue: 251 / 255)
    static let textDark = Color(red: 232 / 255, green: 244 / 255, blue: 255 / 255)
    static let textLight = Color(red: 5 / 255, green: 6 / 255, blue: 10 / 255)
    static let mutedDark = Color(red: 138 / 255, green: 155 / 255, blue: 179 / 255)
    static let mutedLight = Color(red: 90 / 255, green: 107 / 255, blue: 128 / 255)
    static let cyan = Color(red: 0, green: 229 / 255, blue: 1)
    static let cyanInk = Color(red: 3 / 255, green: 16 / 255, blue: 22 / 255)
    static let green = Color(red: 34 / 255, green: 197 / 255, blue: 94 / 255)
    static let coral = Color(red: 239 / 255, green: 68 / 255, blue: 68 / 255)
    static let line = Color(red: 0, green: 229 / 255, blue: 1).opacity(0.22)

    static func background(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? bgDark : bgLight
    }

    static func text(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? textDark : textLight
    }

    static func muted(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? mutedDark : mutedLight
    }
}

enum BrandMarkTone {
    case off
    case on
    case muted
}

struct BrandMark: View {
    var tone: BrandMarkTone
    var size: CGFloat = 132

    var body: some View {
        Image(imageName)
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(width: size, height: size)
            .clipShape(Circle())
            .accessibilityHidden(true)
    }

    private var imageName: String {
        switch tone {
        case .off: return "BrandOff"
        case .on: return "BrandOn"
        case .muted: return "BrandMuted"
        }
    }
}

struct BrandPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.62 : 1)
    }
}

struct BrandPrimaryButton: View {
    var title: String
    var enabled: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(BrandTheme.cyanInk)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(BrandTheme.cyan)
                .contentShape(Rectangle())
        }
        .buttonStyle(BrandPressStyle())
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.55)
    }
}
