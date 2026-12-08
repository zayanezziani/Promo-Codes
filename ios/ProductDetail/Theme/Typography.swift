import SwiftUI
import UIKit
import CoreText

/// The prototype is set in Barlow (Google Fonts, SIL Open Font License).
///
/// `Fonts/Barlow-{Regular,Medium,SemiBold,Bold}.ttf` are bundled and registered
/// at launch. If a file is missing, that weight falls back to SF Pro.
enum Typography {
    /// The type scale. Every text style in the app uses one of these sizes.
    static let scale: Set<CGFloat> = [12, 14, 16, 18, 20, 24, 32, 40]

    static func registerBundledFonts() {
        var urls = Set<URL>()
        for ext in ["ttf", "otf"] {
            for url in Bundle.main.urls(forResourcesWithExtension: ext, subdirectory: nil) ?? [] { urls.insert(url) }
            for url in Bundle.main.urls(forResourcesWithExtension: ext, subdirectory: "Fonts") ?? [] { urls.insert(url) }
        }
        for url in urls {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }

    static func postScriptName(_ weight: Font.Weight) -> String {
        switch weight {
        case .medium: return "Barlow-Medium"
        case .semibold: return "Barlow-SemiBold"
        case .bold, .heavy, .black: return "Barlow-Bold"
        default: return "Barlow-Regular"
        }
    }

    static func uiWeight(_ weight: Font.Weight) -> UIFont.Weight {
        switch weight {
        case .medium: return .medium
        case .semibold: return .semibold
        case .bold: return .bold
        case .heavy: return .heavy
        case .black: return .black
        default: return .regular
        }
    }

    static func uiFont(_ size: CGFloat, _ weight: Font.Weight) -> UIFont {
        UIFont(name: postScriptName(weight), size: size)
            ?? .systemFont(ofSize: size, weight: uiWeight(weight))
    }

    static func font(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        assert(scale.contains(size), "\(size)pt is off the type scale \(scale.sorted())")
        let name = postScriptName(weight)
        if UIFont(name: name, size: size) != nil {
            return .custom(name, fixedSize: size)
        }
        return .system(size: size, weight: weight)
    }
}

/// Font + CSS-style line-height + letter-spacing in one modifier.
struct BarlowStyle: ViewModifier {
    let size: CGFloat
    let weight: Font.Weight
    let lineHeight: CGFloat?
    let tracking: CGFloat

    func body(content: Content) -> some View {
        let natural = Typography.uiFont(size, weight).lineHeight
        let extra = max(0, (lineHeight ?? natural) - natural)
        content
            .font(Typography.font(size, weight))
            .tracking(tracking)
            .lineSpacing(extra)
            .padding(.vertical, extra / 2)
    }
}

extension View {
    /// `.barlow(16, .semibold, lineHeight: 24)` ≈ `font: 600 16px/24px Barlow`.
    func barlow(_ size: CGFloat, _ weight: Font.Weight = .regular, lineHeight: CGFloat? = nil, tracking: CGFloat = 0) -> some View {
        modifier(BarlowStyle(size: size, weight: weight, lineHeight: lineHeight, tracking: tracking))
    }
}

@MainActor
func hideKeyboard() {
    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
}
