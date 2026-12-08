import SwiftUI

/// A vector icon drawn from SVG-style layers inside a viewBox (default 24×24),
/// the same way the prototype's inline `<svg>` icons are built.
struct VectorIcon: View {
    struct Layer {
        enum Paint {
            case fill(Color)
            case stroke(Color, CGFloat, [CGFloat])
        }
        let path: Path
        let paint: Paint
    }

    var viewBox = CGSize(width: 24, height: 24)
    var width: CGFloat
    var height: CGFloat
    let layers: [Layer]

    var body: some View {
        Canvas { ctx, size in
            ctx.scaleBy(x: size.width / viewBox.width, y: size.height / viewBox.height)
            for layer in layers {
                switch layer.paint {
                case .fill(let color):
                    ctx.fill(layer.path, with: .color(color))
                case .stroke(let color, let lineWidth, let dash):
                    ctx.stroke(
                        layer.path,
                        with: .color(color),
                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round, dash: dash)
                    )
                }
            }
        }
        .frame(width: width, height: height)
        .accessibilityHidden(true)
    }
}

enum Icons {
    typealias Layer = VectorIcon.Layer

    // MARK: building blocks

    private static func p(_ d: String) -> Path { SVGPath.parse(d) }

    private static func circle(_ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2))
    }

    private static func rect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, rx: CGFloat) -> Path {
        Path(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerRadius: rx)
    }

    private static func stroke(_ path: Path, _ color: Color, _ width: CGFloat = 1.6, dash: [CGFloat] = []) -> Layer {
        Layer(path: path, paint: .stroke(color, width, dash))
    }

    private static func fill(_ path: Path, _ color: Color) -> Layer {
        Layer(path: path, paint: .fill(color))
    }

    private static func icon(_ size: CGFloat, _ layers: [Layer]) -> VectorIcon {
        VectorIcon(width: size, height: size, layers: layers)
    }

    // MARK: navigation

    static func chevronLeft(size: CGFloat = 24, color: Color = Palette.textHeader) -> VectorIcon {
        icon(size, [stroke(p("M15 6l-6 6 6 6"), color, 2)])
    }

    static func chevronUp(size: CGFloat = 20, color: Color = Palette.text900) -> VectorIcon {
        icon(size, [stroke(p("M6 15l6-6 6 6"), color, 2)])
    }

    static func chevronDown(size: CGFloat = 16, color: Color = Palette.bluePrimary) -> VectorIcon {
        icon(size, [stroke(p("M6 9l6 6 6-6"), color, 2)])
    }

    static func search(size: CGFloat = 18, color: Color = Palette.borderInput) -> VectorIcon {
        icon(size, [
            stroke(circle(11, 11, 7), color),
            stroke(p("M20 20l-3.5-3.5"), color)
        ])
    }

    static func mic(size: CGFloat = 18, color: Color = Color(hex: 0x363F72)) -> VectorIcon {
        icon(size, [
            stroke(rect(9, 3, 6, 11, rx: 3), color),
            stroke(p("M5 11a7 7 0 0 0 14 0M12 18v3M9 21h6"), color)
        ])
    }

    static func cart(size: CGFloat = 22, color: Color = Palette.text600) -> VectorIcon {
        icon(size, [
            stroke(p("M3 4h2l2.4 12.2a2 2 0 0 0 2 1.6h7.7a2 2 0 0 0 2-1.5L21 8H6"), color),
            fill(circle(10, 20.5, 1.2), color),
            stroke(circle(10, 20.5, 1.2), color),
            fill(circle(17.5, 20.5, 1.2), color),
            stroke(circle(17.5, 20.5, 1.2), color)
        ])
    }

    // MARK: product pills

    static func shield(size: CGFloat = 12, color: Color = Palette.textHeader) -> VectorIcon {
        icon(size, [stroke(p("M12 2l8 3v6c0 5-3.5 9-8 11-4.5-2-8-6-8-11V5z"), color, 1.8)])
    }

    static func zap(size: CGFloat = 12, color: Color = Palette.textHeader) -> VectorIcon {
        icon(size, [stroke(p("M13 2 4 14h7l-1 8 9-12h-7z"), color, 1.8)])
    }

    static func globe(size: CGFloat = 12, color: Color = Palette.textHeader) -> VectorIcon {
        icon(size, [
            stroke(circle(12, 12, 9), color, 1.8),
            stroke(p("M3 12h18M12 3a14 14 0 0 1 0 18M12 3a14 14 0 0 0 0 18"), color, 1.8)
        ])
    }

    // MARK: tags & badges

    static func tagSolid(size: CGFloat = 12, color: Color = .white) -> VectorIcon {
        icon(size, [fill(p("M21.41 11.58 12.41 2.58A2 2 0 0 0 11 2H4a2 2 0 0 0-2 2v7a2 2 0 0 0 .59 1.42l9 9a2 2 0 0 0 2.82 0l7-7a2 2 0 0 0 0-2.84zM6.5 7A1.5 1.5 0 1 1 8 5.5 1.5 1.5 0 0 1 6.5 7z"), color)])
    }

    static func tagOutline(size: CGFloat = 16, color: Color = Color(hex: 0x7E7E7E)) -> VectorIcon {
        icon(size, [fill(p("M21.41 11.58 12.41 2.58A2 2 0 0 0 11 2H4a2 2 0 0 0-2 2v7a2 2 0 0 0 .59 1.42l9 9a2 2 0 0 0 2.82 0l7-7a2 2 0 0 0 0-2.84zM13 20.01 4 11V4h7l9 9zM6.5 5A1.5 1.5 0 1 0 8 6.5 1.5 1.5 0 0 0 6.5 5z"), color)])
    }

    static func award(size: CGFloat = 12, color: Color = .white) -> VectorIcon {
        icon(size, [
            stroke(circle(12, 9, 6), color, 2),
            stroke(p("M8.5 14 7 22l5-3 5 3-1.5-8"), color, 2)
        ])
    }

    // MARK: status

    static func check(size: CGFloat = 16, color: Color = Palette.bluePrimary, lineWidth: CGFloat = 2.4) -> VectorIcon {
        icon(size, [stroke(p("M5 12.5l4.2 4.2L19 7"), color, lineWidth)])
    }

    static func checkCircle(size: CGFloat = 24, color: Color) -> VectorIcon {
        icon(size, [
            fill(circle(12, 12, 9), color),
            stroke(p("M7.5 12.5l3 3 6-7"), .white, 2.2)
        ])
    }

    static func helpCircle(size: CGFloat = 20, color: Color = Palette.text500) -> VectorIcon {
        icon(size, [
            stroke(circle(12, 12, 9), color),
            stroke(p("M9.5 9.5a2.5 2.5 0 1 1 3.6 2.3c-.7.4-1.1 1-1.1 1.7v.5M12 17v.1"), color)
        ])
    }

    static func xMark(size: CGFloat = 16, color: Color = Palette.borderFilled) -> VectorIcon {
        icon(size, [stroke(p("M6 6l12 12M18 6 6 18"), color, 2)])
    }

    static func plus(size: CGFloat = 16, color: Color = Palette.bluePrimary) -> VectorIcon {
        icon(size, [stroke(p("M12 5v14M5 12h14"), color, 2)])
    }

    static func infoCircle(size: CGFloat = 16, color: Color = Palette.borderFilled) -> VectorIcon {
        icon(size, [
            stroke(circle(12, 12, 9), color),
            stroke(p("M12 8h.01"), color),
            stroke(p("M12 12v4"), color)
        ])
    }

    static func alertCircle(size: CGFloat = 24, color: Color = Palette.error) -> VectorIcon {
        icon(size, [
            stroke(circle(12, 12, 9), color, 1.8),
            stroke(p("M12 7.5v5.5"), color, 1.8),
            stroke(p("M12 16.5h.01"), color, 1.8)
        ])
    }

    static func clock(size: CGFloat = 16, color: Color = Palette.text500) -> VectorIcon {
        icon(size, [
            stroke(circle(12, 12, 9), color),
            stroke(p("M12 7v5l3 2"), color)
        ])
    }

    /// Stand-in for the prototype's remote "Safe Checkout" SVG (a Cloudinary
    /// asset that `AsyncImage` can't decode): a green shield with a tick.
    static func safeCheckout(size: CGFloat = 20) -> VectorIcon {
        icon(size, [
            fill(p("M12 2l8 3v6c0 5-3.5 9-8 11-4.5-2-8-6-8-11V5z"), Palette.successGreen),
            stroke(p("M8.5 12l2.5 2.5 4.5-5"), .white, 2)
        ])
    }

    // MARK: brand

    static func mastercard() -> VectorIcon {
        VectorIcon(viewBox: CGSize(width: 20, height: 14), width: 20, height: 14, layers: [
            fill(circle(7, 7, 6), Color(hex: 0xEB001B)),
            fill(circle(13, 7, 6), Color(hex: 0xF79E1B)),
            fill(p("M10 2.4a6 6 0 0 1 0 9.2 6 6 0 0 1 0-9.2z"), Color(hex: 0xFF5F00))
        ])
    }
}
