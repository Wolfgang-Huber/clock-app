import SwiftUI
import WidgetKit

struct LocalTimeWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "com.clockapp.local", intent: LocalClockIntent.self, provider: LocalTimeline()) { entry in
            LocalWidgetView(entry: entry)
        }
        .configurationDisplayName("Local Time")
        .description("An analog dial for the time where you are.")
        .supportedFamilies([
            .systemSmall, .systemMedium, .systemLarge, .systemExtraLarge,
            .accessoryCircular, .accessoryRectangular, .accessoryInline
        ])
    }
}

struct DualTimeWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "com.clockapp.dual", intent: DualClockIntent.self, provider: DualTimeline()) { entry in
            DualWidgetView(entry: entry)
        }
        .configurationDisplayName("Dual Time")
        .description("Two dials: here, and one other city.")
        .supportedFamilies([
            .systemSmall, .systemMedium, .systemLarge, .systemExtraLarge,
            .accessoryRectangular, .accessoryInline
        ])
    }
}

struct WorldClockWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "com.clockapp.world", intent: WorldClockIntent.self, provider: WorldTimeline()) { entry in
            WorldWidgetView(entry: entry)
        }
        .configurationDisplayName("World Clock")
        .description("A short list of cities, with the time beside each.")
        .supportedFamilies([
            .systemSmall, .systemMedium, .systemLarge, .systemExtraLarge,
            .accessoryRectangular, .accessoryInline
        ])
    }
}

@main
struct ClockWidgetsBundle: WidgetBundle {
    var body: some Widget {
        LocalTimeWidget()
        DualTimeWidget()
        WorldClockWidget()
    }
}

#Preview(as: .systemSmall) {
    LocalTimeWidget()
} timeline: {
    WidgetEntry.sample
}
