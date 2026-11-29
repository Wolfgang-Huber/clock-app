import SwiftUI
import UIKit

private enum CityPick: Hashable {
    case dual
    case world
}

private struct IconChoice: Identifiable {
    var id: String
    var title: String
    var paletteID: String
    var night: Bool
    var lumeID: String

    var alternateName: String? { id == "AppIcon" ? nil : id }
}

struct SettingsView: View {
    @Environment(SettingsStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.openURL) private var openURL
    @State private var currentIcon: String?
    @State private var iconMessage: String?

    private let icons: [IconChoice] = [
        IconChoice(id: "AppIcon", title: "Porcelain", paletteID: "porcelain", night: false, lumeID: "c3"),
        IconChoice(id: "AppIconInk", title: "Ink", paletteID: "ink", night: false, lumeID: "c3"),
        IconChoice(id: "AppIconNavy", title: "Navy", paletteID: "navy", night: false, lumeID: "c3"),
        IconChoice(id: "AppIconGlacier", title: "Glacier", paletteID: "glacier", night: false, lumeID: "c3"),
        IconChoice(id: "AppIconSage", title: "Sage", paletteID: "sage", night: false, lumeID: "c3"),
        IconChoice(id: "AppIconCrimson", title: "Crimson", paletteID: "crimson", night: false, lumeID: "c3"),
        IconChoice(id: "AppIconLume", title: "Lume", paletteID: "ink", night: true, lumeID: "c3")
    ]

    var body: some View {
        let night = clockIsNight
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    editionSection
                    paletteSection
                    nightSection
                    movementSection
                    dualSection
                    worldSection
                    displaySection
                    iconSection
                    footer
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 28)
            }
            .background(chrome.background.ignoresSafeArea())
            .navigationDestination(for: CityPick.self) { pick in
                switch pick {
                case .dual:
                    CitySearchView(selectedID: store.settings.dualCityID) { city in
                        store.setDualCity(city.id)
                    }
                case .world:
                    CitySearchView(selectedID: nil) { city in
                        store.addWorldCity(city.id)
                    }
                }
            }
        }
        .preferredColorScheme(night ? .dark : nil)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(28)
        .onAppear { currentIcon = UIApplication.shared.alternateIconName }
    }

    private var clockIsNight: Bool {
        let settings = store.settings
        return AppearanceResolver.isNight(
            at: Date(),
            mode: settings.appearance,
            colorScheme: colorScheme,
            latitude: settings.latitude,
            longitude: settings.longitude,
            timeZone: .current,
            nightStartMinutes: settings.nightStartMinutes,
            nightEndMinutes: settings.nightEndMinutes
        )
    }

    private var chrome: SettingsChrome { SettingsChrome(scheme: colorScheme) }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("Settings")
                .font(.system(size: 34, weight: .medium, design: .serif))
                .foregroundStyle(chrome.primary)
            Spacer()
            Button("Done") { dismiss() }
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(chrome.primary)
        }
        .padding(.top, 8)
    }

    private var editionSection: some View {
        section("Edition") {
            VStack(spacing: 8) {
                ForEach(DialStyleRegistry.editions) { edition in
                    let selected = store.settings.activeStyleID == edition.id
                    Button {
                        store.setStyle(edition.id)
                    } label: {
                        HStack(alignment: .firstTextBaseline) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(edition.name)
                                    .font(.system(size: 17, weight: .semibold))
                                Text(edition.blurb)
                                    .font(.system(size: 13))
                                    .foregroundStyle(selected ? chrome.background.opacity(0.8) : chrome.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: 12)
                            if selected {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 14, weight: .semibold))
                            }
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(selected ? chrome.primary : chrome.background, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .foregroundStyle(selected ? chrome.background : chrome.primary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
        }
    }

    private var paletteSection: some View {
        section("Dial") {
            VStack(alignment: .leading, spacing: 12) {
                Text(store.settings.activePalette.name)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(chrome.primary)
                Text("Enamel, markers, and hands recolor together.")
                    .font(.system(size: 13))
                    .foregroundStyle(chrome.secondary)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 52, maximum: 68), spacing: 8)], spacing: 8) {
                    ForEach(DialPalette.all) { palette in
                        swatch(palette: palette, night: false, lume: store.settings.activeLume, selected: palette.id == store.settings.activePaletteID) {
                            store.setPalette(palette.id)
                        }
                        .accessibilityLabel(palette.name)
                    }
                }
            }
        }
    }

    private var nightSection: some View {
        section("Night") {
            VStack(alignment: .leading, spacing: 14) {
                Picker("Appearance", selection: appearanceBinding) {
                    ForEach(AppearanceMode.allCases) { mode in
                        Text(mode.title).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                Text(appearanceDetail)
                    .font(.system(size: 13))
                    .foregroundStyle(chrome.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                if store.settings.appearance == .solar {
                    solarControls
                }
                if store.settings.appearance == .schedule {
                    DatePicker("Night begins", selection: nightStartBinding, displayedComponents: .hourAndMinute)
                    DatePicker("Night ends", selection: nightEndBinding, displayedComponents: .hourAndMinute)
                }

                Text(store.settings.activeLume.name)
                    .font(.system(size: 17, weight: .semibold))
                    .padding(.top, 4)
                Text("One pigment for the whole dial, the way lume is mixed.")
                    .font(.system(size: 13))
                    .foregroundStyle(chrome.secondary)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 52, maximum: 68), spacing: 8)], spacing: 8) {
                    ForEach(LumeColor.all) { lume in
                        swatch(palette: store.settings.activePalette, night: true, lume: lume, selected: lume.id == store.settings.activeLumeID) {
                            store.setLume(lume.id)
                        }
                        .accessibilityLabel(lume.name)
                    }
                }
            }
        }
    }

    private var solarControls: some View {
        VStack(alignment: .leading, spacing: 8) {
            if store.isLocating {
                Text("Finding your location…")
                    .font(.system(size: 15, weight: .medium))
            } else if let place = store.settings.placeName, store.settings.latitude != nil {
                Text("Using \(place).")
                    .font(.system(size: 15, weight: .medium))
            } else if store.settings.latitude != nil {
                Text("A location is saved on this iPhone.")
                    .font(.system(size: 15, weight: .medium))
            } else {
                Text("No location yet. Until there is one, the dial follows the system appearance.")
                    .font(.system(size: 13))
                    .foregroundStyle(chrome.secondary)
            }
            if store.locationAccess == .denied && store.settings.latitude == nil {
                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        openURL(url)
                    }
                }
                .buttonStyle(.bordered)
            } else {
                Button(store.settings.latitude == nil ? "Use My Location" : "Update Location") {
                    store.requestLocation()
                }
                .buttonStyle(.bordered)
            }
        }
    }

    private var movementSection: some View {
        section("Seconds") {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(SecondMovement.allCases) { movement in
                    let selected = store.settings.movement == movement
                    Button {
                        store.setMovement(movement)
                    } label: {
                        HStack(alignment: .firstTextBaseline) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(movement.title)
                                    .font(.system(size: 16, weight: .semibold))
                                Text(movement.detail)
                                    .font(.system(size: 13))
                                    .foregroundStyle(selected ? chrome.background.opacity(0.78) : chrome.secondary)
                            }
                            Spacer()
                            if selected {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 13, weight: .semibold))
                            }
                        }
                        .padding(12)
                        .background(selected ? chrome.primary : chrome.background, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .foregroundStyle(selected ? chrome.background : chrome.primary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
                Toggle(isOn: soundBinding) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Ticking sound")
                        Text(store.settings.movement == .glide ? "The glide hand is silent." : "A soft tick. The mute switch still wins.")
                            .font(.system(size: 13))
                            .foregroundStyle(chrome.secondary)
                    }
                }
                .disabled(store.settings.movement == .glide || !store.settings.showSeconds)
                Toggle(isOn: secondsBinding) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Seconds hand")
                        Text(store.settings.showSeconds ? "Sweep, tick, or glide." : "A thin hand. Off on the Clark dial, as on the tower clock.")
                            .font(.system(size: 13))
                            .foregroundStyle(chrome.secondary)
                    }
                }
                Toggle(isOn: hapticsBinding) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Light haptics")
                        Text("A tap each second. Sweep still sounds eight times a second.")
                            .font(.system(size: 13))
                            .foregroundStyle(chrome.secondary)
                    }
                }
                .disabled(store.settings.movement == .glide || !store.settings.showSeconds)
            }
            .tint(chrome.primary)
        }
    }

    private var dualSection: some View {
        section("Dual time") {
            VStack(alignment: .leading, spacing: 12) {
                Toggle(isOn: dualBinding) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Second clock")
                        Text("Side by side on iPad, in landscape, and on a wide unfolded screen.")
                            .font(.system(size: 13))
                            .foregroundStyle(chrome.secondary)
                    }
                }
                Toggle(isOn: landscapeBinding) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Only in landscape")
                        Text("Portrait keeps a single dial, even on iPad.")
                            .font(.system(size: 13))
                            .foregroundStyle(chrome.secondary)
                    }
                }
                .disabled(!store.settings.dualEnabled)
                if let city = CityCatalog.city(id: store.settings.dualCityID) {
                    NavigationLink(value: CityPick.dual) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(city.name)
                                    .font(.system(size: 16, weight: .medium))
                                Text(city.detail())
                                    .font(.system(size: 13))
                                    .foregroundStyle(chrome.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(chrome.secondary)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .tint(chrome.primary)
        }
    }

    private var worldSection: some View {
        section("World clock") {
            VStack(alignment: .leading, spacing: 10) {
                Text("The World Clock widget reads this list. Up to eight cities.")
                    .font(.system(size: 13))
                    .foregroundStyle(chrome.secondary)
                if store.settings.worldCityIDs.isEmpty {
                    Text("No cities yet.")
                        .font(.system(size: 15, weight: .medium))
                } else {
                    ForEach(store.settings.worldCityIDs, id: \.self) { id in
                        if let city = CityCatalog.city(id: id) {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(city.name)
                                        .font(.system(size: 16, weight: .medium))
                                    Text(city.offsetLabel())
                                        .font(.system(size: 13))
                                        .foregroundStyle(chrome.secondary)
                                }
                                Spacer()
                                Button {
                                    store.removeWorldCity(id)
                                } label: {
                                    Image(systemName: "minus.circle.fill")
                                        .font(.system(size: 18))
                                        .foregroundStyle(chrome.secondary)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Remove \(city.name)")
                            }
                        }
                    }
                }
                if store.settings.worldCityIDs.count < 8 {
                    NavigationLink(value: CityPick.world) {
                        Label("Add a city", systemImage: "plus")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var displaySection: some View {
        section("Display") {
            VStack(alignment: .leading, spacing: 14) {
                Toggle(isOn: shuffleBinding) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Dial shuffle")
                        Text("A new enamel and lume each time Clock App opens. Widgets follow until the next launch.")
                            .font(.system(size: 13))
                            .foregroundStyle(chrome.secondary)
                    }
                }
                Toggle(isOn: burnBinding) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Burn-in protection")
                        Text("The dial drifts a few pixels so a still image does not mark the screen.")
                            .font(.system(size: 13))
                            .foregroundStyle(chrome.secondary)
                    }
                }
                Text("The screen stays awake while the clock is open.")
                    .font(.system(size: 13))
                    .foregroundStyle(chrome.secondary)
                Text("Home Screen dials keep the right hour and minute. The second hand is exact for about a minute, then rests on the minute until the system allows another refresh.")
                    .font(.system(size: 13))
                    .foregroundStyle(chrome.secondary)
            }
            .tint(chrome.primary)
        }
    }

    private var iconSection: some View {
        section("Icon") {
            VStack(alignment: .leading, spacing: 12) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(icons) { icon in
                            Button {
                                apply(icon)
                            } label: {
                                VStack(spacing: 6) {
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(DialPalette.resolve(icon.paletteID).screenCase(night: icon.night).color)
                                        .frame(width: 64, height: 64)
                                        .overlay {
                                            DialFaceView(
                                                date: SampleClock.tenTen,
                                                timeZone: .current,
                                                styleID: store.settings.activeStyleID,
                                                palette: DialPalette.resolve(icon.paletteID),
                                                lume: LumeColor.resolve(icon.lumeID),
                                                isNight: icon.night,
                                                movement: .quartz,
                                                detail: .minimal
                                            )
                                            .padding(7)
                                        }
                                        .overlay {
                                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                .strokeBorder(currentIcon == icon.alternateName ? chrome.primary : .clear, lineWidth: 2)
                                        }
                                    Text(icon.title)
                                        .font(.system(size: 11, weight: .medium))
                                        .foregroundStyle(chrome.secondary)
                                }
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(icon.title)
                            .accessibilityAddTraits(currentIcon == icon.alternateName ? .isSelected : [])
                        }
                    }
                    .padding(.vertical, 2)
                }
                if let iconMessage {
                    Text(iconMessage)
                        .font(.system(size: 13))
                        .foregroundStyle(chrome.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(appName)
                .font(.system(size: 13, weight: .semibold))
            Text("Version \(version)")
            Text("Time stays on this device. No account, no ads, no tracking.")
        }
        .font(.system(size: 13))
        .foregroundStyle(chrome.secondary)
        .padding(.top, 4)
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(.system(size: 12, weight: .semibold))
                .tracking(1.4)
                .foregroundStyle(chrome.secondary)
            content()
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(chrome.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }

    private func swatch(palette: DialPalette, night: Bool, lume: LumeColor, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            DialFaceView(
                date: SampleClock.tenTen,
                timeZone: .current,
                styleID: store.settings.activeStyleID,
                palette: palette,
                lume: lume,
                isNight: night,
                movement: .quartz,
                detail: .minimal
            )
            .frame(width: 48, height: 48)
            .overlay {
                Circle().strokeBorder(selected ? chrome.primary : Color.clear, lineWidth: 2).padding(-3)
            }
            .padding(4)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private var appearanceDetail: String {
        switch store.settings.appearance {
        case .system:
            return "Follows Light and Dark appearance."
        case .solar:
            return "Dims from sunset to sunrise. The fix never leaves this iPhone."
        case .schedule:
            return "Night runs from the first time to the second, across midnight when it needs to."
        }
    }

    private var appearanceBinding: Binding<AppearanceMode> {
        Binding(get: { store.settings.appearance }, set: { store.setAppearance($0) })
    }

    private var secondsBinding: Binding<Bool> {
        Binding(get: { store.settings.showSeconds }, set: { store.setShowSeconds($0) })
    }

    private var soundBinding: Binding<Bool> {
        Binding(get: { store.settings.tickSound }, set: { store.setTickSound($0) })
    }

    private var hapticsBinding: Binding<Bool> {
        Binding(get: { store.settings.tickHaptics }, set: { store.setTickHaptics($0) })
    }

    private var dualBinding: Binding<Bool> {
        Binding(get: { store.settings.dualEnabled }, set: { store.setDualEnabled($0) })
    }

    private var landscapeBinding: Binding<Bool> {
        Binding(get: { store.settings.dualOnlyLandscape }, set: { store.setDualOnlyLandscape($0) })
    }

    private var shuffleBinding: Binding<Bool> {
        Binding(get: { store.settings.shuffle }, set: { store.setShuffle($0) })
    }

    private var burnBinding: Binding<Bool> {
        Binding(get: { store.settings.burnInProtection }, set: { store.setBurnIn($0) })
    }

    private var nightStartBinding: Binding<Date> {
        Binding(
            get: { SampleClock.date(minutes: store.settings.nightStartMinutes) },
            set: { store.setNightStart(SampleClock.minutes(from: $0)) }
        )
    }

    private var nightEndBinding: Binding<Date> {
        Binding(
            get: { SampleClock.date(minutes: store.settings.nightEndMinutes) },
            set: { store.setNightEnd(SampleClock.minutes(from: $0)) }
        )
    }

    private func apply(_ icon: IconChoice) {
        UIApplication.shared.setAlternateIconName(icon.alternateName) { error in
            let message = error?.localizedDescription
            Task { @MainActor in
                if let message {
                    iconMessage = "Alternate icons need a signed install. \(message)"
                } else {
                    iconMessage = nil
                    currentIcon = icon.alternateName
                }
            }
        }
    }

    private var appName: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? "Clock App"
    }

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
    }
}

private struct SettingsChrome {
    var scheme: ColorScheme

    var background: Color {
        scheme == .dark ? Color(red: 0.067, green: 0.067, blue: 0.074) : Color(red: 0.957, green: 0.945, blue: 0.922)
    }

    var card: Color {
        scheme == .dark ? Color(red: 0.110, green: 0.110, blue: 0.122) : .white
    }

    var primary: Color {
        scheme == .dark ? Color(red: 0.956, green: 0.945, blue: 0.918) : Color(red: 0.110, green: 0.110, blue: 0.110)
    }

    var secondary: Color {
        scheme == .dark ? Color(red: 0.663, green: 0.643, blue: 0.608) : Color(red: 0.431, green: 0.408, blue: 0.376)
    }
}

private enum SampleClock {
    static let tenTen: Date = {
        var parts = DateComponents()
        parts.calendar = Calendar(identifier: .gregorian)
        parts.year = 2026
        parts.month = 6
        parts.day = 21
        parts.hour = 10
        parts.minute = 10
        parts.second = 30
        return parts.date ?? Date()
    }()

    static func date(minutes: Int) -> Date {
        var parts = DateComponents()
        parts.calendar = Calendar(identifier: .gregorian)
        parts.year = 2026
        parts.month = 1
        parts.day = 1
        parts.hour = minutes / 60
        parts.minute = minutes % 60
        return parts.date ?? Date()
    }

    static func minutes(from date: Date) -> Int {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }
}
