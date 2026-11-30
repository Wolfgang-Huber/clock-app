# Clock App

Open the web clock on an iPhone at [https://wolfgang-huber.github.io/clock-app/](https://wolfgang-huber.github.io/clock-app/) after GitHub Pages is set to serve the `main` branch from `/docs`. Add it to the Home Screen for a fullscreen standalone clock. The page is `docs/index.html`.

A quiet analog clock for iPhone and iPad. The dial is **Meridian**: an enamel face, radial hour batons with a longer index at noon, leaf-shaped hands, and a hollow counterweight on the second hand. Day colors are enamels. Night is a separate lume pigment, not a recolor of the enamel.

There is no account, no ads, and no tracking. Settings stay on the device. The placeholder name is **Clock App**; change it before you ship (see below).

The drawing is original. Do not rename the app, the icon, or the screenshots after another clock on the App Store. Apple rejects copycats under guideline 4.1.

This repository does not contain an Xcode project. You generate one with [XcodeGen](https://github.com/yonaskolb/XcodeGen) from `project.yml`, so the project file stays reproducible.

## What you need

- A Mac with Xcode 15.4 or newer (the iOS 17 SDK)
- A paid Apple Developer Program membership
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) 2.38 or newer: `brew install xcodegen`
- An iPhone or iPad on iOS 17 or newer for a real install. The simulator can run the app and the widgets. Alternate icons and haptics need a device.

## 1. Choose your ids

Open `project.yml` and replace these placeholders before you generate the project. Use ids you own. `com.clockapp` is only a placeholder and may already be taken.

| Setting | Placeholder | Example |
| --- | --- | --- |
| `DEVELOPMENT_TEAM` | `TEAMID` | the 10-character Team ID from [developer.apple.com/account](https://developer.apple.com/account) |
| App bundle id | `com.clockapp.ios` | `com.yourname.clockapp` |
| Widget bundle id | `com.clockapp.ios.widgets` | `com.yourname.clockapp.widgets` |
| App Group | `group.com.clockapp.shared` | `group.com.yourname.clockapp` |

The App Group appears in three places. Change all three to the same string:

- `project.yml` (both targets' `com.apple.security.application-groups`)
- `Shared/Support/AppGroup.swift` (`AppGroup.identifier`)

The bundle ids appear only in `project.yml` (`PRODUCT_BUNDLE_IDENTIFIER`). Widget kind strings (`com.clockapp.local` and the others) are internal timeline identifiers. Leave them.

## 2. Generate the Xcode project

From the repository root:

```bash
brew install xcodegen
xcodegen generate
open ClockApp.xcodeproj
```

Run `xcodegen generate` again after any later edit to `project.yml`. The generated `ClockApp.xcodeproj` is gitignored on purpose.

## 3. Register the App Group and signing

1. In Xcode, select the **ClockApp** project, then the **ClockApp** target.
2. Open **Signing & Capabilities**.
3. Check **Automatically manage signing** and choose your Team. Do the same for the **ClockWidgets** target. Both targets must use the same team.
4. Confirm both targets list the App Group from step 1. If Xcode shows a signing error on the group, click the App Groups capability and add that group. Xcode can register it in the developer portal for you.
5. If you prefer the portal: [Identifiers → App Groups](https://developer.apple.com/account/resources/identifiers/list/applicationGroup) → register the group, then enable it on both the app id and the widget id.

The entitlements files are `ClockApp/ClockApp.entitlements` and `ClockWidgets/ClockWidgets.entitlements`. After a regenerate they match `project.yml`.

## 4. Run on a device

1. Plug in the iPhone or iPad, unlock it, and trust the computer.
2. Choose the **ClockApp** scheme and your device.
3. Press Run.

The first launch asks for location only if you later choose **Sunset** in settings. You can deny it. The dial then follows the system Light and Dark appearance.

Tap the dial to open settings. The screen stays awake while the clock is open, and the status bar hides until settings is up.

Widgets: stay in the app once so it can write its settings, then add a widget from the Home Screen or Lock Screen. In the simulator, use the widget gallery the same way. If a widget is blank, the usual cause is that the app and the extension are not signed into the same App Group.

### Tests

With the project generated and a simulator picked:

```bash
xcodebuild test -scheme ClockApp -destination 'platform=iOS Simulator,name=iPhone 16' -quiet
```

The tests cover hand angles, the sunrise equation, palette contrast, the city list, settings, and the wide-screen layout. They do not need a device.

## 5. Archive for the App Store

1. Set the version in `project.yml` (`MARKETING_VERSION`, `CURRENT_PROJECT_VERSION`) and regenerate, or edit it in the target's General tab after generating. If you edit it only in Xcode, the next `xcodegen generate` overwrites it.
2. Choose **Any iOS Device (arm64)** as the run destination. A simulator cannot archive for the store.
3. **Product → Archive**.
4. In the Organizer, **Distribute App → App Store Connect → Upload**.
5. In App Store Connect:
   - Name the listing yourself. Do not use another clock app's name.
   - Age rating 4+.
   - Privacy questionnaire: **Data Not Collected**. Location is used on device for sunrise and is not sent to you. There is no tracking, no advertising, and no account.
   - Export compliance: the app does not use non-exempt encryption. `ITSAppUsesNonExemptEncryption` is already `false`, so Connect should not ask on every build.
6. Screenshots: capture the simulator or a device. Portrait and landscape, iPhone and iPad if you want them featured.

Alternate icons (Porcelain, Ink, Navy, Glacier, Sage, Crimson, Lume) are in the asset catalog and in Settings. They apply to a signed install. The simulator often refuses `setAlternateIconName`.

## Rename the app

The name under the icon is `CFBundleDisplayName` in both:

- `ClockApp/Info.plist`
- `ClockWidgets/Info.plist`

Settings reads that display name from the bundle. The default face is the Clark dial (`Shared/Design/ClarkDial.swift`): Roman numerals baked from Cormorant Garamond outlines, with one serif bar across each numeral, square minute marks, diamond hour marks, and matte charcoal prism hands. Meridian remains a second edition.

## Layout

The clock sizes itself from the window, not from a device list.

- Phone portrait: one dial. With Dual Time on, a smaller second dial stacks underneath, unless **Only in landscape** is on.
- Phone landscape, iPad in either orientation, and a wide unfolded window: two dials side by side when Dual Time is on.
- A narrow Split View or a closed foldable uses the phone layout. An unfolded or large window uses the side-by-side layout.
- iPhone and iPad, including upside down, are all enabled so the phone can sit on a table.

## Dial editions

Colors and editions are different. An enamel (`DialPalette`) recolors the face, markers, and hands together. A lume (`LumeColor`) is what those marks glow with after dark. An edition (`DialStyle`) owns the geometry.

`DialStyle` has four drawing methods: `drawFace`, `drawMarkers`, `drawNumerals`, and `drawHands`. Meridian is the only edition today. To add another, such as a Home dial with its own numerals and hand shapes:

1. Add a type that conforms to `DialStyle` (see `Shared/Design/MeridianDial.swift`).
2. Add a `case` in `DialStyleRegistry.draw` in `Shared/Design/DialStyle.swift`.
3. Append a `DialStyleRegistry.Edition` so Settings lists it.

Do not add that edition as another color. Shuffle already picks among editions, enamels, and lumes.

## Day, night, and the second hand

Eighteen day enamels and fourteen lume colors ship in `Shared/Design/DialPalette.swift` and `LumeColor.swift`.

Night follows one of:

- **System**, the phone's Light and Dark appearance
- **Sunset**, from a one-shot location fix. With no fix, or above the Arctic when the sun does not set, it falls back to the system appearance. The sunrise math is the standard civil equation (about a minute), tested against New York, London, and Sydney.
- **Schedule**, a start and end clock time, crossing midnight when the start is later than the end

Both dials share that night decision. It describes the room you are in, not the remote city's afternoon.

The second hand has three movements:

- **Sweep** steps eight times a second (28,800 beats per hour)
- **Tick** steps once a second
- **Glide** moves continuously

Sound is a short synthesized tick (no audio file) and respects the mute switch. Haptics tap once a second. Sweep can still tick eight times a second when sound is on. Reduce Motion uses the one-step tick.

Dial Shuffle rolls a new edition, enamel, and lume each cold launch and writes that roll for the widgets. Turning it off returns to the enamel you picked.

Burn-in protection drifts the dial by a few points. It does not change the time.

## Widgets

Three widgets, each in small, medium, large, and extra-large (iPad), plus Lock Screen families:

| Widget | Home Screen | Lock Screen |
| --- | --- | --- |
| Local Time | small, medium, large | circular, rectangular, inline |
| Dual Time | small, medium, large | rectangular, inline |
| World Clock | small, medium, large | rectangular, inline |

Configure a widget with **Match App** on to follow the app, including sunset or the schedule, the shuffled enamel, and the city list. Turn **Match App** off to pick a dial, a lume, day or night, and (for Dual Time and World Clock) a city. The World Clock list itself is edited in the app, up to eight cities. A featured city is pinned first when Match App is off.

StandBy is a large, usually dark presentation of the small widget. With Match App and System appearance, a dark StandBy shows the lume dial. You can also force Night on that widget.

### How the hands stay honest

WidgetKit does not run a live second hand for third-party apps. The private `_clockHandRotationEffect` API is intentionally not used; it is undocumented and a review risk.

Each widget timeline contains:

- one entry per second for 90 seconds, so a glance shows the correct second
- one entry per minute for the next six hours, so the hour and minute hands stay right if a reload is late
- a request to reload about 75 seconds later, to open a fresh per-second window

Limits, which are Apple's, not this app's:

- The system may delay that reload. Until it arrives, the second hand rests on the minute while the hour and minute hands follow the per-minute entries.
- There is no smooth sweep on the Home Screen. Sweep, tick, and glide are the in-app movement. A widget draws the hand at the entry's time.
- Digital times on the widgets are formatted in the city's time zone, not the phone's zone.
- Lock Screen accessories are monochrome, because that is how the system draws them. They use the same angles.
- Tinted Home Screen widgets (accented rendering) drop the enamel and use the system tint.

The shared planner is `TimelinePlan` in `Shared/Time/Appearance.swift`.

## Cities

`Shared/Model/CityCatalog.swift` is a built-in list of 159 cities and IANA time zones, including half-hour and 45-minute offsets (Kathmandu, Adelaide, Tehran, Newfoundland). Search is diacritic-insensitive. Nothing is downloaded.

## Project map

```
project.yml                 XcodeGen spec
Shared/                     compiled into the app and the widget
  Design/                   palettes, lume, DialStyle, Meridian, DialFaceView
  Model/                    settings, cities
  Time/                     hand angles, sunrise, night, widget timeline
  Support/                  App Group id, RGB
ClockApp/                   SwiftUI app, settings, tick, location
ClockWidgets/               WidgetKit extension and App Intents
ClockAppTests/              unit tests
scripts/render_previews.py  drawing port used for the PNGs in docs/previews
```

Previews in `docs/previews` are generated by the Python port of the Meridian geometry (Inter is only a stand-in for San Francisco). Regenerate with `python3 scripts/render_previews.py` if you change the dial. The app does not depend on Python.
