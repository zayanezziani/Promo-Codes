import SwiftUI

/// Timing curves lifted from the prototype's CSS transitions.
enum Motion {
    /// Screen push / Add Promo slide-in — `transform 360ms cubic-bezier(.2,.8,.2,1)`.
    static let slide = Animation.timingCurve(0.2, 0.8, 0.2, 1, duration: 0.36)
    /// Toast drop-in — `transform 320ms cubic-bezier(.2,.8,.2,1)`.
    static let toast = Animation.timingCurve(0.2, 0.8, 0.2, 1, duration: 0.32)
    /// Input / checkbox / choice-row state changes — `220ms cubic-bezier(0.16, 1, 0.3, 1)`.
    static let easeOut = Animation.timingCurve(0.16, 1, 0.3, 1, duration: 0.22)
    /// FLIP list motion when a typed code is added — `360ms` ease-out.
    static let flip = Animation.timingCurve(0.16, 1, 0.3, 1, duration: 0.36)
    /// Applied-code highlight fade — `background-color 360ms ease`.
    static let highlight = Animation.easeInOut(duration: 0.36)
    /// Tile / button colour changes — `200ms ease`.
    static let tap = Animation.easeInOut(duration: 0.2)
}

/// Subtle press feedback for custom-styled buttons.
struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

/// Rounded rect with per-corner radii that supports `strokeBorder`.
struct Corners: InsettableShape {
    var topLeading: CGFloat = 0
    var topTrailing: CGFloat = 0
    var bottomLeading: CGFloat = 0
    var bottomTrailing: CGFloat = 0
    var insetAmount: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        let r = rect.insetBy(dx: insetAmount, dy: insetAmount)
        let radii = RectangleCornerRadii(
            topLeading: max(0, topLeading - insetAmount),
            bottomLeading: max(0, bottomLeading - insetAmount),
            bottomTrailing: max(0, bottomTrailing - insetAmount),
            topTrailing: max(0, topTrailing - insetAmount)
        )
        return Path(roundedRect: r, cornerRadii: radii, style: .circular)
    }

    func inset(by amount: CGFloat) -> Corners {
        var copy = self
        copy.insetAmount += amount
        return copy
    }
}
