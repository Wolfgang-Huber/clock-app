import SwiftUI

/// Meridian is the shipping dial: an enamel disc, radial batons, a longer noon index,
/// leaf hands, and a hollow second-hand counterweight.
/// Geometry matches `scripts/render_previews.py`.
struct MeridianDial: DialStyle {
    static let id = "meridian"
    static let displayName = "Meridian"

    func drawFace(in context: inout GraphicsContext, rect: CGRect, spec: DialSpec) {
        let frame = DialFrame(rect)
        let ink = DialInk.resolve(spec)
        if spec.monochrome {
            context.stroke(
                Path(ellipseIn: frame.circle),
                with: .color(.white.opacity(0.9)),
                style: StrokeStyle(lineWidth: max(1, frame.radius * 0.02))
            )
            return
        }

        var enamel = context
        enamel.clip(to: Path(ellipseIn: frame.circle))
        let steps = 28
        for index in stride(from: steps, through: 1, by: -1) {
            let t = CGFloat(index) / CGFloat(steps)
            let color = ink.dial.mixed(toward: ink.edge, amount: pow(Double(t), 1.15))
            let radius = frame.radius * t
            let lift = -frame.radius * 0.10 * (1 - t)
            let disc = CGRect(
                x: frame.center.x - radius,
                y: frame.center.y + lift - radius,
                width: radius * 2,
                height: radius * 2
            )
            enamel.fill(Path(ellipseIn: disc), with: .color(color.color))
        }

        context.stroke(
            Path(ellipseIn: frame.circle),
            with: .color(.black.opacity(0.35)),
            style: StrokeStyle(lineWidth: max(1, frame.radius * 0.014))
        )
        let inset = frame.radius * 0.02
        let ring = frame.circle.insetBy(dx: inset, dy: inset)
        let ringOpacity = spec.isNight ? 0.6 : 0.7
        context.stroke(
            Path(ellipseIn: ring),
            with: .color(ink.accent.color.opacity(ringOpacity)),
            style: StrokeStyle(lineWidth: max(0.6, frame.radius * 0.006))
        )
    }

    func drawMarkers(in context: inout GraphicsContext, rect: CGRect, spec: DialSpec) {
        let frame = DialFrame(rect)
        let ink = DialInk.resolve(spec)
        var layer = context
        layer.clip(to: Path(ellipseIn: frame.circle.insetBy(dx: -1, dy: -1)))

        if let glow = ink.glow {
            var halo = layer
            halo.addFilter(.blur(radius: frame.radius * 0.02))
            halo.opacity = 0.9
            strokeTicks(in: &halo, frame: frame, spec: spec, color: glow.color, minorOpacity: 0.8)
            fillIndices(in: &halo, frame: frame, spec: spec, color: glow.color)
        }
        let minor = ink.glow?.mixed(toward: ink.marker, amount: 0.35).color ?? ink.marker.color
        strokeTicks(in: &layer, frame: frame, spec: spec, color: ink.marker.color, minorColor: minor, minorOpacity: ink.minorTickOpacity)
        fillIndices(in: &layer, frame: frame, spec: spec, color: ink.marker.color)
    }

    func drawNumerals(in context: inout GraphicsContext, rect: CGRect, spec: DialSpec) {
        guard spec.detail == .full, !spec.monochrome else { return }
        let frame = DialFrame(rect)
        guard frame.radius >= 78 else { return }
        let ink = DialInk.resolve(spec)
        let word = context.resolve(
            Text("MERIDIAN")
                .font(.system(size: frame.radius * 0.058, weight: .medium))
                .tracking(frame.radius * 0.02)
                .foregroundStyle(ink.text.color.opacity(0.82))
        )
        context.draw(word, at: CGPoint(x: frame.center.x, y: frame.center.y + frame.radius * 0.20), anchor: .center)

        let day = context.resolve(
            Text("\(spec.day)")
                .font(.system(size: frame.radius * 0.105, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(ink.text.color.opacity(0.9))
        )
        context.draw(day, at: CGPoint(x: frame.center.x, y: frame.center.y + frame.radius * 0.36), anchor: .center)
    }

    func drawHands(in context: inout GraphicsContext, rect: CGRect, spec: DialSpec) {
        let frame = DialFrame(rect)
        let ink = DialInk.resolve(spec)
        var layer = context
        layer.clip(to: Path(ellipseIn: frame.circle.insetBy(dx: -1, dy: -1)))

        paintLeaf(
            in: &layer,
            frame: frame,
            degrees: spec.angles.hour,
            length: 0.50,
            width: 0.040,
            tail: 0.12,
            color: ink.hand,
            glow: ink.glow
        )
        paintLeaf(
            in: &layer,
            frame: frame,
            degrees: spec.angles.minute,
            length: 0.73,
            width: 0.024,
            tail: 0.13,
            color: ink.hand,
            glow: ink.glow
        )
        if spec.showSeconds {
            paintSecond(in: &layer, frame: frame, angle: spec.angles.second, color: ink.second, glow: ink.glow)
        }
        paintCap(in: &layer, frame: frame, color: ink.hand, pin: spec.isNight ? RGB(hex: 0x101010) : ink.dial, glow: ink.glow)
    }

    private func strokeTicks(
        in context: inout GraphicsContext,
        frame: DialFrame,
        spec: DialSpec,
        color: Color,
        minorColor: Color? = nil,
        minorOpacity: Double
    ) {
        let minor = minorColor ?? color
        for index in 0..<60 {
            let major = index % 5 == 0
            if spec.detail == .minimal && !major { continue }
            let inner = frame.radius * (major ? 0.885 : 0.915)
            let outer = frame.radius * 0.955
            let width = max(0.6, frame.radius * (major ? 0.012 : 0.0055))
            var tick = Path()
            tick.move(to: CGPoint(x: 0, y: -outer))
            tick.addLine(to: CGPoint(x: 0, y: -inner))
            let paint = major ? color : minor.opacity(minorOpacity)
            withSpin(context, frame: frame, degrees: Double(index) * 6) { spun in
                spun.stroke(tick, with: .color(paint), style: StrokeStyle(lineWidth: width, lineCap: .round))
            }
        }
    }

    private func fillIndices(in context: inout GraphicsContext, frame: DialFrame, spec: DialSpec, color: Color) {
        for hour in 0..<12 {
            let noon = hour == 0
            let length = frame.radius * (noon ? 0.150 : (spec.detail == .minimal ? 0.088 : 0.100))
            let width = frame.radius * (noon ? 0.024 : 0.020)
            let mid = frame.radius * (noon ? 0.755 : 0.780)
            let rect = CGRect(x: -width / 2, y: -mid - length / 2, width: width, height: length)
            let path = Path(roundedRect: rect, cornerRadius: width / 2)
            withSpin(context, frame: frame, degrees: Double(hour) * 30) { spun in
                spun.fill(path, with: .color(color))
            }
        }
    }

    private func paintLeaf(
        in context: inout GraphicsContext,
        frame: DialFrame,
        degrees: Double,
        length: CGFloat,
        width: CGFloat,
        tail: CGFloat,
        color: RGB,
        glow: RGB?
    ) {
        let path = leafPath(
            length: length * frame.radius,
            width: width * frame.radius,
            tail: tail * frame.radius
        )
        if let glow {
            withSpin(context, frame: frame, degrees: degrees) { spun in
                spun.addFilter(.blur(radius: frame.radius * 0.03))
                spun.opacity = 0.8
                spun.fill(path, with: .color(glow.color))
            }
        }
        withSpin(context, frame: frame, degrees: degrees) { spun in
            spun.fill(path, with: .color(color.color))
        }
    }

    private func paintSecond(
        in context: inout GraphicsContext,
        frame: DialFrame,
        angle: Double,
        color: RGB,
        glow: RGB?
    ) {
        let tip = -0.84 * frame.radius
        let tail = 0.28 * frame.radius
        var line = Path()
        line.move(to: CGPoint(x: 0, y: tail))
        line.addLine(to: CGPoint(x: 0, y: tip))
        let width = max(0.8, frame.radius * 0.007)
        let counterRadius = 0.034 * frame.radius
        let counterCenter = 0.20 * frame.radius
        let ring = CGRect(
            x: -counterRadius,
            y: counterCenter - counterRadius,
            width: counterRadius * 2,
            height: counterRadius * 2
        )
        if let glow {
            withSpin(context, frame: frame, degrees: angle) { spun in
                spun.addFilter(.blur(radius: frame.radius * 0.02))
                spun.opacity = 0.85
                spun.stroke(line, with: .color(glow.color), style: StrokeStyle(lineWidth: width * 3, lineCap: .round))
                spun.stroke(Path(ellipseIn: ring), with: .color(glow.color), style: StrokeStyle(lineWidth: width * 2))
            }
        }
        withSpin(context, frame: frame, degrees: angle) { spun in
            spun.stroke(line, with: .color(color.color), style: StrokeStyle(lineWidth: width, lineCap: .round))
            spun.stroke(Path(ellipseIn: ring), with: .color(color.color), style: StrokeStyle(lineWidth: width))
        }
    }

    private func paintCap(in context: inout GraphicsContext, frame: DialFrame, color: RGB, pin: RGB, glow: RGB?) {
        let radius = 0.032 * frame.radius
        let rect = CGRect(
            x: frame.center.x - radius,
            y: frame.center.y - radius,
            width: radius * 2,
            height: radius * 2
        )
        if let glow {
            var halo = context
            halo.addFilter(.blur(radius: frame.radius * 0.018))
            halo.fill(Path(ellipseIn: rect.insetBy(dx: -radius * 0.4, dy: -radius * 0.4)), with: .color(glow.color.opacity(0.7)))
        }
        context.fill(Path(ellipseIn: rect), with: .color(color.color))
        let inner = radius * 0.42
        let pinRect = CGRect(
            x: frame.center.x - inner,
            y: frame.center.y - inner,
            width: inner * 2,
            height: inner * 2
        )
        context.fill(Path(ellipseIn: pinRect), with: .color(pin.color))
    }

    /// Leaf hand in local space. Negative y points at 12 before the context is rotated clockwise.
    private func leafPath(length: CGFloat, width: CGFloat, tail: CGFloat) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: -length))
        path.addQuadCurve(
            to: CGPoint(x: width, y: -length * 0.48),
            control: CGPoint(x: width * 0.18, y: -length * 0.86)
        )
        path.addQuadCurve(
            to: CGPoint(x: width * 0.40, y: 0),
            control: CGPoint(x: width * 0.92, y: -length * 0.12)
        )
        path.addQuadCurve(
            to: CGPoint(x: 0, y: tail),
            control: CGPoint(x: width * 0.18, y: tail * 0.55)
        )
        path.addQuadCurve(
            to: CGPoint(x: -width * 0.40, y: 0),
            control: CGPoint(x: -width * 0.18, y: tail * 0.55)
        )
        path.addQuadCurve(
            to: CGPoint(x: -width, y: -length * 0.48),
            control: CGPoint(x: -width * 0.92, y: -length * 0.12)
        )
        path.addQuadCurve(
            to: CGPoint(x: 0, y: -length),
            control: CGPoint(x: -width * 0.18, y: -length * 0.86)
        )
        path.closeSubpath()
        return path
    }

    private func withSpin(
        _ context: GraphicsContext,
        frame: DialFrame,
        degrees: Double,
        _ body: (inout GraphicsContext) -> Void
    ) {
        var spun = context
        spun.translateBy(x: frame.center.x, y: frame.center.y)
        spun.rotate(by: .degrees(degrees))
        body(&spun)
    }
}

private struct DialFrame {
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
