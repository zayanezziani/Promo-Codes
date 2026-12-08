import SwiftUI

/// Minimal SVG path-data parser (M L H V C S Q T A Z, absolute and relative)
/// so the prototype's icon paths can be drawn verbatim.
enum SVGPath {
    private enum Token {
        case command(Character)
        case number(CGFloat)
    }

    static func parse(_ d: String) -> Path {
        let tokens = tokenize(d)
        var path = Path()
        var idx = 0
        var current = CGPoint.zero
        var subpathStart = CGPoint.zero
        var lastCubicControl: CGPoint?
        var lastQuadControl: CGPoint?

        func hasNumber() -> Bool {
            guard idx < tokens.count else { return false }
            if case .number = tokens[idx] { return true }
            return false
        }
        func number() -> CGFloat {
            guard idx < tokens.count else { return 0 }
            defer { idx += 1 }
            if case .number(let v) = tokens[idx] { return v }
            return 0
        }
        func point(relative: Bool) -> CGPoint {
            let base = relative ? current : .zero
            let x = number()
            let y = number()
            return CGPoint(x: base.x + x, y: base.y + y)
        }

        while idx < tokens.count {
            guard case .command(let cmd) = tokens[idx] else { idx += 1; continue }
            idx += 1
            let rel = cmd.isLowercase

            switch cmd.uppercased() {
            case "Z":
                path.closeSubpath()
                current = subpathStart
                lastCubicControl = nil
                lastQuadControl = nil

            case "M":
                var first = true
                repeat {
                    let p = point(relative: rel)
                    if first {
                        path.move(to: p)
                        subpathStart = p
                        first = false
                    } else {
                        path.addLine(to: p)
                    }
                    current = p
                } while hasNumber()
                lastCubicControl = nil
                lastQuadControl = nil

            case "L":
                repeat {
                    let p = point(relative: rel)
                    path.addLine(to: p)
                    current = p
                } while hasNumber()
                lastCubicControl = nil
                lastQuadControl = nil

            case "H":
                repeat {
                    let x = number() + (rel ? current.x : 0)
                    current = CGPoint(x: x, y: current.y)
                    path.addLine(to: current)
                } while hasNumber()
                lastCubicControl = nil
                lastQuadControl = nil

            case "V":
                repeat {
                    let y = number() + (rel ? current.y : 0)
                    current = CGPoint(x: current.x, y: y)
                    path.addLine(to: current)
                } while hasNumber()
                lastCubicControl = nil
                lastQuadControl = nil

            case "C":
                repeat {
                    let c1 = point(relative: rel)
                    let c2 = point(relative: rel)
                    let p = point(relative: rel)
                    path.addCurve(to: p, control1: c1, control2: c2)
                    lastCubicControl = c2
                    current = p
                } while hasNumber()
                lastQuadControl = nil

            case "S":
                repeat {
                    let c1 = lastCubicControl.map { CGPoint(x: 2 * current.x - $0.x, y: 2 * current.y - $0.y) } ?? current
                    let c2 = point(relative: rel)
                    let p = point(relative: rel)
                    path.addCurve(to: p, control1: c1, control2: c2)
                    lastCubicControl = c2
                    current = p
                } while hasNumber()
                lastQuadControl = nil

            case "Q":
                repeat {
                    let c = point(relative: rel)
                    let p = point(relative: rel)
                    path.addQuadCurve(to: p, control: c)
                    lastQuadControl = c
                    current = p
                } while hasNumber()
                lastCubicControl = nil

            case "T":
                repeat {
                    let c = lastQuadControl.map { CGPoint(x: 2 * current.x - $0.x, y: 2 * current.y - $0.y) } ?? current
                    let p = point(relative: rel)
                    path.addQuadCurve(to: p, control: c)
                    lastQuadControl = c
                    current = p
                } while hasNumber()
                lastCubicControl = nil

            case "A":
                repeat {
                    let rx = number()
                    let ry = number()
                    let rotation = number()
                    let largeArc = number() != 0
                    let sweep = number() != 0
                    let p = point(relative: rel)
                    addArc(to: &path, from: current, rx: rx, ry: ry, rotation: rotation, largeArc: largeArc, sweep: sweep, end: p)
                    current = p
                } while hasNumber()
                lastCubicControl = nil
                lastQuadControl = nil

            default:
                break
            }
        }
        return path
    }

    // MARK: - Tokenizer

    private static func tokenize(_ d: String) -> [Token] {
        var tokens: [Token] = []
        let chars = Array(d)
        var i = 0
        while i < chars.count {
            let c = chars[i]
            if c.isLetter && c != "e" && c != "E" {
                tokens.append(.command(c))
                i += 1
            } else if c == "-" || c == "+" || c == "." || c.isASCII && c.isNumber {
                var j = i
                var s = ""
                if chars[j] == "-" || chars[j] == "+" {
                    s.append(chars[j])
                    j += 1
                }
                var seenDot = false
                var seenExp = false
                while j < chars.count {
                    let ch = chars[j]
                    if ch.isASCII && ch.isNumber {
                        s.append(ch)
                        j += 1
                    } else if ch == "." && !seenDot && !seenExp {
                        seenDot = true
                        s.append(ch)
                        j += 1
                    } else if (ch == "e" || ch == "E") && !seenExp {
                        seenExp = true
                        s.append(ch)
                        j += 1
                        if j < chars.count && (chars[j] == "-" || chars[j] == "+") {
                            s.append(chars[j])
                            j += 1
                        }
                    } else {
                        break
                    }
                }
                tokens.append(.number(CGFloat(Double(s) ?? 0)))
                i = max(j, i + 1)
            } else {
                i += 1
            }
        }
        return tokens
    }

    // MARK: - Elliptical arc → cubic Béziers (SVG spec, appendix F.6)

    private static func addArc(
        to path: inout Path, from p0: CGPoint,
        rx rxIn: CGFloat, ry ryIn: CGFloat, rotation: CGFloat,
        largeArc: Bool, sweep: Bool, end p1: CGPoint
    ) {
        if p0 == p1 { return }
        var rx = abs(rxIn)
        var ry = abs(ryIn)
        if rx == 0 || ry == 0 {
            path.addLine(to: p1)
            return
        }

        let phi = rotation * .pi / 180
        let cosPhi = cos(phi)
        let sinPhi = sin(phi)

        let dx2 = (p0.x - p1.x) / 2
        let dy2 = (p0.y - p1.y) / 2
        let x1p = cosPhi * dx2 + sinPhi * dy2
        let y1p = -sinPhi * dx2 + cosPhi * dy2

        let lambda = (x1p * x1p) / (rx * rx) + (y1p * y1p) / (ry * ry)
        if lambda > 1 {
            let s = sqrt(lambda)
            rx *= s
            ry *= s
        }

        let rx2 = rx * rx
        let ry2 = ry * ry
        let numerator = max(0, rx2 * ry2 - rx2 * y1p * y1p - ry2 * x1p * x1p)
        let denominator = rx2 * y1p * y1p + ry2 * x1p * x1p
        var coef = denominator == 0 ? 0 : sqrt(numerator / denominator)
        if largeArc == sweep { coef = -coef }

        let cxp = coef * (rx * y1p / ry)
        let cyp = coef * -(ry * x1p / rx)
        let cx = cosPhi * cxp - sinPhi * cyp + (p0.x + p1.x) / 2
        let cy = sinPhi * cxp + cosPhi * cyp + (p0.y + p1.y) / 2

        func angle(_ ux: CGFloat, _ uy: CGFloat, _ vx: CGFloat, _ vy: CGFloat) -> CGFloat {
            atan2(ux * vy - uy * vx, ux * vx + uy * vy)
        }

        let ux = (x1p - cxp) / rx
        let uy = (y1p - cyp) / ry
        let vx = (-x1p - cxp) / rx
        let vy = (-y1p - cyp) / ry
        let theta1 = angle(1, 0, ux, uy)
        var delta = angle(ux, uy, vx, vy)
        if !sweep && delta > 0 { delta -= 2 * .pi }
        if sweep && delta < 0 { delta += 2 * .pi }

        let segments = max(1, Int(ceil(abs(delta) / (.pi / 2))))
        let step = delta / CGFloat(segments)
        let t = 4.0 / 3.0 * tan(step / 4)

        func map(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(
                x: cx + rx * cosPhi * x - ry * sinPhi * y,
                y: cy + rx * sinPhi * x + ry * cosPhi * y
            )
        }

        var theta = theta1
        for _ in 0..<segments {
            let cos1 = cos(theta)
            let sin1 = sin(theta)
            let theta2 = theta + step
            let cos2 = cos(theta2)
            let sin2 = sin(theta2)
            path.addCurve(
                to: map(cos2, sin2),
                control1: map(cos1 - t * sin1, sin1 + t * cos1),
                control2: map(cos2 + t * sin2, sin2 - t * cos2)
            )
            theta = theta2
        }
    }
}
