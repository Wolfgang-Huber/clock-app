import SwiftUI

/// The Clark University tower clock: matte face, radial serif Romans (IIII at 4),
/// a ring of diamond minute marks, and flat black lance hands. No bricks, no stone.
/// Geometry matches the Clark branch of `docs/app.js`.
struct ClarkDial: DialStyle {
    static let id = "clark"
    static let displayName = "Clark"

    private static let romans = ["XII", "I", "II", "III", "IIII", "V", "VI", "VII", "VIII", "IX", "X", "XI"]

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
        let width = max(1.4, frame.radius * 0.016)
        context.stroke(
            Path(ellipseIn: frame.circle.insetBy(dx: width * 0.35, dy: width * 0.35)),
            with: .color(ink.marker.color.opacity(spec.isNight ? 0.85 : 1)),
            style: StrokeStyle(lineWidth: width)
        )
    }

    func drawMarkers(in context: inout GraphicsContext, rect: CGRect, spec: DialSpec) {
        let frame = ClarkFrame(rect)
        let ink = DialInk.resolve(spec)
        if let glow = ink.glow {
            var halo = context
            halo.addFilter(.blur(radius: frame.radius * 0.04))
            halo.opacity = 0.9
            diamonds(in: &halo, frame: frame, color: glow.color)
        }
        diamonds(in: &context, frame: frame, color: ink.marker.color)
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
        lance(in: &context, frame: frame, degrees: spec.angles.hour, length: 0.50, width: 0.105, tail: 0.17, color: hand, glow: glow, shadow: shadow)
        lance(in: &context, frame: frame, degrees: spec.angles.minute, length: 0.76, width: 0.078, tail: 0.19, color: hand, glow: glow, shadow: shadow)
        if spec.showSeconds {
            second(in: &context, frame: frame, degrees: spec.angles.second, color: spec.monochrome ? .white : ink.second.color, glow: glow)
        }
        hub(in: &context, frame: frame, color: hand, glow: glow, monochrome: spec.monochrome)
    }

    private func diamonds(in context: inout GraphicsContext, frame: ClarkFrame, color: Color) {
        for index in 0..<60 {
            let major = index % 5 == 0
            let dot = frame.radius * (major ? 0.014 : 0.0062)
            let dist = frame.radius * 0.908
            var mark = Path()
            mark.move(to: CGPoint(x: 0, y: -dist - dot))
            mark.addLine(to: CGPoint(x: dot * 0.82, y: -dist))
            mark.addLine(to: CGPoint(x: 0, y: -dist + dot))
            mark.addLine(to: CGPoint(x: -dot * 0.82, y: -dist))
            mark.closeSubpath()
            var spun = context
            spun.translateBy(x: frame.center.x, y: frame.center.y)
            spun.rotate(by: .degrees(Double(index) * 6))
            spun.fill(mark, with: .color(color))
        }
    }

    private func romans(in context: inout GraphicsContext, frame: ClarkFrame, color: Color) {
        let size = frame.radius * 0.23
        for hour in 0..<12 {
            let resolved = context.resolve(
                Text(Self.romans[hour])
                    .font(.system(size: size, weight: .bold, design: .serif))
                    .foregroundStyle(color)
            )
            var spun = context
            spun.translateBy(x: frame.center.x, y: frame.center.y)
            spun.rotate(by: .degrees(Double(hour) * 30))
            spun.translateBy(x: 0, y: -frame.radius * 0.62)
            spun.draw(resolved, at: .zero, anchor: .bottom)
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
        let chamfer = width * 0.22
        var path = Path()
        path.move(to: CGPoint(x: 0, y: -length))
        path.addLine(to: CGPoint(x: width * 0.5, y: -length + chamfer))
        path.addLine(to: CGPoint(x: width * 0.5, y: tail * 0.12))
        path.addLine(to: CGPoint(x: width * 0.34, y: tail))
        path.addLine(to: CGPoint(x: -width * 0.34, y: tail))
        path.addLine(to: CGPoint(x: -width * 0.5, y: tail * 0.12))
        path.addLine(to: CGPoint(x: -width * 0.5, y: -length + chamfer))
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

    private func hub(in context: inout GraphicsContext, frame: ClarkFrame, color: Color, glow: RGB?, monochrome: Bool) {
        let hub = frame.radius * 0.038
        let rect = CGRect(x: frame.center.x - hub, y: frame.center.y - hub, width: hub * 2, height: hub * 2)
        if let glow {
            var halo = context
            halo.addFilter(.blur(radius: frame.radius * 0.03))
            halo.fill(Path(ellipseIn: rect), with: .color(glow.color))
        }
        context.fill(Path(ellipseIn: rect), with: .color(color))
        if !monochrome {
            let pin = hub * 0.28
            let pinRect = CGRect(x: frame.center.x - pin, y: frame.center.y - pin, width: pin * 2, height: pin * 2)
            context.fill(Path(ellipseIn: pinRect), with: .color(Color(red: 0.54, green: 0.44, blue: 0.27)))
        }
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
