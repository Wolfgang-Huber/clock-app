import SwiftUI
import UIKit

enum ClockArrangement: Equatable {
    case single(CGFloat)
    case sideBySide(CGFloat)
    case stacked(primary: CGFloat, secondary: CGFloat)
}

enum ClockLayout {
    /// Wide windows (iPad, landscape, an unfolded foldable) put two dials side by side.
    /// A closed foldable or a phone in portrait stacks them, or hides the second dial.
    static func arrange(width: CGFloat, height: CGFloat, dual: Bool) -> ClockArrangement {
        let width = max(width, 1)
        let height = max(height, 1)
        if !dual {
            let spaciousPortrait = min(width, height) >= 700 && height > width
            let scale: CGFloat = spaciousPortrait ? 0.70 : 0.90
            return .single(max(120, min(width, height) * scale))
        }

        let landscape = width > height + 12
        let spacious = min(width, height) >= 700 || width >= 820
        let labelReserve: CGFloat = spacious ? 40 : 56
        if landscape || spacious {
            let gutter: CGFloat = spacious ? 36 : 16
            let diameter = min((width - gutter) / 2, height - labelReserve)
            if diameter >= 132 {
                return .sideBySide(diameter)
            }
        }
        let primary = max(120, min(width * 0.78, (height - 56) * 0.58))
        let secondary = max(96, min(width * 0.50, (height - 56) * 0.32, primary * 0.72))
        return .stacked(primary: primary, secondary: secondary)
    }
}

struct ClockScreen: View {
    @Environment(SettingsStore.self) private var store
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("clock.hint.dismissed") private var hintDismissed = false
    @State private var showSettings = false
    @State private var showHint = false

    var body: some View {
        timeline
            .statusBarHidden(!showSettings)
            .persistentSystemOverlays(showSettings ? .automatic : .hidden)
            .sheet(isPresented: $showSettings) {
                SettingsView()
                    .environment(store)
            }
            .onAppear {
                UIApplication.shared.isIdleTimerDisabled = true
                guard !hintDismissed else { return }
                showHint = true
                Task {
                    try? await Task.sleep(for: .seconds(4.5))
                    withAnimation(.easeOut(duration: 0.6)) { showHint = false }
                    hintDismissed = true
                }
            }
    }

    @ViewBuilder
    private var timeline: some View {
        if pacedMovement == .mechanical {
            TimelineView(.animation(minimumInterval: 1.0 / 8.0)) { context in
                stage(at: context.date)
            }
        } else if pacedMovement == .glide {
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
                stage(at: context.date)
            }
        } else {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                stage(at: context.date)
            }
        }
    }

    private var pacedMovement: SecondMovement {
        reduceMotion ? .quartz : store.settings.movement
    }

    private func stage(at date: Date) -> some View {
        let settings = store.settings
        let night = isNight(settings, at: date)
        let palette = settings.activePalette
        let background = palette.screenCase(night: night).color
        let beat = HandAnglesCalculator.beatIndex(at: date, movement: pacedMovement)

        return ZStack {
            background.ignoresSafeArea()
            GeometryReader { geo in
                let dual = settings.showsDual(width: geo.size.width, height: geo.size.height)
                let arrangement = ClockLayout.arrange(width: geo.size.width, height: geo.size.height, dual: dual)
                let shift = BurnIn.offset(at: date, enabled: settings.burnInProtection)
                clocks(arrangement, date: date, settings: settings, night: night)
                    .frame(width: geo.size.width, height: geo.size.height)
                    .offset(x: shift.width, y: shift.height)
            }
            if showHint {
                Text("Tap the dial for settings")
                    .font(.system(size: 13, weight: .medium))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(.bottom, 28)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .transition(.opacity)
                    .allowsHitTesting(false)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { showSettings = true }
        .onChange(of: beat) { _, newBeat in
            guard scenePhase == .active else { return }
            guard settings.showSeconds else { return }
            guard settings.tickSound || settings.tickHaptics else { return }
            TickFeedback.shared.play(
                movement: pacedMovement,
                sound: settings.tickSound,
                haptics: settings.tickHaptics,
                beat: newBeat
            )
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spokenLabel(at: date, settings: settings))
        .accessibilityHint("Opens settings")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { showSettings = true }
    }

    private func isNight(_ settings: ClockSettings, at date: Date) -> Bool {
        AppearanceResolver.isNight(
            at: date,
            mode: settings.appearance,
            colorScheme: colorScheme,
            latitude: settings.latitude,
            longitude: settings.longitude,
            timeZone: .current,
            nightStartMinutes: settings.nightStartMinutes,
            nightEndMinutes: settings.nightEndMinutes
        )
    }

    @ViewBuilder
    private func clocks(_ arrangement: ClockArrangement, date: Date, settings: ClockSettings, night: Bool) -> some View {
        let secondary = CityCatalog.city(id: settings.dualCityID)
        switch arrangement {
        case .single(let diameter):
            dial(title: nil, date: date, zone: .current, diameter: diameter, settings: settings, night: night)
        case .sideBySide(let diameter):
            HStack(spacing: 16) {
                dial(title: "Local", date: date, zone: .current, diameter: diameter, settings: settings, night: night)
                dial(
                    title: secondary?.name ?? "City",
                    date: date,
                    zone: secondary?.timeZone ?? .current,
                    diameter: diameter,
                    settings: settings,
                    night: night
                )
            }
        case .stacked(let primary, let secondaryDiameter):
            VStack(spacing: 8) {
                dial(title: "Local", date: date, zone: .current, diameter: primary, settings: settings, night: night)
                dial(
                    title: secondary?.name ?? "City",
                    date: date,
                    zone: secondary?.timeZone ?? .current,
                    diameter: secondaryDiameter,
                    settings: settings,
                    night: night
                )
            }
        }
    }

    private func dial(
        title: String?,
        date: Date,
        zone: TimeZone,
        diameter: CGFloat,
        settings: ClockSettings,
        night: Bool
    ) -> some View {
        let ink = night ? settings.activeLume.core.color : settings.activePalette.text.color
        return VStack(spacing: max(6, diameter * 0.03)) {
            DialFaceView(
                date: date,
                timeZone: zone,
                styleID: settings.activeStyleID,
                palette: settings.activePalette,
                lume: settings.activeLume,
                isNight: night,
                movement: pacedMovement,
                showSeconds: settings.showSeconds
            )
            .frame(width: diameter, height: diameter)
            if let title {
                Text(title)
                    .font(.system(size: max(11, diameter * 0.04), weight: .medium))
                    .tracking(1.5)
                    .textCase(.uppercase)
                    .foregroundStyle(ink.opacity(0.72))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
        }
    }

    private func spokenLabel(at date: Date, settings: ClockSettings) -> String {
        let local = date.formatted(Date.FormatStyle(date: .omitted, time: .standard).timeZone(.current))
        guard settings.dualEnabled, let city = CityCatalog.city(id: settings.dualCityID) else {
            return local
        }
        let other = date.formatted(Date.FormatStyle(date: .omitted, time: .standard).timeZone(city.timeZone))
        return "Local \(local). \(city.name) \(other)"
    }
}

#Preview("Clock") {
    ClockScreen()
        .environment(SettingsStore(preview: .preset))
}
