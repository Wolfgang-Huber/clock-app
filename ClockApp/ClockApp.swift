import SwiftUI
import UIKit

@main
struct ClockApp: App {
    @State private var store = SettingsStore()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ClockScreen()
                .environment(store)
                .onChange(of: scenePhase) { _, phase in
                    UIApplication.shared.isIdleTimerDisabled = phase == .active
                    if phase != .active {
                        TickFeedback.shared.stop()
                    }
                }
        }
    }
}
