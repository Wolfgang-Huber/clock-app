import AppIntents
import WidgetKit

struct WidgetEntry: TimelineEntry {
    var date: Date
    var styleID: String
    var paletteID: String
    var lumeID: String
    var appearance: AppearanceMode
    var latitude: Double?
    var longitude: Double?
    var nightStartMinutes: Int
    var nightEndMinutes: Int
    var movement: SecondMovement
    var nightOverride: NightOverride
    var secondaryCityID: String?
    var worldCityIDs: [String]
    var localLabel: String

    static let sample: WidgetEntry = {
        let settings = ClockSettings.preset
        return WidgetEntry(
            date: .now,
            styleID: settings.styleID,
            paletteID: settings.paletteID,
            lumeID: settings.lumeID,
            appearance: settings.appearance,
            latitude: nil,
            longitude: nil,
            nightStartMinutes: settings.nightStartMinutes,
            nightEndMinutes: settings.nightEndMinutes,
            movement: settings.movement,
            nightOverride: .automatic,
            secondaryCityID: settings.dualCityID,
            worldCityIDs: settings.worldCityIDs,
            localLabel: "Local"
        )
    }()
}

enum WidgetResolver {
    static func timeline(make: (Date) -> WidgetEntry) -> Timeline<WidgetEntry> {
        let now = Date()
        let entries = TimelinePlan.dates(from: now).map(make)
        return Timeline(entries: entries, policy: .after(TimelinePlan.reload(after: now)))
    }

    static func local(_ intent: LocalClockIntent, at date: Date) -> WidgetEntry {
        base(
            at: date,
            matchApp: intent.matchApp,
            paletteID: intent.palette?.id,
            lumeID: intent.lume?.id,
            night: intent.night,
            secondaryCityID: nil,
            featuredCityID: nil,
            wantsSecondary: false,
            wantsWorld: false
        )
    }

    static func dual(_ intent: DualClockIntent, at date: Date) -> WidgetEntry {
        base(
            at: date,
            matchApp: intent.matchApp,
            paletteID: intent.palette?.id,
            lumeID: intent.lume?.id,
            night: intent.night,
            secondaryCityID: intent.city?.id,
            featuredCityID: nil,
            wantsSecondary: true,
            wantsWorld: false
        )
    }

    static func world(_ intent: WorldClockIntent, at date: Date) -> WidgetEntry {
        base(
            at: date,
            matchApp: intent.matchApp,
            paletteID: intent.palette?.id,
            lumeID: intent.lume?.id,
            night: intent.night,
            secondaryCityID: nil,
            featuredCityID: intent.city?.id,
            wantsSecondary: false,
            wantsWorld: true
        )
    }

    private static func base(
        at date: Date,
        matchApp: Bool,
        paletteID: String?,
        lumeID: String?,
        night: WidgetNight,
        secondaryCityID: String?,
        featuredCityID: String?,
        wantsSecondary: Bool,
        wantsWorld: Bool
    ) -> WidgetEntry {
        let settings = ClockSettings.load()
        let styleID = settings.activeStyleID
        let resolvedPalette = matchApp ? settings.activePaletteID : (paletteID ?? settings.activePaletteID)
        let resolvedLume = matchApp ? settings.activeLumeID : (lumeID ?? settings.activeLumeID)
        let override: NightOverride
        if matchApp {
            override = .automatic
        } else {
            switch night {
            case .automatic: override = .system
            case .day: override = .day
            case .night: override = .night
            }
        }

        var secondary: String?
        if wantsSecondary {
            if matchApp {
                secondary = settings.dualCityID
            } else {
                secondary = secondaryCityID ?? settings.dualCityID
            }
        }

        var cities: [String] = []
        if wantsWorld {
            cities = settings.worldCityIDs
            if !matchApp, let featuredCityID, !featuredCityID.isEmpty {
                cities.removeAll { $0 == featuredCityID }
                cities.insert(featuredCityID, at: 0)
            }
        }

        return WidgetEntry(
            date: date,
            styleID: styleID,
            paletteID: resolvedPalette,
            lumeID: resolvedLume,
            appearance: settings.appearance,
            latitude: settings.latitude,
            longitude: settings.longitude,
            nightStartMinutes: settings.nightStartMinutes,
            nightEndMinutes: settings.nightEndMinutes,
            movement: settings.movement,
            nightOverride: override,
            secondaryCityID: secondary,
            worldCityIDs: cities,
            localLabel: settings.placeName ?? "Local"
        )
    }
}

struct LocalTimeline: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> WidgetEntry { WidgetEntry.sample }

    func snapshot(for configuration: LocalClockIntent, in context: Context) async -> WidgetEntry {
        WidgetResolver.local(configuration, at: Date())
    }

    func timeline(for configuration: LocalClockIntent, in context: Context) async -> Timeline<WidgetEntry> {
        WidgetResolver.timeline { WidgetResolver.local(configuration, at: $0) }
    }
}

struct DualTimeline: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> WidgetEntry { WidgetEntry.sample }

    func snapshot(for configuration: DualClockIntent, in context: Context) async -> WidgetEntry {
        WidgetResolver.dual(configuration, at: Date())
    }

    func timeline(for configuration: DualClockIntent, in context: Context) async -> Timeline<WidgetEntry> {
        WidgetResolver.timeline { WidgetResolver.dual(configuration, at: $0) }
    }
}

struct WorldTimeline: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> WidgetEntry { WidgetEntry.sample }

    func snapshot(for configuration: WorldClockIntent, in context: Context) async -> WidgetEntry {
        WidgetResolver.world(configuration, at: Date())
    }

    func timeline(for configuration: WorldClockIntent, in context: Context) async -> Timeline<WidgetEntry> {
        WidgetResolver.timeline { WidgetResolver.world(configuration, at: $0) }
    }
}
