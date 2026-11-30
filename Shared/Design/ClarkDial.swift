import SwiftUI
import UIKit

/// The Clark University tower clock. Numerals are Cormorant Garamond Bold,
/// condensed, with a continuous serif bar and a slight radial splay.
struct ClarkDial: DialStyle {
    static let id = "clark"
    static let displayName = "Clark"

    private static let romans = ["XII", "I", "II", "III", "IIII", "V", "VI", "VII", "VIII", "IX", "X", "XI"]
    private static let numeralCap: CGFloat = 0.24
    private static let numeralCenter: CGFloat = 0.797
    private static let numeralScale: CGFloat = 0.78
    private static let numeralTracking: CGFloat = -0.13
    private static let capRatio: CGFloat = 0.625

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
        let shadow = spec.isNight || spec.monochrome ? nil : ClarkShadow(dx: frame.radius * 0.016, dy: frame.radius * 0.026, blur: frame.radius * 0.02)
        lance(in: &context, frame: frame, degrees: spec.angles.hour, length: 0.58, width: 0.086, tail: 0.20, color: hand, glow: glow, shadow: shadow)
        lance(in: &context, frame: frame, degrees: spec.angles.minute, length: 0.80, width: 0.086, tail: 0.20, color: hand, glow: glow, shadow: shadow)
        if spec.showSeconds {
            second(in: &context, frame: frame, degrees: spec.angles.second, color: spec.monochrome ? .white : ink.second.color, glow: glow)
        }
        nut(in: &context, frame: frame)
    }

    private func squares(in context: inout GraphicsContext, frame: ClarkFrame, color: Color) {
        for index in 0..<60 {
            let major = index % 5 == 0
            let side = frame.radius * (major ? 0.024 : 0.016)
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
        let capPx = max(48, cap.rounded())
        for hour in 0..<12 {
            guard let image = ClarkPlate.image(
                Self.romans[hour],
                cap: capPx,
                color: color,
                scale: Self.numeralScale,
                tracking: Self.numeralTracking,
                capRatio: Self.capRatio,
                serifBar: 0.045,
                serifBridge: 0.30,
                outerRadius: Self.numeralCenter + Self.numeralCap / 2,
                innerRadius: Self.numeralCenter - Self.numeralCap / 2,
                midRadius: Self.numeralCenter
            ) else { continue }
            let height = cap
            let width = height * CGFloat(image.width) / CGFloat(image.height)
            var spun = context
            spun.translateBy(x: frame.center.x, y: frame.center.y)
            spun.rotate(by: .degrees(Double(hour) * 30))
            spun.translateBy(x: 0, y: -baseline)
            spun.draw(Image(decorative: image, scale: 1), in: CGRect(x: -width / 2, y: -height, width: width, height: height))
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
        let light = color.mixed(toward: RGB(hex: 0xFFFFFF), amount: 0.34)
        let dark = color.mixed(toward: RGB(hex: 0x000000), amount: 0.72)
        let ridge = color.mixed(toward: RGB(hex: 0xFFFFFF), amount: 0.5)
        if let shadow {
            var shade = context
            shade.translateBy(x: frame.center.x + shadow.dx, y: frame.center.y + shadow.dy)
            shade.rotate(by: .degrees(degrees))
            shade.addFilter(.blur(radius: shadow.blur))
            shade.opacity = 0.22
            shade.fill(body, with: .color(.black))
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
            let lifted = tone.mixed(toward: RGB(hex: 0xFFFFFF), amount: 0.18)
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
        edge.fill(
            Path(CGRect(x: -ridgeW / 2, y: -L, width: ridgeW, height: L + T)),
            with: .color(ridge.color)
        )
    }

    private func prismHalf(length: CGFloat, width: CGFloat, tail: CGFloat, side: CGFloat) -> Path {
        let ease = width * 0.055
        let tipShift = side > 0 ? ease * 1.4 : ease * 0.35
        var path = Path()
        path.move(to: CGPoint(x: 0, y: -length + ease * 0.2))
        path.addLine(to: CGPoint(x: side * width / 2, y: -length + tipShift))
        path.addLine(to: CGPoint(x: side * width / 2, y: tail - ease * 0.2))
        path.addLine(to: CGPoint(x: side * width * 0.35, y: tail))
        path.addLine(to: CGPoint(x: 0, y: tail))
        path.closeSubpath()
        return path
    }

    private func lancePath(length: CGFloat, width: CGFloat, tail: CGFloat) -> Path {
        let ease = width * 0.055
        var path = Path()
        path.move(to: CGPoint(x: -width / 2, y: -length + ease * 0.35))
        path.addLine(to: CGPoint(x: width / 2, y: -length + ease * 1.4))
        path.addLine(to: CGPoint(x: width / 2, y: tail - ease * 0.2))
        path.addLine(to: CGPoint(x: width * 0.35, y: tail))
        path.addLine(to: CGPoint(x: -width * 0.35, y: tail))
        path.addLine(to: CGPoint(x: -width / 2, y: tail - ease * 0.2))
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

    private func nut(in context: inout GraphicsContext, frame: ClarkFrame) {
        let nut = frame.radius * 0.024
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
                    RGB(hex: 0xFFF4C8).color,
                    RGB(hex: 0xE4C56A).color,
                    RGB(hex: 0xA8843C).color,
                    RGB(hex: 0x5C4016).color
                ]),
                center: CGPoint(x: center.x - nut * 0.35, y: center.y - nut * 0.42),
                startRadius: nut * 0.08,
                endRadius: nut
            )
        )
        context.stroke(
            Path(ellipseIn: rect),
            with: .color(RGB(hex: 0x5A3E16).color),
            style: StrokeStyle(lineWidth: max(1, nut * 0.16))
        )
        let glint = nut * 0.56
        context.fill(
            Path(ellipseIn: CGRect(x: center.x - nut * 0.32 - glint / 2, y: center.y - nut * 0.36 - glint / 2, width: glint, height: glint)),
            with: .color(RGB(hex: 0xFFF8D8).color)
        )
    }
}

/// Raster numerals: condensed Cormorant, a thin bar across short serif gaps, then a radial splay.
private enum ClarkPlate {
    private static var cache: [String: CGImage] = [:]

    static func image(
        _ label: String,
        cap: CGFloat,
        color: Color,
        scale: CGFloat,
        tracking: CGFloat,
        capRatio: CGFloat,
        serifBar: CGFloat,
        serifBridge: CGFloat,
        outerRadius: CGFloat,
        innerRadius: CGFloat,
        midRadius: CGFloat
    ) -> CGImage? {
        let ui = UIColor(color)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        ui.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        let key = "\(label)-\(Int(cap))-\(Int(red * 255))-\(Int(green * 255))-\(Int(blue * 255))"
        if let hit = cache[key] { return hit }
        guard let rendered = render(
            label,
            cap: cap,
            red: red, green: green, blue: blue, alpha: alpha,
            scale: scale,
            tracking: tracking,
            capRatio: capRatio,
            serifBar: serifBar,
            serifBridge: serifBridge,
            outerRadius: outerRadius,
            innerRadius: innerRadius,
            midRadius: midRadius
        ) else { return nil }
        cache[key] = rendered
        return rendered
    }

    private static func render(
        _ label: String,
        cap: CGFloat,
        red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat,
        scale: CGFloat,
        tracking: CGFloat,
        capRatio: CGFloat,
        serifBar: CGFloat,
        serifBridge: CGFloat,
        outerRadius: CGFloat,
        innerRadius: CGFloat,
        midRadius: CGFloat
    ) -> CGImage? {
        let fontSize = cap / capRatio
        let font = UIFont(name: "CormorantGaramond-Bold", size: fontSize) ?? UIFont.systemFont(ofSize: fontSize, weight: .bold)
        let text = NSAttributedString(string: label, attributes: [
            .font: font,
            .kern: fontSize * tracking,
            .foregroundColor: UIColor.black
        ])
        let bounds = text.boundingRect(with: CGSize(width: 4000, height: 800), options: [.usesLineFragmentOrigin], context: nil)
        let pad = fontSize * 0.25
        let srcW = max(8, Int(ceil(bounds.width + pad * 2)))
        let srcH = max(8, Int(ceil(fontSize * 1.6)))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let source = UIGraphicsImageRenderer(size: CGSize(width: srcW, height: srcH), format: format).image { ctx in
            UIColor.clear.setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: srcW, height: srcH))
            text.draw(at: CGPoint(x: pad, y: fontSize * 0.15))
        }
        guard let cg = source.cgImage else { return nil }
        let scaledW = max(1, Int((CGFloat(cg.width) * scale).rounded()))
        let scaledH = cg.height
        guard let scaled = scaleImage(cg, width: scaledW, height: scaledH),
              let raw = bitmap(from: scaled) else { return nil }
        var pixels = raw.pixels
        let width = raw.width
        let height = raw.height
        func ink(_ x: Int, _ y: Int) -> Bool {
            pixels[(y * width + x) * 4 + 3] > 90
        }
        var top = height
        var bottom = 0
        var left = width
        var right = 0
        for y in 0..<height {
            for x in 0..<width where ink(x, y) {
                top = min(top, y)
                bottom = max(bottom, y)
                left = min(left, x)
                right = max(right, x)
            }
        }
        guard bottom > top else { return scaled }
        let capSpan = bottom - top + 1
        let bar = max(2, Int((CGFloat(capSpan) * serifBar).rounded()))
        let limit = CGFloat(capSpan) * serifBridge
        func bridge(_ y0: Int, _ y1: Int) {
            var column = [Bool](repeating: false, count: width)
            for x in 0..<width {
                for y in y0..<y1 where ink(x, y) {
                    column[x] = true
                    break
                }
            }
            var runs: [(Int, Int)] = []
            var start = -1
            for x in 0..<width {
                if column[x] && start < 0 { start = x }
                if !column[x] && start >= 0 {
                    runs.append((start, x - 1))
                    start = -1
                }
            }
            if start >= 0 { runs.append((start, width - 1)) }
            let solid = runs.filter { $0.1 - $0.0 > 1 }
            guard solid.count > 1 else { return }
            for index in 0..<(solid.count - 1) {
                let gap = solid[index + 1].0 - solid[index].1 - 1
                if gap <= 0 || CGFloat(gap) >= limit { continue }
                for y in y0..<y1 {
                    for x in (solid[index].1 + 1)..<solid[index + 1].0 {
                        let offset = (y * width + x) * 4
                        pixels[offset] = 0
                        pixels[offset + 1] = 0
                        pixels[offset + 2] = 0
                        pixels[offset + 3] = 255
                    }
                }
            }
        }
        bridge(top, min(height, top + bar))
        bridge(max(0, bottom - bar + 1), bottom + 1)
        let inkWidth = max(1, right - left + 1)
        let wide = Int((CGFloat(inkWidth) * (outerRadius / midRadius)).rounded(.up)) + 4
        var warped = [UInt8](repeating: 0, count: wide * capSpan * 4)
        let rByte = UInt8(min(255, max(0, red * 255)))
        let gByte = UInt8(min(255, max(0, green * 255)))
        let bByte = UInt8(min(255, max(0, blue * 255)))
        let aByte = UInt8(min(255, max(0, alpha * 255)))
        for y in top...bottom {
            let t = CGFloat(y - top) / CGFloat(max(1, capSpan - 1))
            let radiusAt = outerRadius + (innerRadius - outerRadius) * t
            let rowScale = radiusAt / midRadius
            let rowWidth = max(1, Int((CGFloat(inkWidth) * rowScale).rounded()))
            let ox = (wide - rowWidth) / 2
            for x in 0..<rowWidth {
                let srcX = left + min(inkWidth - 1, Int((CGFloat(x) * CGFloat(inkWidth) / CGFloat(rowWidth)).rounded(.down)))
                let srcA = pixels[(y * width + srcX) * 4 + 3]
                if srcA < 40 { continue }
                let dest = ((y - top) * wide + ox + x) * 4
                let coverage = Float(min(aByte, srcA)) / 255
                warped[dest] = UInt8(Float(rByte) * coverage)
                warped[dest + 1] = UInt8(Float(gByte) * coverage)
                warped[dest + 2] = UInt8(Float(bByte) * coverage)
                warped[dest + 3] = min(aByte, srcA)
            }
        }
        return cgImage(pixels: warped, width: wide, height: capSpan)
    }

    private static func scaleImage(_ image: CGImage, width: Int, height: Int) -> CGImage? {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let rendered = UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).image { _ in
            UIImage(cgImage: image).draw(in: CGRect(x: 0, y: 0, width: width, height: height))
        }
        return rendered.cgImage
    }

    private static func bitmap(from image: CGImage) -> (pixels: [UInt8], width: Int, height: Int)? {
        let width = image.width
        let height = image.height
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        let drawn = pixels.withUnsafeMutableBytes { raw -> Bool in
            guard let ctx = CGContext(
                data: raw.baseAddress,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: width * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return false }
            ctx.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard drawn else { return nil }
        return (pixels, width, height)
    }

    private static func cgImage(pixels: [UInt8], width: Int, height: Int) -> CGImage? {
        let data = Data(pixels)
        guard let provider = CGDataProvider(data: data as CFData) else { return nil }
        return CGImage(
            width: width,
            height: height,
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            bytesPerRow: width * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
            provider: provider,
            decode: nil,
            shouldInterpolate: true,
            intent: .defaultIntent
        )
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
