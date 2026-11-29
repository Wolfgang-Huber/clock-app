import SwiftUI

struct DialFaceView: View {
    var date: Date
    var timeZone: TimeZone
    var styleID: String
    var palette: DialPalette
    var lume: LumeColor
    var isNight: Bool
    var movement: SecondMovement
    var monochrome: Bool = false
    var showSeconds: Bool = false
    var detail: DialDetail?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Canvas { context, size in
            let side = min(size.width, size.height)
            let resolvedDetail = detail ?? DialDetail.automatic(diameter: side)
            let resolvedMovement = reduceMotion ? SecondMovement.quartz : movement
            let angles = HandAnglesCalculator.make(at: date, timeZone: timeZone, movement: resolvedMovement)
            let day = Calendar.gregorian(in: timeZone).component(.day, from: date)
            let spec = DialSpec(
                palette: palette,
                lume: lume,
                isNight: isNight,
                monochrome: monochrome,
                detail: resolvedDetail,
                angles: angles,
                day: day,
                showSeconds: showSeconds
            )
            var ctx = context
            DialStyleRegistry.draw(
                styleID: styleID,
                in: &ctx,
                rect: CGRect(origin: .zero, size: size),
                spec: spec
            )
        }
        .accessibilityLabel(Text(date, format: Date.FormatStyle(date: .omitted, time: .standard).timeZone(timeZone)))
    }
}
