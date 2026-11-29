import XCTest
@testable import ClockApp

final class ClockLogicTests: XCTestCase {
    func testPaletteAndLumeCounts() {
        XCTAssertEqual(DialPalette.all.count, 19)
        XCTAssertEqual(LumeColor.all.count, 14)
        XCTAssertGreaterThanOrEqual(CityCatalog.cities.count, 140)
        XCTAssertEqual(DialStyleRegistry.editions.map(\.id), ["clark", "meridian"])
        XCTAssertEqual(ClockSettings.preset.styleID, ClarkDial.id)
        XCTAssertEqual(ClockSettings.preset.paletteID, "white")
        XCTAssertFalse(ClockSettings.preset.showSeconds)
    }

    func testPaletteContrast() {
        for palette in DialPalette.all {
            XCTAssertGreaterThanOrEqual(
                RGB.contrast(palette.marker, palette.dial),
                4.5,
                "\(palette.name) markers"
            )
            XCTAssertGreaterThanOrEqual(
                RGB.contrast(palette.hand, palette.dial),
                4.5,
                "\(palette.name) hands"
            )
            XCTAssertGreaterThanOrEqual(
                RGB.contrast(palette.second, palette.dial),
                4.0,
                "\(palette.name) second hand"
            )
        }
    }

    func testCitiesHaveTimeZonesAndUniqueIDs() {
        var seen = Set<String>()
        for city in CityCatalog.cities {
            XCTAssertTrue(seen.insert(city.id).inserted, "duplicate id \(city.id)")
            XCTAssertNotNil(TimeZone(identifier: city.timeZoneID), city.timeZoneID)
            XCTAssertFalse(city.name.isEmpty)
            XCTAssertFalse(city.country.isEmpty)
        }
        XCTAssertNotNil(CityCatalog.city(id: "london"))
        XCTAssertNotNil(CityCatalog.city(id: "kathmandu"))
        XCTAssertEqual(CityCatalog.search("tokyo").first?.id, "tokyo")
    }

    func testQuartzGlideAndMechanicalAngles() {
        let zone = TimeZone(secondsFromGMT: 0)!
        let quartz = HandAnglesCalculator.make(at: date(hour: 10, minute: 9, second: 36, nano: 900_000_000, zone: zone), timeZone: zone, movement: .quartz)
        XCTAssertEqual(quartz.second, 216, accuracy: 0.05)
        XCTAssertEqual(quartz.minute, 57.6, accuracy: 0.05)
        XCTAssertEqual(quartz.hour, 304.8, accuracy: 0.05)

        let glide = HandAnglesCalculator.make(at: date(hour: 10, minute: 9, second: 36, nano: 500_000_000, zone: zone), timeZone: zone, movement: .glide)
        XCTAssertEqual(glide.second, 219, accuracy: 0.05)

        let beat = HandAnglesCalculator.make(at: date(hour: 10, minute: 9, second: 36, nano: 900_000_000, zone: zone), timeZone: zone, movement: .mechanical)
        XCTAssertEqual(beat.second, 221.25, accuracy: 0.05)
    }

    func testNoonAndHalfPastThree() {
        let zone = TimeZone(secondsFromGMT: 0)!
        let noon = HandAnglesCalculator.make(at: date(hour: 12, minute: 0, second: 0, nano: 0, zone: zone), timeZone: zone, movement: .quartz)
        XCTAssertEqual(noon.hour, 0, accuracy: 0.01)
        XCTAssertEqual(noon.minute, 0, accuracy: 0.01)

        let afternoon = HandAnglesCalculator.make(at: date(hour: 15, minute: 30, second: 0, nano: 0, zone: zone), timeZone: zone, movement: .quartz)
        XCTAssertEqual(afternoon.hour, 105, accuracy: 0.05)
        XCTAssertEqual(afternoon.minute, 180, accuracy: 0.05)
    }

    func testNightScheduleWrapsMidnight() {
        XCTAssertTrue(NightSchedule.contains(minutes: 23 * 60, start: 22 * 60, end: 6 * 60 + 30))
        XCTAssertTrue(NightSchedule.contains(minutes: 6 * 60, start: 22 * 60, end: 6 * 60 + 30))
        XCTAssertFalse(NightSchedule.contains(minutes: 6 * 60 + 30, start: 22 * 60, end: 6 * 60 + 30))
        XCTAssertFalse(NightSchedule.contains(minutes: 12 * 60, start: 22 * 60, end: 6 * 60 + 30))
        XCTAssertFalse(NightSchedule.contains(minutes: 21 * 60 + 59, start: 22 * 60, end: 6 * 60 + 30))
        XCTAssertTrue(NightSchedule.contains(minutes: 3 * 60, start: 60, end: 5 * 60))
        XCTAssertFalse(NightSchedule.contains(minutes: 30, start: 60, end: 5 * 60))
        XCTAssertFalse(NightSchedule.contains(minutes: 90, start: 90, end: 90))
    }

    func testSolarMatchesKnownCivilTimes() {
        assertSun(
            year: 2024, month: 6, day: 21,
            latitude: 40.7128, longitude: -74.0060,
            zone: "America/New_York",
            riseHour: 5, riseMinute: 25,
            setHour: 20, setMinute: 30
        )
        assertSun(
            year: 2024, month: 12, day: 21,
            latitude: 51.5074, longitude: -0.1278,
            zone: "Europe/London",
            riseHour: 8, riseMinute: 4,
            setHour: 15, setMinute: 53
        )
        assertSun(
            year: 2025, month: 1, day: 15,
            latitude: -33.8688, longitude: 151.2093,
            zone: "Australia/Sydney",
            riseHour: 5, riseMinute: 59,
            setHour: 20, setMinute: 8
        )
    }

    func testSettingsRoundTripAndUnknownPalette() {
        let defaults = UserDefaults(suiteName: "clock.tests.\(UUID().uuidString)")!
        var settings = ClockSettings.preset
        settings.paletteID = "navy"
        settings.lumeID = "amber"
        settings.dualCityID = "tokyo"
        settings.worldCityIDs = ["paris", "not-a-city"]
        settings.save(to: defaults)
        var loaded = ClockSettings.load(from: defaults)
        XCTAssertEqual(loaded.paletteID, "navy")
        XCTAssertEqual(loaded.lumeID, "amber")
        XCTAssertEqual(loaded.dualCityID, "tokyo")
        XCTAssertEqual(loaded.worldCityIDs, ["paris"])

        settings.paletteID = "missing"
        settings.save(to: defaults)
        loaded = ClockSettings.load(from: defaults)
        XCTAssertEqual(loaded.paletteID, "porcelain")
    }

    func testTimelineCoversSecondsThenMinutes() {
        let start = Date(timeIntervalSince1970: 1_700_000_000)
        let dates = TimelinePlan.dates(from: start, calendar: Calendar(identifier: .gregorian))
        XCTAssertGreaterThan(dates.count, 400)
        XCTAssertEqual(dates.first, Optional(start))
        XCTAssertEqual(dates[1].timeIntervalSince(dates[0]), 1, accuracy: 0.01)
        let later = dates.dropFirst(100)
        let gap = later[later.index(later.startIndex, offsetBy: 1)].timeIntervalSince(later[later.startIndex])
        XCTAssertEqual(gap, 60, accuracy: 1)
        for pair in zip(dates, dates.dropFirst()) {
            XCTAssertLessThan(pair.0, pair.1)
        }
    }

    func testWideLayoutPlacesTwoDials() {
        let phone = ClockLayout.arrange(width: 390, height: 844, dual: true)
        guard case .stacked = phone else {
            return XCTFail("portrait phone should stack")
        }
        let landscape = ClockLayout.arrange(width: 844, height: 390, dual: false)
        guard case .single = landscape else {
            return XCTFail("single clock stays one dial")
        }
        let wide = ClockLayout.arrange(width: 1024, height: 1366, dual: true)
        guard case .sideBySide = wide else {
            return XCTFail("iPad portrait should be side by side")
        }
        let unfolded = ClockLayout.arrange(width: 844, height: 390, dual: true)
        guard case .sideBySide = unfolded else {
            return XCTFail("landscape should be side by side")
        }
    }

    private func assertSun(
        year: Int, month: Int, day: Int,
        latitude: Double, longitude: Double,
        zone: String,
        riseHour: Int, riseMinute: Int,
        setHour: Int, setMinute: Int
    ) {
        let solar = Solar.sunlight(year: year, month: month, day: day, latitude: latitude, longitude: longitude)
        guard case .rises(let sunrise, let sunset) = solar else {
            return XCTFail("expected sunrise in \(zone)")
        }
        let timeZone = TimeZone(identifier: zone)!
        XCTAssertLessThan(abs(minutes(sunrise, timeZone) - (riseHour * 60 + riseMinute)), 2, "sunrise \(zone)")
        XCTAssertLessThan(abs(minutes(sunset, timeZone) - (setHour * 60 + setMinute)), 2, "sunset \(zone)")
    }

    private func minutes(_ date: Date, _ zone: TimeZone) -> Int {
        let parts = Calendar.gregorian(in: zone).dateComponents([.hour, .minute], from: date)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }

    private func date(hour: Int, minute: Int, second: Int, nano: Int, zone: TimeZone) -> Date {
        var parts = DateComponents()
        parts.calendar = Calendar(identifier: .gregorian)
        parts.timeZone = zone
        parts.year = 2026
        parts.month = 1
        parts.day = 1
        parts.hour = hour
        parts.minute = minute
        parts.second = second
        parts.nanosecond = nano
        return parts.date!
    }
}
