import SwiftUI

/// Timing curves lifted from the prototype's CSS transitions.
enum Motion {
    /// Screen push / Add Promo slide-in. iOS-sheet curve: very steep start, long settle,
    /// so 420ms still feels immediate.
    static let slide = Animation.timingCurve(0.32, 0.72, 0, 1, duration: 0.42)
    /// How far the covered screen drifts left under a push (iOS parallax).
    static let parallax: CGFloat = 0.3
    /// Dim laid over the covered screen during a push.
    static let coveredDim: Double = 0.08
    /// Toast drop-in: critically damped spring, no overshoot.
    static let toastIn = Animation.spring(duration: 0.4, bounce: 0)
    /// Toast exit: shorter and simpler than the entrance.
    static let toastOut = Animation.timingCurve(0.16, 1, 0.3, 1, duration: 0.2)
    /// Press feedback — felt, not seen.
    static let press = Animation.timingCurve(0.25, 0.46, 0.45, 0.94, duration: 0.15)
    /// Selection indicator moving between options (chip pill).
    static let select = Animation.spring(duration: 0.3, bounce: 0)
    /// Small "step complete" tick: a touch of bounce, since it is small and occasional.
    static let check = Animation.spring(duration: 0.35, bounce: 0.3)
    /// Loader ↔ content swap inside a promo card.
    static let swap = Animation.timingCurve(0.16, 1, 0.3, 1, duration: 0.24)
    /// Input / checkbox / choice-row state changes — `220ms cubic-bezier(0.16, 1, 0.3, 1)`.
    static let easeOut = Animation.timingCurve(0.16, 1, 0.3, 1, duration: 0.22)
    /// FLIP list motion when a typed code is added — `360ms` ease-out.
    static let flip = Animation.timingCurve(0.16, 1, 0.3, 1, duration: 0.36)
    /// Applied-code highlight fade — `background-color 360ms ease`.
    static let highlight = Animation.easeInOut(duration: 0.36)
    /// Tile / button colour changes — `200ms ease`.
    static let tap = Animation.easeInOut(duration: 0.2)
}

/// Press feedback for custom-styled buttons: a slight scale-down plus dim.
/// Large surfaces (tiles, rows) pass a scale closer to 1 so they don't visibly collapse.
struct PressableStyle: ButtonStyle {
    var scale: CGFloat = 0.97

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(Motion.press, value: configuration.isPressed)
    }
}

/// Horizontal "rejected" shake. Bump `attempts` to play it once.
struct Shake: GeometryEffect {
    var attempts: CGFloat
    var distance: CGFloat = 6
    var shakes: CGFloat = 3

    var animatableData: CGFloat {
        get { attempts }
        set { attempts = newValue }
    }

    func effectValue(size: CGSize) -> ProjectionTransform {
        // Fades out over the run so it settles instead of stopping dead.
        let progress = attempts - attempts.rounded(.down)
        let x = distance * (1 - progress) * sin(progress * .pi * 2 * shakes)
        return ProjectionTransform(CGAffineTransform(translationX: x, y: 0))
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
