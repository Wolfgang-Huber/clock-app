import SwiftUI

enum AppearanceMode: String, Codable, CaseIterable, Sendable, Identifiable {
    case system
    case solar
    case schedule

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: "System"
        case .solar: "Sunset"
        case .schedule: "Schedule"
        }
    }
}

enum SecondMovement: String, Codable, CaseIterable, Sendable, Identifiable {
    case mechanical
    case quartz
    case glide

    var id: String { rawValue }

    var title: String {
        switch self {
        case .mechanical: "Sweep"
        case .quartz: "Tick"
        case .glide: "Glide"
        }
    }

    var detail: String {
        switch self {
        case .mechanical: "Eight beats a second, 28,800 bph"
        case .quartz: "One step each second"
        case .glide: "A continuous second hand"
        }
    }
}

/// How a widget decides between enamel and lume. `automatic` uses the app's mode.
enum NightOverride: String, Codable, Sendable {
    case automatic
    case system
    case day
    case night
}

enum NightSchedule {
    static func contains(minutes: Int, start: Int, end: Int) -> Bool {
        let minute = normalize(minutes)
        let begin = normalize(start)
        let finish = normalize(end)
        if begin == finish { return false }
        if begin < finish {
            return minute >= begin && minute < finish
        }
        return minute >= begin || minute < finish
    }

    static func minutes(on date: Date, timeZone: TimeZone) -> Int {
        let parts = Calendar.gregorian(in: timeZone).dateComponents([.hour, .minute], from: date)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }

    private static func normalize(_ minutes: Int) -> Int {
        let day = 24 * 60
        let mod = minutes % day
        return mod >= 0 ? mod : mod + day
    }
}

enum AppearanceResolver {
    /// Night is a viewing condition: both dials share it. Solar uses the device's saved fix,
    /// and falls back to the system appearance when that fix is missing.
    static func isNight(
        at date: Date,
        mode: AppearanceMode,
        colorScheme: ColorScheme,
        latitude: Double?,
        longitude: Double?,
        timeZone: TimeZone,
        nightStartMinutes: Int,
        nightEndMinutes: Int
    ) -> Bool {
        switch mode {
        case .system:
            return colorScheme == .dark
        case .schedule:
            let minutes = NightSchedule.minutes(on: date, timeZone: timeZone)
            return NightSchedule.contains(minutes: minutes, start: nightStartMinutes, end: nightEndMinutes)
        case .solar:
            guard let latitude, let longitude else {
                return colorScheme == .dark
            }
            switch Solar.sunlight(on: date, latitude: latitude, longitude: longitude, timeZone: timeZone) {
            case .alwaysUp:
                return false
            case .alwaysDown:
                return true
            case .rises(let sunrise, let sunset):
                return date < sunrise || date >= sunset
            }
        }
    }
}

enum BurnIn {
    /// A slow Lissajous drift of a few points, so a still OLED image does not mark the panel.
    static func offset(at date: Date, enabled: Bool) -> CGSize {
        guard enabled else { return .zero }
        let t = date.timeIntervalSinceReferenceDate
        let x = sin(t / 163) * 2.6 + sin(t / 41) * 1.1
        let y = cos(t / 181) * 2.6 + cos(t / 53) * 1.0
        return CGSize(width: x, height: y)
    }
}

enum TimelinePlan {
    /// Per-second entries cover a glance; per-minute entries keep the hour and minute hands
    /// honest if WidgetKit delays the next reload.
    static func dates(from now: Date, calendar: Calendar = .current) -> [Date] {
        var dates: [Date] = []
        dates.reserveCapacity(90 + 6 * 60)
        for second in 0..<90 {
            if let date = calendar.date(byAdding: .second, value: second, to: now) {
                dates.append(date)
            }
        }
        let anchor = calendar.date(byAdding: .minute, value: 2, to: now) ?? now
        let aligned = calendar.dateInterval(of: .minute, for: anchor)?.start ?? anchor
        for minute in 0..<(6 * 60) {
            guard let date = calendar.date(byAdding: .minute, value: minute, to: aligned) else { continue }
            if let last = dates.last, date <= last { continue }
            dates.append(date)
        }
        return dates
    }

    static func reload(after now: Date) -> Date {
        now.addingTimeInterval(75)
    }
}
