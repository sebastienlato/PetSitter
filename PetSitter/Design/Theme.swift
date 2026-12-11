import SwiftUI
import UIKit

// MARK: - Color helpers

extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: alpha
        )
    }
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(uiColor: UIColor(hex: hex, alpha: opacity))
    }

    /// A color that adapts to light and dark mode.
    static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light)
        })
    }
}

// MARK: - Palette

/// Warm, premium palette: cream paper, deep cocoa ink and an ember accent.
enum Palette {
    static let canvas = Color.adaptive(light: 0xFBF5EE, dark: 0x120F0D)
    static let surface = Color.adaptive(light: 0xFFFFFF, dark: 0x1E1916)
    static let surfaceSunken = Color.adaptive(light: 0xF3EBE1, dark: 0x2A231F)
    static let hairline = Color.adaptive(light: 0xEADFD2, dark: 0x352C27)
    static let ink = Color.adaptive(light: 0x2A1C13, dark: 0xF8EFE7)
    static let inkSecondary = Color.adaptive(light: 0x7D6B5D, dark: 0xB7A698)
    static let inkTertiary = Color.adaptive(light: 0xAE9D8F, dark: 0x7E6F64)

    static let ember = Color(hex: 0xFF6A3D)
    static let emberLight = Color(hex: 0xFFA15C)
    static let danger = Color(hex: 0xE5484D)
    static let warning = Color(hex: 0xF5A524)
    static let success = Color(hex: 0x2FB67C)
    static let sky = Color(hex: 0x3D8BFF)
    static let violet = Color(hex: 0x8B5CF6)

    static let brandGradient = LinearGradient(
        colors: [Color(hex: 0xFF8A3D), Color(hex: 0xFF5A5F)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
}

// MARK: - Pet themes

/// Each pet gets its own signature gradient used across cards, avatars and exports.
enum PetTheme: String, Codable, CaseIterable, Identifiable {
    case sunset, ocean, meadow, lavender, honey, berry, midnight

    var id: String { rawValue }

    var hexes: (UInt32, UInt32) {
        switch self {
        case .sunset: (0xFF9A44, 0xFC6076)
        case .ocean: (0x4FACFE, 0x00C6B7)
        case .meadow: (0x7BD88F, 0x2BAE66)
        case .lavender: (0xB388FF, 0x7F5AF0)
        case .honey: (0xFFD36E, 0xFF9F43)
        case .berry: (0xFF7EB3, 0xC9327A)
        case .midnight: (0x6A82FB, 0x3A2C7A)
        }
    }

    var colors: [Color] { [Color(hex: hexes.0), Color(hex: hexes.1)] }
    var primary: Color { Color(hex: hexes.1) }
    var light: Color { Color(hex: hexes.0) }

    var gradient: LinearGradient {
        LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    var name: String { rawValue.capitalized }

    /// Solid pastel version of the gradient (mixed with white), safe for print.
    var pastel: [Color] {
        [hexes.0, hexes.1].map { hex in
            let mix = 0.86
            let r = Double((hex >> 16) & 0xFF) / 255, g = Double((hex >> 8) & 0xFF) / 255, b = Double(hex & 0xFF) / 255
            return Color(red: r + (1 - r) * mix, green: g + (1 - g) * mix, blue: b + (1 - b) * mix)
        }
    }
}

// MARK: - Typography

extension Font {
    static func rounded(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        .system(style, design: .rounded).weight(weight)
    }

    static func rounded(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}

// MARK: - Card styling

struct CardBackground: ViewModifier {
    var padding: CGFloat = 18
    var radius: CGFloat = 26

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Palette.surface)
                    .shadow(color: Color.black.opacity(0.05), radius: 14, x: 0, y: 6)
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(Palette.hairline.opacity(0.6), lineWidth: 0.5)
            )
    }
}

extension View {
    /// Keeps content at a comfortable reading width on iPad while staying full-width on iPhone.
    func readableWidth(_ maxWidth: CGFloat = 700) -> some View {
        frame(maxWidth: maxWidth).frame(maxWidth: .infinity)
    }

    func card(padding: CGFloat = 18, radius: CGFloat = 26) -> some View {
        modifier(CardBackground(padding: padding, radius: radius))
    }
}

// MARK: - Buttons

struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct PrimaryCapsuleStyle: ButtonStyle {
    var gradient: LinearGradient = Palette.brandGradient

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.rounded(.headline, weight: .semibold))
            .foregroundStyle(.white)
            .padding(.vertical, 16)
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity)
            .background(Capsule().fill(gradient))
            .shadow(color: Palette.ember.opacity(0.35), radius: 16, x: 0, y: 8)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}
