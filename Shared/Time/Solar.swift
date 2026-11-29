import Foundation

/// Sunrise and sunset from the Wikipedia complete sunrise equation.
/// Accurate to about a minute, which is enough to dim a dial. Longitude is east-positive.
enum Solar {
    enum Sunlight: Equatable {
        case rises(sunrise: Date, sunset: Date)
        case alwaysUp
        case alwaysDown
    }

    static func sunlight(on date: Date, latitude: Double, longitude: Double, timeZone: TimeZone) -> Sunlight {
        let parts = Calendar.gregorian(in: timeZone).dateComponents([.year, .month, .day], from: date)
        return sunlight(
            year: parts.year ?? 2000,
            month: parts.month ?? 1,
            day: parts.day ?? 1,
            latitude: latitude,
            longitude: longitude
        )
    }

    static func sunlight(year: Int, month: Int, day: Int, latitude: Double, longitude: Double) -> Sunlight {
        let jdate = julianDay(year: year, month: month, day: day)
        let n = ceil(jdate - 2451545.0 + 0.0008)
        let jStar = n - longitude / 360
        let mDeg = wrap360(357.5291 + 0.98560028 * jStar)
        let m = mDeg * .pi / 180
        let c = 1.9148 * sin(m) + 0.0200 * sin(2 * m) + 0.0003 * sin(3 * m)
        let lamDeg = wrap360(mDeg + c + 180 + 102.9372)
        let lam = lamDeg * .pi / 180
        let jTransit = 2451545.0 + jStar + 0.0053 * sin(m) - 0.0069 * sin(2 * lam)
        let declination = asin(sin(lam) * sin(23.4397 * .pi / 180))
        let lat = latitude * .pi / 180
        let denominator = cos(lat) * cos(declination)
        guard abs(denominator) > 0.000_000_1 else { return .alwaysDown }
        let cosHour = (sin(-0.833 * .pi / 180) - sin(lat) * sin(declination)) / denominator
        if cosHour < -1 { return .alwaysUp }
        if cosHour > 1 { return .alwaysDown }
        let hourAngle = acos(cosHour) * 180 / .pi
        let rise = date(fromJulian: jTransit - hourAngle / 360)
        let set = date(fromJulian: jTransit + hourAngle / 360)
        return .rises(sunrise: rise, sunset: set)
    }

    private static func julianDay(year: Int, month: Int, day: Int) -> Double {
        var y = year
        var m = month
        if m <= 2 {
            y -= 1
            m += 12
        }
        let a = y / 100
        let b = 2 - a + a / 4
        return floor(365.25 * Double(y + 4716))
            + floor(30.6001 * Double(m + 1))
            + Double(day)
            + Double(b)
            - 1524.5
    }

    private static func date(fromJulian jd: Double) -> Date {
        Date(timeIntervalSince1970: (jd - 2440587.5) * 86_400)
    }

    private static func wrap360(_ value: Double) -> Double {
        let wrapped = value.truncatingRemainder(dividingBy: 360)
        return wrapped < 0 ? wrapped + 360 : wrapped
    }
}
