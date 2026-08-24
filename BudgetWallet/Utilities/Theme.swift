import SwiftUI

enum Theme {
    // Warm "ledger" palette — same character in both appearances, just
    // flipped in luminance so the app follows the system Light/Dark setting.
    static let paper = adaptive(light: (0xF4, 0xF0, 0xE4), dark: (0x1B, 0x19, 0x15))
    static let cream = adaptive(light: (0xFB, 0xF8, 0xF1), dark: (0x25, 0x22, 0x1B))
    static let ink = adaptive(light: (0x1A, 0x1A, 0x1A), dark: (0xF2, 0xEE, 0xE3))
    static let inkSoft = adaptive(light: (0x3E, 0x3A, 0x32), dark: (0xDA, 0xD3, 0xC2))
    static let muted = adaptive(light: (0x8A, 0x7F, 0x63), dark: (0xA8, 0x9C, 0x7A))
    static let line = adaptive(light: (0xE7, 0xE1, 0xD3), dark: (0x39, 0x34, 0x29))
    static let border = adaptive(light: (0xC9, 0xBF, 0x9E), dark: (0x4C, 0x45, 0x34))
    static let green = adaptive(light: (0x2E, 0x53, 0x39), dark: (0x74, 0xB0, 0x87))
    static let red = adaptive(light: (0xB3, 0x43, 0x2B), dark: (0xE3, 0x80, 0x5E))

    /// A color that renders as `light` when the system is in Light mode and
    /// `dark` when in Dark mode, updating live if the user switches appearance.
    private static func adaptive(light: (UInt8, UInt8, UInt8), dark: (UInt8, UInt8, UInt8)) -> Color {
        #if canImport(UIKit)
        return Color(UIColor { traits in
            let c = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat(c.0) / 255, green: CGFloat(c.1) / 255, blue: CGFloat(c.2) / 255, alpha: 1)
        })
        #else
        return Color(red: Double(light.0) / 255, green: Double(light.1) / 255, blue: Double(light.2) / 255)
        #endif
    }

    static func serif(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }

    static func mono(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
}
