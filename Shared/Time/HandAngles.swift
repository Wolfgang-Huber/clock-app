import Foundation

struct HandAngles: Equatable, Sendable {
    /// Degrees clockwise from 12 o'clock.
    var hour: Double
    var minute: Double
    var second: Double
}

enum HandAnglesCalculator {
    /// Quantize `date` in `timeZone` the way the selected movement would.
    /// Mechanical is 8 Hz (28,800 bph): the seconds hand takes 480 steps per minute.
    static func make(at date: Date, timeZone: TimeZone, movement: SecondMovement) -> HandAngles {
        let parts = Calendar.gregorian(in: timeZone).dateComponents(
            [.hour, .minute, .second, .nanosecond],
            from: date
        )
        let hour = Double(parts.hour ?? 0).truncatingRemainder(dividingBy: 12)
        let minute = Double(parts.minute ?? 0)
        let wholeSecond = Double(parts.second ?? 0)
        let fraction = Double(parts.nanosecond ?? 0) / 1_000_000_000

        let preciseSecond: Double
        switch movement {
        case .quartz:
            preciseSecond = wholeSecond
        case .glide:
            preciseSecond = wholeSecond + fraction
        case .mechanical:
            let raw = wholeSecond + fraction
            preciseSecond = (raw * 8).rounded(.down) / 8
        }

        let preciseMinute = minute + preciseSecond / 60
        let preciseHour = hour + preciseMinute / 60
        return HandAngles(
            hour: preciseHour / 12 * 360,
            minute: preciseMinute / 60 * 360,
            second: preciseSecond / 60 * 360
        )
    }

    /// Changes once per quartz second, or eight times a second for a mechanical beat.
    static func beatIndex(at date: Date, movement: SecondMovement) -> Int {
        let t = date.timeIntervalSinceReferenceDate
        switch movement {
        case .quartz:
            return Int(t.rounded(.down))
        case .mechanical:
            return Int((t * 8).rounded(.down))
        case .glide:
            return 0
        }
    }
}

extension Calendar {
    static func gregorian(in timeZone: TimeZone) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar
    }
}
