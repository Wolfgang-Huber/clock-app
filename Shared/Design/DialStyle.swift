import SwiftUI

enum DialDetail: Sendable {
    case full
    case compact
    case minimal

    static func automatic(diameter: CGFloat) -> DialDetail {
        if diameter >= 220 { return .full }
        if diameter >= 96 { return .compact }
        return .minimal
    }
}

struct DialSpec: Sendable {
    var palette: DialPalette
    var lume: LumeColor
    var isNight: Bool
    var monochrome: Bool
    var detail: DialDetail
    var angles: HandAngles
    var day: Int
    var showSeconds: Bool
}

/// Colors a style paints with. Night replaces the pigment with one lume, the way a real watch does.
struct DialInk: Sendable {
    var dial: RGB
    var edge: RGB
    var marker: RGB
    var hand: RGB
    var second: RGB
    var text: RGB
    var accent: RGB
    var glow: RGB?
    var minorTickOpacity: Double

    static func resolve(_ spec: DialSpec) -> DialInk {
        if spec.monochrome {
            let white = RGB(hex: 0xFFFFFF)
            return DialInk(
                dial: white,
                edge: white,
                marker: white,
                hand: white,
                second: white,
                text: white,
                accent: white,
                glow: nil,
                minorTickOpacity: 0.72
            )
        }
        if spec.isNight {
            let surfaces = spec.palette.nightSurfaces()
            return DialInk(
                dial: surfaces.dial,
                edge: surfaces.edge,
                marker: spec.lume.core,
                hand: spec.lume.core,
                second: spec.lume.core,
                text: spec.lume.core,
                accent: spec.lume.glow.mixed(toward: RGB(hex: 0x000000), amount: 0.72),
                glow: spec.lume.glow,
                minorTickOpacity: 0.62
            )
        }
        return DialInk(
            dial: spec.palette.dial,
            edge: spec.palette.edge,
            marker: spec.palette.marker,
            hand: spec.palette.hand,
            second: spec.palette.second,
            text: spec.palette.text,
            accent: spec.palette.accent,
            glow: nil,
            minorTickOpacity: 0.55
        )
    }
}

/// A dial edition. Face, numerals, markers, and hand shapes are separate so a new
/// edition (the Home dial, for example) can replace any of them without becoming a recolor.
protocol DialStyle {
    static var id: String { get }
    static var displayName: String { get }
    func drawFace(in context: inout GraphicsContext, rect: CGRect, spec: DialSpec)
    func drawMarkers(in context: inout GraphicsContext, rect: CGRect, spec: DialSpec)
    func drawNumerals(in context: inout GraphicsContext, rect: CGRect, spec: DialSpec)
    func drawHands(in context: inout GraphicsContext, rect: CGRect, spec: DialSpec)
}

extension DialStyle {
    func draw(in context: inout GraphicsContext, rect: CGRect, spec: DialSpec) {
        drawFace(in: &context, rect: rect, spec: spec)
        drawMarkers(in: &context, rect: rect, spec: spec)
        drawNumerals(in: &context, rect: rect, spec: spec)
        drawHands(in: &context, rect: rect, spec: spec)
    }
}

enum DialStyleRegistry {
    struct Edition: Identifiable, Sendable {
        var id: String
        var name: String
        var blurb: String
    }

    static let editions: [Edition] = [
        Edition(
            id: ClarkDial.id,
            name: ClarkDial.displayName,
            blurb: "The university clock: white face, radial Romans, dotted minute ring."
        ),
        Edition(
            id: MeridianDial.id,
            name: MeridianDial.displayName,
            blurb: "Leaf hands, a long noon index, and a fine minute track."
        )
    ]

    static func draw(styleID: String, in context: inout GraphicsContext, rect: CGRect, spec: DialSpec) {
        switch styleID {
        case MeridianDial.id:
            MeridianDial().draw(in: &context, rect: rect, spec: spec)
        default:
            ClarkDial().draw(in: &context, rect: rect, spec: spec)
        }
    }
}
