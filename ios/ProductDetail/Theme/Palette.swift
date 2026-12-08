import SwiftUI

extension Color {
    /// `Color(hex: 0x025EDE)` — sRGB, matching the prototype's CSS hex values.
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

/// Design tokens from the prototype (`const C` in product-detail-app.jsx).
enum Palette {
    static let bg = Color(hex: 0xF1F2F8)
    static let surface = Color(hex: 0xFFFFFF)
    static let surfaceAlt = Color(hex: 0xFCFCFD)
    static let border = Color(hex: 0xE4E7EC)
    static let borderSoft = Color(hex: 0xE6E7EB)
    static let borderHair = Color(hex: 0xE8E9EB)
    static let borderFaint = Color(hex: 0xF2F4F7)
    /// Loading placeholder bars.
    static let skeleton = Color(hex: 0xEAECF0)
    static let borderInput = Color(hex: 0xD0D5DD)
    static let borderFilled = Color(hex: 0x98A2B3)
    static let text = Color(hex: 0x222222)
    static let text900 = Color(hex: 0x101828)
    static let textHeader = Color(hex: 0x1D2939)
    static let text600 = Color(hex: 0x475467)
    static let text500 = Color(hex: 0x667085)
    static let bluePrimary = Color(hex: 0x025EDE)
    static let bluePrice = Color(hex: 0x175CD3)
    static let blueLight = Color(hex: 0xD7E7FF)
    static let blueLighter = Color(hex: 0xEFF4FF)
    static let blueDark = Color(hex: 0x024DB6)
    static let blueDisabled = Color(hex: 0xA8C7FA)
    static let successGreen = Color(hex: 0x039855)
    static let successText = Color(hex: 0x027A48)
    static let warning = Color(hex: 0xF79009)
    static let error = Color(hex: 0xD92D20)
    static let errorBorder = Color(hex: 0xFDA29B)
    static let white = Color.white

    /// `0 1px 2px rgba(16,24,40,0.05)` — the hairline drop shadow used on inputs/buttons.
    static let shadowXS = Color(hex: 0x101828, opacity: 0.05)
}
