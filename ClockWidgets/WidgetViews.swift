import SwiftUI
import WidgetKit

struct WidgetChrome {
    var entry: WidgetEntry
    var colorScheme: ColorScheme
    var monochrome: Bool

    var palette: DialPalette { DialPalette.resolve(entry.paletteID) }
    var lume: LumeColor { LumeColor.resolve(entry.lumeID) }

    var isNight: Bool {
        if monochrome { return false }
        switch entry.nightOverride {
        case .day:
            return false
        case .night:
            return true
        case .system:
            return colorScheme == .dark
        case .automatic:
            return AppearanceResolver.isNight(
                at: entry.date,
                mode: entry.appearance,
                colorScheme: colorScheme,
                latitude: entry.latitude,
                longitude: entry.longitude,
                timeZone: .current,
                nightStartMinutes: entry.nightStartMinutes,
                nightEndMinutes: entry.nightEndMinutes
            )
        }
    }

    var caseColor: Color { palette.screenCase(night: isNight).color }
    var textColor: Color { monochrome ? .primary : (isNight ? lume.core.color : palette.text.color) }

    func dial(zone: TimeZone, detail: DialDetail? = nil) -> DialFaceView {
        DialFaceView(
            date: entry.date,
            timeZone: zone,
            styleID: entry.styleID,
            palette: palette,
            lume: lume,
            isNight: isNight,
            movement: entry.movement,
            monochrome: monochrome,
            detail: detail
        )
    }

    func time(zone: TimeZone) -> Text {
        Text(entry.date, format: Date.FormatStyle(date: .omitted, time: .shortened).timeZone(zone))
            .monospacedDigit()
    }

    func weekday(zone: TimeZone) -> Text {
        Text(entry.date, format: Date.FormatStyle().weekday(.wide).timeZone(zone))
    }

    func dayLine(zone: TimeZone) -> Text {
        Text(entry.date, format: Date.FormatStyle().month(.abbreviated).day().timeZone(zone))
    }

    func city(_ id: String?) -> City? {
        guard let id else { return nil }
        return CityCatalog.city(id: id)
    }

    var secondary: City {
        if let city = city(entry.secondaryCityID) { return city }
        if let london = CityCatalog.city(id: "london") { return london }
        return CityCatalog.cities[0]
    }

    var worldCities: [City] {
        let resolved = CityCatalog.cities(ids: entry.worldCityIDs)
        return resolved
    }
}

struct LocalWidgetView: View {
    var entry: WidgetEntry
    @Environment(\.widgetFamily) private var family
    @Environment(\.widgetRenderingMode) private var rendering
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let clock = chrome
        content(clock)
            .containerBackground(for: .widget) { background(clock) }
            .widgetAccentable(clock.monochrome)
    }

    private var chrome: WidgetChrome {
        WidgetChrome(entry: entry, colorScheme: colorScheme, monochrome: isMonochrome)
    }

    private var isMonochrome: Bool {
        switch family {
        case .accessoryCircular, .accessoryRectangular, .accessoryInline:
            return true
        default:
            return rendering == .accented
        }
    }

    @ViewBuilder
    private func background(_ clock: WidgetChrome) -> some View {
        if isMonochrome || rendering == .accented || rendering == .vibrant {
            AccessoryWidgetBackground()
        } else {
            clock.caseColor
        }
    }

    @ViewBuilder
    private func content(_ clock: WidgetChrome) -> some View {
        switch family {
        case .systemMedium:
            medium(clock)
        case .systemLarge, .systemExtraLarge:
            large(clock)
        case .accessoryCircular:
            clock.dial(zone: .current, detail: .minimal)
        case .accessoryRectangular:
            rectangular(clock, title: clock.entry.localLabel, zone: .current)
        case .accessoryInline:
            clock.time(zone: .current)
        default:
            clock.dial(zone: .current)
        }
    }

    private func medium(_ clock: WidgetChrome) -> some View {
        HStack(spacing: 12) {
            clock.dial(zone: .current).aspectRatio(1, contentMode: .fit)
            VStack(alignment: .leading, spacing: 2) {
                clock.time(zone: .current)
                    .font(.system(size: 34, weight: .light))
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                clock.weekday(zone: .current)
                    .font(.system(size: 15, weight: .medium))
                clock.dayLine(zone: .current)
                    .font(.system(size: 15))
                Spacer(minLength: 0)
                Text(clock.entry.localLabel.uppercased())
                    .font(.system(size: 11, weight: .semibold))
                    .tracking(1.2)
            }
            .foregroundStyle(clock.textColor)
        }
        .accessibilityLabel("\(clock.entry.localLabel)")
    }

    private func large(_ clock: WidgetChrome) -> some View {
        HStack(spacing: 16) {
            clock.dial(zone: .current).aspectRatio(1, contentMode: .fit)
            VStack(alignment: .leading, spacing: 4) {
                clock.time(zone: .current)
                    .font(.system(size: 48, weight: .light))
                    .minimumScaleFactor(0.4)
                    .lineLimit(1)
                clock.weekday(zone: .current)
                    .font(.system(size: 20, weight: .medium))
                clock.dayLine(zone: .current)
                    .font(.system(size: 20))
                Spacer(minLength: 0)
                Text(clock.entry.localLabel.uppercased())
                    .font(.system(size: 13, weight: .semibold))
                    .tracking(1.4)
            }
            .foregroundStyle(clock.textColor)
        }
    }

    private func rectangular(_ clock: WidgetChrome, title: String, zone: TimeZone) -> some View {
        HStack(spacing: 8) {
            clock.dial(zone: zone, detail: .minimal)
                .frame(width: 36, height: 36)
            VStack(alignment: .leading, spacing: 1) {
                clock.time(zone: zone)
                    .font(.headline)
                Text(title)
                    .font(.caption)
                    .lineLimit(1)
            }
            .foregroundStyle(.primary)
            Spacer(minLength: 0)
        }
    }
}

struct DualWidgetView: View {
    var entry: WidgetEntry
    @Environment(\.widgetFamily) private var family
    @Environment(\.widgetRenderingMode) private var rendering
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let clock = WidgetChrome(entry: entry, colorScheme: colorScheme, monochrome: isMonochrome)
        content(clock)
            .containerBackground(for: .widget) {
                if isMonochrome || rendering == .accented || rendering == .vibrant {
                    AccessoryWidgetBackground()
                } else {
                    clock.caseColor
                }
            }
            .widgetAccentable(clock.monochrome)
    }

    private var isMonochrome: Bool {
        family == .accessoryRectangular || family == .accessoryInline || rendering == .accented
    }

    @ViewBuilder
    private func content(_ clock: WidgetChrome) -> some View {
        switch family {
        case .systemMedium:
            pair(clock, showDigital: false)
        case .systemLarge, .systemExtraLarge:
            pair(clock, showDigital: true)
        case .accessoryRectangular:
            rectangular(clock)
        case .accessoryInline:
            inline(clock)
        default:
            pair(clock, showDigital: false)
        }
    }

    private func pair(_ clock: WidgetChrome, showDigital: Bool) -> some View {
        let city = clock.secondary
        return HStack(spacing: 10) {
            column(clock, title: "Local", zone: .current, showDigital: showDigital)
            column(clock, title: city.name, zone: city.timeZone, showDigital: showDigital)
        }
        .foregroundStyle(clock.textColor)
    }

    private func column(_ clock: WidgetChrome, title: String, zone: TimeZone, showDigital: Bool) -> some View {
        VStack(spacing: 4) {
            clock.dial(zone: zone).aspectRatio(1, contentMode: .fit)
            Text(title.uppercased())
                .font(.system(size: 11, weight: .semibold))
                .tracking(1.1)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            if showDigital {
                clock.time(zone: zone)
                    .font(.system(size: 18, weight: .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func rectangular(_ clock: WidgetChrome) -> some View {
        let city = clock.secondary
        return VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text("Local")
                Spacer()
                clock.time(zone: .current)
            }
            HStack {
                Text(city.name).lineLimit(1)
                Spacer()
                clock.time(zone: city.timeZone)
            }
        }
        .font(.headline)
        .foregroundStyle(.primary)
    }

    private func inline(_ clock: WidgetChrome) -> some View {
        let city = clock.secondary
        let local = entry.date.formatted(Date.FormatStyle(date: .omitted, time: .shortened).timeZone(.current))
        let away = entry.date.formatted(Date.FormatStyle(date: .omitted, time: .shortened).timeZone(city.timeZone))
        let mark = city.timeZone.abbreviation(for: entry.date) ?? city.name
        return Text("\(local) · \(mark) \(away)")
    }
}

struct WorldWidgetView: View {
    var entry: WidgetEntry
    @Environment(\.widgetFamily) private var family
    @Environment(\.widgetRenderingMode) private var rendering
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let clock = WidgetChrome(entry: entry, colorScheme: colorScheme, monochrome: isMonochrome)
        content(clock)
            .containerBackground(for: .widget) {
                if isMonochrome || rendering == .accented || rendering == .vibrant {
                    AccessoryWidgetBackground()
                } else {
                    clock.caseColor
                }
            }
            .widgetAccentable(clock.monochrome)
    }

    private var isMonochrome: Bool {
        family == .accessoryRectangular || family == .accessoryInline || rendering == .accented
    }

    @ViewBuilder
    private func content(_ clock: WidgetChrome) -> some View {
        if clock.worldCities.isEmpty {
            Text("Add cities in Clock App")
                .font(.footnote)
                .foregroundStyle(clock.textColor)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            switch family {
            case .systemMedium:
                rows(clock, limit: 4, dial: 22)
            case .systemLarge, .systemExtraLarge:
                rows(clock, limit: 6, dial: 32)
            case .accessoryRectangular:
                rectangular(clock)
            case .accessoryInline:
                inline(clock)
            default:
                featured(clock)
            }
        }
    }

    private func featured(_ clock: WidgetChrome) -> some View {
        let city = clock.worldCities[0]
        return VStack(spacing: 4) {
            clock.dial(zone: city.timeZone).aspectRatio(1, contentMode: .fit)
            Text(city.name.uppercased())
                .font(.system(size: 11, weight: .semibold))
                .tracking(1.1)
                .lineLimit(1)
                .foregroundStyle(clock.textColor)
        }
    }

    private func rows(_ clock: WidgetChrome, limit: Int, dial: CGFloat) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(clock.worldCities.prefix(limit))) { city in
                HStack(spacing: 8) {
                    clock.dial(zone: city.timeZone, detail: .minimal)
                        .frame(width: dial, height: dial)
                    Text(city.name)
                        .font(.system(size: 15, weight: .medium))
                        .lineLimit(1)
                    Spacer(minLength: 4)
                    clock.time(zone: city.timeZone)
                        .font(.system(size: 16, weight: .medium))
                        .lineLimit(1)
                }
                .foregroundStyle(clock.textColor)
                .frame(maxHeight: .infinity)
            }
        }
    }

    private func rectangular(_ clock: WidgetChrome) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            ForEach(Array(clock.worldCities.prefix(2))) { city in
                HStack {
                    Text(city.name).lineLimit(1)
                    Spacer()
                    clock.time(zone: city.timeZone)
                }
            }
        }
        .font(.subheadline)
        .foregroundStyle(.primary)
    }

    private func inline(_ clock: WidgetChrome) -> some View {
        let city = clock.worldCities[0]
        let time = entry.date.formatted(Date.FormatStyle(date: .omitted, time: .shortened).timeZone(city.timeZone))
        return Text("\(city.name) \(time)")
    }
}
