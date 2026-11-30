import SwiftUI

/// The Clark University tower clock. Numerals are the traced I, V, and X from the
/// tower face, composed into the twelve hours. Hands and the mark radius match v4.
struct ClarkDial: DialStyle {
    static let id = "clark"
    static let displayName = "Clark"

    private static let parts: [[TowerKind]] = [
        [.x, .i, .i], [.i], [.i, .i], [.i, .i, .i], [.i, .i, .i, .i],
        [.v], [.v, .i], [.v, .i, .i], [.v, .i, .i, .i],
        [.i, .x], [.x], [.x, .i]
    ]
    private static let numeralCap: CGFloat = 0.17
    private static let numeralCenter: CGFloat = 0.74

    func drawFace(in context: inout GraphicsContext, rect: CGRect, spec: DialSpec) {
        let frame = ClarkFrame(rect)
        let ink = DialInk.resolve(spec)
        if spec.monochrome {
            context.stroke(
                Path(ellipseIn: frame.circle),
                with: .color(.white),
                style: StrokeStyle(lineWidth: max(1.5, frame.radius * 0.02))
            )
            return
        }
        context.fill(Path(ellipseIn: frame.circle), with: .color(ink.dial.color))
    }

    func drawMarkers(in context: inout GraphicsContext, rect: CGRect, spec: DialSpec) {
        let frame = ClarkFrame(rect)
        let ink = DialInk.resolve(spec)
        if let glow = ink.glow {
            var halo = context
            halo.addFilter(.blur(radius: frame.radius * 0.04))
            halo.opacity = 0.9
            squares(in: &halo, frame: frame, color: glow.color)
        }
        squares(in: &context, frame: frame, color: ink.marker.color)
    }

    func drawNumerals(in context: inout GraphicsContext, rect: CGRect, spec: DialSpec) {
        let frame = ClarkFrame(rect)
        guard frame.radius >= 36 else { return }
        let ink = DialInk.resolve(spec)
        let color = spec.monochrome ? Color.white : ink.marker.color
        if let glow = ink.glow, !spec.monochrome {
            var halo = context
            halo.addFilter(.blur(radius: frame.radius * 0.035))
            romans(in: &halo, frame: frame, color: glow.color)
        }
        romans(in: &context, frame: frame, color: color)
    }

    func drawHands(in context: inout GraphicsContext, rect: CGRect, spec: DialSpec) {
        let frame = ClarkFrame(rect)
        let ink = DialInk.resolve(spec)
        let hand = spec.monochrome ? Color.white : ink.hand.color
        let glow = spec.monochrome ? nil : ink.glow
        let shadow = spec.isNight || spec.monochrome ? nil : ClarkShadow(dx: frame.radius * 0.012, dy: frame.radius * 0.02, blur: frame.radius * 0.018)
        lance(in: &context, frame: frame, degrees: spec.angles.hour, length: 0.55, width: 0.05, tail: 0.045, color: hand, glow: glow, shadow: shadow)
        lance(in: &context, frame: frame, degrees: spec.angles.minute, length: 0.82, width: 0.04, tail: 0.04, color: hand, glow: glow, shadow: shadow)
        if spec.showSeconds {
            second(in: &context, frame: frame, degrees: spec.angles.second, color: spec.monochrome ? .white : ink.second.color, glow: glow)
        }
        hub(in: &context, frame: frame, color: hand, glow: glow)
    }

    private func squares(in context: inout GraphicsContext, frame: ClarkFrame, color: Color) {
        for index in 0..<60 {
            let major = index % 5 == 0
            let side = frame.radius * (major ? 0.03 : 0.022)
            let dist = frame.radius * 0.95
            var mark = Path()
            mark.move(to: CGPoint(x: 0, y: -dist - side / 2))
            mark.addLine(to: CGPoint(x: side / 2, y: -dist))
            mark.addLine(to: CGPoint(x: 0, y: -dist + side / 2))
            mark.addLine(to: CGPoint(x: -side / 2, y: -dist))
            mark.closeSubpath()
            var spun = context
            spun.translateBy(x: frame.center.x, y: frame.center.y)
            spun.rotate(by: .degrees(Double(index) * 6))
            spun.fill(mark, with: .color(color))
        }
    }

    private func romans(in context: inout GraphicsContext, frame: ClarkFrame, color: Color) {
        let cap = frame.radius * Self.numeralCap
        let baseline = frame.radius * (Self.numeralCenter - Self.numeralCap / 2)
        for hour in 0..<12 {
            let layout = TowerGlyph.layout(Self.parts[hour])
            var spun = context
            spun.translateBy(x: frame.center.x, y: frame.center.y)
            spun.rotate(by: .degrees(Double(hour) * 30))
            spun.translateBy(x: 0, y: -baseline)
            for item in layout {
                var shifted = spun
                shifted.translateBy(x: item.shift * cap, y: 0)
                for ring in item.kind.rings {
                    var path = Path()
                    for (index, point) in ring.enumerated() {
                        let plotted = CGPoint(x: point.x * cap, y: -point.y * cap)
                        if index == 0 { path.move(to: plotted) } else { path.addLine(to: plotted) }
                    }
                    path.closeSubpath()
                    shifted.fill(path, with: .color(color))
                }
            }
        }
    }

    private func lance(
        in context: inout GraphicsContext,
        frame: ClarkFrame,
        degrees: Double,
        length: CGFloat,
        width: CGFloat,
        tail: CGFloat,
        color: Color,
        glow: RGB?,
        shadow: ClarkShadow?
    ) {
        let path = lancePath(length: length * frame.radius, width: width * frame.radius, tail: tail * frame.radius)
        if let shadow {
            var shade = context
            shade.translateBy(x: frame.center.x + shadow.dx, y: frame.center.y + shadow.dy)
            shade.rotate(by: .degrees(degrees))
            shade.addFilter(.blur(radius: shadow.blur))
            shade.opacity = 0.22
            shade.fill(path, with: .color(.black))
        }
        if let glow {
            var halo = context
            halo.translateBy(x: frame.center.x, y: frame.center.y)
            halo.rotate(by: .degrees(degrees))
            halo.addFilter(.blur(radius: frame.radius * 0.035))
            halo.opacity = 0.85
            halo.fill(path, with: .color(glow.color))
        }
        var solid = context
        solid.translateBy(x: frame.center.x, y: frame.center.y)
        solid.rotate(by: .degrees(degrees))
        solid.fill(path, with: .color(color))
    }

    private func lancePath(length: CGFloat, width: CGFloat, tail: CGFloat) -> Path {
        let blunt = max(width * 0.9, length * 0.08)
        var path = Path()
        path.move(to: CGPoint(x: 0, y: -length))
        path.addLine(to: CGPoint(x: width * 0.32, y: -length + blunt))
        path.addLine(to: CGPoint(x: width * 0.48, y: -length * 0.22))
        path.addLine(to: CGPoint(x: width * 0.50, y: 0))
        path.addLine(to: CGPoint(x: width * 0.32, y: tail))
        path.addLine(to: CGPoint(x: -width * 0.32, y: tail))
        path.addLine(to: CGPoint(x: -width * 0.50, y: 0))
        path.addLine(to: CGPoint(x: -width * 0.48, y: -length * 0.22))
        path.addLine(to: CGPoint(x: -width * 0.32, y: -length + blunt))
        path.closeSubpath()
        return path
    }

    private func second(in context: inout GraphicsContext, frame: ClarkFrame, degrees: Double, color: Color, glow: RGB?) {
        var line = Path()
        line.move(to: CGPoint(x: 0, y: frame.radius * 0.22))
        line.addLine(to: CGPoint(x: 0, y: -frame.radius * 0.78))
        var spun = context
        spun.translateBy(x: frame.center.x, y: frame.center.y)
        spun.rotate(by: .degrees(degrees))
        if let glow {
            spun.addFilter(.blur(radius: frame.radius * 0.025))
            spun.stroke(line, with: .color(glow.color), style: StrokeStyle(lineWidth: max(0.8, frame.radius * 0.012), lineCap: .round))
        }
        var sharp = context
        sharp.translateBy(x: frame.center.x, y: frame.center.y)
        sharp.rotate(by: .degrees(degrees))
        sharp.stroke(line, with: .color(color), style: StrokeStyle(lineWidth: max(0.8, frame.radius * 0.008), lineCap: .round))
    }

    private func hub(in context: inout GraphicsContext, frame: ClarkFrame, color: Color, glow: RGB?) {
        let hub = frame.radius * 0.025
        let rect = CGRect(x: frame.center.x - hub, y: frame.center.y - hub, width: hub * 2, height: hub * 2)
        if let glow {
            var halo = context
            halo.addFilter(.blur(radius: frame.radius * 0.03))
            halo.fill(Path(ellipseIn: rect), with: .color(glow.color))
        }
        context.fill(Path(ellipseIn: rect), with: .color(color))
    }
}

private struct ClarkShadow {
    var dx: CGFloat
    var dy: CGFloat
    var blur: CGFloat
}

private struct ClarkFrame {
    var center: CGPoint
    var radius: CGFloat

    init(_ rect: CGRect) {
        let side = min(rect.width, rect.height)
        radius = side * 0.5 * 0.975
        center = CGPoint(x: rect.midX, y: rect.midY)
    }

    var circle: CGRect {
        CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
    }
}

private enum TowerKind {
    case i, v, x

    var rings: [[CGPoint]] {
        switch self {
        case .i: return [TowerGlyph.i]
        case .v: return [TowerGlyph.v]
        case .x: return TowerGlyph.x
        }
    }
}

private enum TowerGlyph {
    static let stem: CGFloat = 0.15
    static let serif: CGFloat = 0.32
    static let serifThick: CGFloat = 0.055
    static let bracket: CGFloat = 0.05
    static let vHalf: CGFloat = 0.34
    static let vThick: CGFloat = 0.105
    static let vSerif: CGFloat = 0.06
    static let xHalf: CGFloat = 0.32
    static let xThick: CGFloat = 0.095
    static let xSerif: CGFloat = 0.08
    static let gap: CGFloat = 0.038

    static let i: [CGPoint] = {
        let s = stem / 2
        let w = serif / 2
        let t = serifThick
        let b = bracket
        return [
            CGPoint(x: -w, y: 0), CGPoint(x: w, y: 0), CGPoint(x: w, y: t),
            CGPoint(x: s, y: t + b), CGPoint(x: s, y: 1 - (t + b)),
            CGPoint(x: w, y: 1 - t), CGPoint(x: w, y: 1),
            CGPoint(x: -w, y: 1), CGPoint(x: -w, y: 1 - t),
            CGPoint(x: -s, y: 1 - (t + b)), CGPoint(x: -s, y: t + b),
            CGPoint(x: -w, y: t)
        ]
    }()

    static var v: [CGPoint] {
        let yTop = 1 - serifThick
        let yBot: CGFloat = 0.02
        let left = offset(x0: -vHalf, y0: yTop, x1: 0, y1: yBot, thick: vThick)
        let right = offset(x0: vHalf, y0: yTop, x1: 0, y1: yBot, thick: vThick)
        let serif = vSerif
        return [
            CGPoint(x: left.d.x - serif, y: 1),
            CGPoint(x: left.d.x - serif, y: yTop),
            left.d,
            CGPoint(x: 0, y: yBot - vThick * 0.15),
            right.a,
            CGPoint(x: right.a.x + serif, y: yTop),
            CGPoint(x: right.a.x + serif, y: 1),
            CGPoint(x: right.d.x, y: 1),
            right.d, right.c, left.b, left.a,
            CGPoint(x: left.a.x, y: 1)
        ]
    }

    static var x: [[CGPoint]] {
        let t = serifThick
        let fall = bar(x0: -xHalf, y0: 1 - t, x1: xHalf, y1: t, thick: xThick)
        let rise = bar(x0: -xHalf, y0: t, x1: xHalf, y1: 1 - t, thick: xThick)
        return [fall, rise, cap(x: -xHalf, y: 1, dir: -1), cap(x: xHalf, y: 0, dir: 1), cap(x: -xHalf, y: 0, dir: 1), cap(x: xHalf, y: 1, dir: -1)]
    }

    static func bar(x0: CGFloat, y0: CGFloat, x1: CGFloat, y1: CGFloat, thick: CGFloat) -> [CGPoint] {
        let quad = offset(x0: x0, y0: y0, x1: x1, y1: y1, thick: thick)
        return [quad.a, quad.b, quad.c, quad.d]
    }

    static func cap(x: CGFloat, y: CGFloat, dir: CGFloat) -> [CGPoint] {
        let half = xSerif / 2
        return [
            CGPoint(x: x - half, y: y),
            CGPoint(x: x + half, y: y),
            CGPoint(x: x + half, y: y + dir * serifThick),
            CGPoint(x: x - half, y: y + dir * serifThick)
        ]
    }

    struct Quad {
        var a, b, c, d: CGPoint
    }

    static func offset(x0: CGFloat, y0: CGFloat, x1: CGFloat, y1: CGFloat, thick: CGFloat) -> Quad {
        let dx = x1 - x0
        let dy = y1 - y0
        let len = max(1e-6, hypot(dx, dy))
        let px = (-dy / len) * (thick / 2)
        let py = (dx / len) * (thick / 2)
        return Quad(
            a: CGPoint(x: x0 + px, y: y0 + py),
            b: CGPoint(x: x1 + px, y: y1 + py),
            c: CGPoint(x: x1 - px, y: y1 - py),
            d: CGPoint(x: x0 - px, y: y0 - py)
        )
    }

    struct Placed {
        var kind: TowerKind
        var shift: CGFloat
    }

    static func layout(_ parts: [TowerKind]) -> [Placed] {
        var cursor: CGFloat = 0
        var placed: [(TowerKind, CGFloat)] = []
        for kind in parts {
            let bounds = boundsOf(kind)
            placed.append((kind, cursor - bounds.0))
            cursor += bounds.1 - bounds.0 + gap
        }
        let width = cursor - gap
        return placed.map { Placed(kind: $0.0, shift: $0.1 - width / 2) }
    }

    static func boundsOf(_ kind: TowerKind) -> (CGFloat, CGFloat) {
        var left = CGFloat.greatestFiniteMagnitude
        var right = -CGFloat.greatestFiniteMagnitude
        for ring in kind.rings {
            for point in ring {
                left = min(left, point.x)
                right = max(right, point.x)
            }
        }
        return (left, right)
    }
}
