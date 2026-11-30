import SwiftUI

/// The Clark University tower clock. Numerals are vector glyphs with one serif
/// bar across each numeral. Hands are a matte charcoal prism.
struct ClarkDial: DialStyle {
    static let id = "clark"
    static let displayName = "Clark"

    private static let numeralCap: CGFloat = 0.24
    private static let numeralCenter: CGFloat = 0.785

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
        let hand = spec.monochrome ? RGB(hex: 0xFFFFFF) : ink.hand
        let glow = spec.monochrome ? nil : ink.glow
        let shadow = spec.isNight || spec.monochrome ? nil : ClarkShadow(dx: frame.radius * 0.02, dy: frame.radius * 0.032, blur: frame.radius * 0.034)
        lance(in: &context, frame: frame, degrees: spec.angles.hour, length: 0.58, width: 0.086, tail: 0.20, color: hand, glow: glow, shadow: shadow)
        lance(in: &context, frame: frame, degrees: spec.angles.minute, length: 0.80, width: 0.086, tail: 0.20, color: hand, glow: glow, shadow: shadow)
        rivets(in: &context, frame: frame, degrees: spec.angles.minute)
        if spec.showSeconds {
            second(in: &context, frame: frame, degrees: spec.angles.second, color: spec.monochrome ? .white : ink.second.color, glow: glow)
        }
        nut(in: &context, frame: frame)
    }

    private func squares(in context: inout GraphicsContext, frame: ClarkFrame, color: Color) {
        for index in 0..<60 {
            let major = index % 5 == 0
            let side = frame.radius * (major ? 0.022 : 0.015)
            let dist = frame.radius * 0.962
            var mark = Path()
            if major {
                mark.move(to: CGPoint(x: 0, y: -dist - side / 2))
                mark.addLine(to: CGPoint(x: side / 2, y: -dist))
                mark.addLine(to: CGPoint(x: 0, y: -dist + side / 2))
                mark.addLine(to: CGPoint(x: -side / 2, y: -dist))
                mark.closeSubpath()
            } else {
                mark.addRect(CGRect(x: -side / 2, y: -dist - side / 2, width: side, height: side))
            }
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
            var spun = context
            spun.translateBy(x: frame.center.x, y: frame.center.y)
            spun.rotate(by: .degrees(Double(hour) * 30))
            spun.translateBy(x: 0, y: -baseline)
            for ring in ClarkVectors.numeral(hour) {
                var path = Path()
                for (index, point) in ring.enumerated() {
                    let plotted = CGPoint(x: point.x * cap, y: -point.y * cap)
                    if index == 0 { path.move(to: plotted) } else { path.addLine(to: plotted) }
                }
                path.closeSubpath()
                spun.fill(path, with: .color(color))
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
        color: RGB,
        glow: RGB?,
        shadow: ClarkShadow?
    ) {
        let L = length * frame.radius
        let W = width * frame.radius
        let T = tail * frame.radius
        let body = lancePath(length: L, width: W, tail: T)
        let theta = degrees * .pi / 180
        let lightOnLeft = -cos(theta) * -0.55 + -sin(theta) * -0.84 > 0
        let darkMetal = color.luminance < 0.4
        let light = darkMetal ? RGB(hex: 0x2A2C2E) : color.mixed(toward: RGB(hex: 0xFFFFFF), amount: 0.1)
        let dark = darkMetal ? RGB(hex: 0x1A1B1C) : color.mixed(toward: RGB(hex: 0x000000), amount: 0.16)
        let ridge = darkMetal ? RGB(hex: 0x3C3E40) : color.mixed(toward: RGB(hex: 0xFFFFFF), amount: 0.18)
        if let shadow {
            var shade = context
            shade.translateBy(x: frame.center.x + shadow.dx, y: frame.center.y + shadow.dy)
            shade.rotate(by: .degrees(degrees))
            shade.addFilter(.blur(radius: shadow.blur))
            shade.opacity = 0.55
            shade.fill(body, with: .color(RGB(hex: 0xC5C9CD).color))
        }
        if let glow {
            var halo = context
            halo.translateBy(x: frame.center.x, y: frame.center.y)
            halo.rotate(by: .degrees(degrees))
            halo.addFilter(.blur(radius: frame.radius * 0.03))
            halo.opacity = 0.7
            halo.fill(body, with: .color(glow.color))
        }
        func face(_ side: CGFloat, _ tone: RGB) {
            var spun = context
            spun.translateBy(x: frame.center.x, y: frame.center.y)
            spun.rotate(by: .degrees(degrees))
            let half = prismHalf(length: L, width: W, tail: T, side: side)
            let lifted = tone.mixed(toward: RGB(hex: 0xFFFFFF), amount: 0.05)
            spun.fill(
                half,
                with: .linearGradient(
                    Gradient(colors: [lifted.color, tone.color]),
                    startPoint: CGPoint(x: 0, y: 0),
                    endPoint: CGPoint(x: side * W / 2, y: 0)
                )
            )
        }
        face(lightOnLeft ? -1 : 1, light)
        face(lightOnLeft ? 1 : -1, dark)
        var edge = context
        edge.translateBy(x: frame.center.x, y: frame.center.y)
        edge.rotate(by: .degrees(degrees))
        let ridgeW = W * 0.09
        let taper = L * 0.14
        var ridgePath = Path()
        ridgePath.move(to: CGPoint(x: 0, y: -L))
        ridgePath.addLine(to: CGPoint(x: ridgeW / 2, y: -L + taper))
        ridgePath.addLine(to: CGPoint(x: ridgeW / 2, y: T))
        ridgePath.addLine(to: CGPoint(x: -ridgeW / 2, y: T))
        ridgePath.addLine(to: CGPoint(x: -ridgeW / 2, y: -L + taper))
        ridgePath.closeSubpath()
        edge.fill(ridgePath, with: .color(ridge.color))
    }

    private func prismHalf(length: CGFloat, width: CGFloat, tail: CGFloat, side: CGFloat) -> Path {
        let taper = length * 0.14
        var path = Path()
        path.move(to: CGPoint(x: 0, y: -length))
        path.addLine(to: CGPoint(x: side * width / 2, y: -length + taper))
        path.addLine(to: CGPoint(x: side * width / 2, y: tail))
        path.addLine(to: CGPoint(x: 0, y: tail))
        path.closeSubpath()
        return path
    }

    private func lancePath(length: CGFloat, width: CGFloat, tail: CGFloat) -> Path {
        let taper = length * 0.14
        var path = Path()
        path.move(to: CGPoint(x: 0, y: -length))
        path.addLine(to: CGPoint(x: width / 2, y: -length + taper))
        path.addLine(to: CGPoint(x: width / 2, y: tail))
        path.addLine(to: CGPoint(x: -width / 2, y: tail))
        path.addLine(to: CGPoint(x: -width / 2, y: -length + taper))
        path.closeSubpath()
        return path
    }

    private func rivets(in context: inout GraphicsContext, frame: ClarkFrame, degrees: Double) {
        var spun = context
        spun.translateBy(x: frame.center.x, y: frame.center.y)
        spun.rotate(by: .degrees(degrees))
        let dot = frame.radius * 0.0042
        for distance in [0.058, 0.098, -0.064] {
            let y = -CGFloat(distance) * frame.radius
            spun.fill(
                Path(ellipseIn: CGRect(x: -dot, y: y - dot, width: dot * 2, height: dot * 2)),
                with: .color(RGB(hex: 0x141516).color)
            )
        }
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

    private func nut(in context: inout GraphicsContext, frame: ClarkFrame) {
        let nut = frame.radius * 0.016
        let center = frame.center
        var shade = context
        shade.translateBy(x: frame.radius * 0.005, y: frame.radius * 0.008)
        shade.fill(
            Path(ellipseIn: CGRect(x: center.x - nut * 0.95, y: center.y - nut * 0.8, width: nut * 1.9, height: nut * 1.6)),
            with: .color(.black.opacity(0.28))
        )
        let rect = CGRect(x: center.x - nut, y: center.y - nut, width: nut * 2, height: nut * 2)
        context.fill(
            Path(ellipseIn: rect),
            with: .radialGradient(
                Gradient(colors: [
                    RGB(hex: 0xF7F8F9).color,
                    RGB(hex: 0xC5C8CC).color,
                    RGB(hex: 0x7E8388).color
                ]),
                center: CGPoint(x: center.x - nut * 0.35, y: center.y - nut * 0.42),
                startRadius: nut * 0.08,
                endRadius: nut
            )
        )
        context.stroke(
            Path(ellipseIn: rect),
            with: .color(RGB(hex: 0x5E646A).color),
            style: StrokeStyle(lineWidth: max(1, nut * 0.16))
        )
        let glint = nut * 0.56
        context.fill(
            Path(ellipseIn: CGRect(x: center.x - nut * 0.32 - glint / 2, y: center.y - nut * 0.36 - glint / 2, width: glint, height: glint)),
            with: .color(RGB(hex: 0xFFFFFF).color)
        )
    }
}

/// Vector Roman numerals in cap units. y is 0 at the inner edge and 1 at the outer edge.
private enum ClarkVectors {
    static let stem = 0.13
    static let hair = 0.035
    static let thick = 0.13
    static let bar = 0.045
    static let gap = 0.028
    static let over = 0.04
    static let vHalf = 0.34
    static let xHalf = 0.32
    static let wedge = 0.06

    private static let parts: [[Character]] = [
        ["X", "I", "I"], ["I"], ["I", "I"], ["I", "I", "I"], ["I", "I", "I", "I"],
        ["V"], ["V", "I"], ["V", "I", "I"], ["V", "I", "I", "I"],
        ["I", "X"], ["X"], ["X", "I"]
    ]

    static func numeral(_ hour: Int) -> [[CGPoint]] {
        var placed: [(polys: [[CGPoint]], left: CGFloat, right: CGFloat, apex: CGFloat?, kind: Character)] = []
        var cursor: CGFloat = 0
        for part in parts[hour] {
            let piece = part == "I" ? eye(0) : part == "V" ? vee(0) : ex(0)
            let shift = cursor - piece.left
            placed.append((
                piece.polys.map { $0.map { CGPoint(x: $0.x + shift, y: $0.y) } },
                piece.left + shift,
                piece.right + shift,
                piece.apex.map { $0 + shift },
                part
            ))
            cursor = piece.right + shift + gap
        }
        let inkLeft = placed.map(\.left).min() ?? 0
        let inkRight = placed.map(\.right).max() ?? 0
        let left = inkLeft - over
        let right = inkRight + over
        var polys = placed.flatMap(\.polys)
        polys.append(rect(left, right, 1 - bar, 1))
        let bottomLeft = placed[0].kind == "V" ? (placed[0].apex ?? left) - 0.1 : left
        polys.append(rect(bottomLeft, right, 0, bar))
        let mid = (left + right) / 2
        return polys.map { $0.map { CGPoint(x: $0.x - mid, y: $0.y) } }
    }

    private static func eye(_ x: CGFloat) -> (polys: [[CGPoint]], left: CGFloat, right: CGFloat, apex: CGFloat?) {
        let half = stem / 2
        return ([rect(x - half, x + half, 0, 1)], x - half, x + half, nil)
    }

    private static func vee(_ apex: CGFloat) -> (polys: [[CGPoint]], left: CGFloat, right: CGFloat, apex: CGFloat?) {
        let y0 = bar * 0.4
        let y1 = 1 - bar * 0.4
        return ([
            stroke(apex, y0, apex - vHalf, y1, thick),
            stroke(apex, y0, apex + vHalf, y1, hair)
        ], apex - vHalf, apex + vHalf, apex)
    }

    private static func ex(_ center: CGFloat) -> (polys: [[CGPoint]], left: CGFloat, right: CGFloat, apex: CGFloat?) {
        let y0 = bar * 0.4
        let y1 = 1 - bar * 0.4
        let left = center - xHalf
        let right = center + xHalf
        return ([
            stroke(left, y1, right, y0, thick),
            stroke(right, y1, left, y0, hair)
        ], left, right, nil)
    }

    private static func wedged(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
        CGPoint(x: x * (1 + wedge * (y - 0.5)), y: y)
    }

    private static func stroke(_ x0: CGFloat, _ y0: CGFloat, _ x1: CGFloat, _ y1: CGFloat, _ width: CGFloat) -> [CGPoint] {
        let a = wedged(x0, y0)
        let b = wedged(x1, y1)
        let dx = b.x - a.x
        let dy = b.y - a.y
        let len = max(0.0001, hypot(dx, dy))
        let nx = (-dy / len) * width * 0.5
        let ny = (dx / len) * width * 0.5
        return [
            CGPoint(x: a.x + nx, y: a.y + ny),
            CGPoint(x: b.x + nx, y: b.y + ny),
            CGPoint(x: b.x - nx, y: b.y - ny),
            CGPoint(x: a.x - nx, y: a.y - ny)
        ]
    }

    private static func rect(_ x0: CGFloat, _ x1: CGFloat, _ y0: CGFloat, _ y1: CGFloat) -> [CGPoint] {
        [wedged(x0, y0), wedged(x1, y0), wedged(x1, y1), wedged(x0, y1)]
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
    static let stem: CGFloat = 0.19
    static let serif: CGFloat = 0.28
    static let serifThick: CGFloat = 0.05
    static let bracket: CGFloat = 0.02
    static let vHalf: CGFloat = 0.26
    static let vThick: CGFloat = 0.16
    static let vSerif: CGFloat = 0.028
    static let xHalf: CGFloat = 0.27
    static let xThick: CGFloat = 0.15
    static let xSerif: CGFloat = 0.06
    static let gap: CGFloat = 0.022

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
