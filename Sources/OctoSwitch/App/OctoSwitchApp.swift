import SwiftUI

struct OctoSwitchApp: App {
    @StateObject private var state = AppState()

    var body: some Scene {
        MenuBarExtra {
            MenuBarView().environmentObject(state)
        } label: {
            MenuBarLabel().environmentObject(state)
        }
        .menuBarExtraStyle(.window)

        Window("OctoSwitch", id: AppState.settingsWindowID) {
            SettingsView().environmentObject(state)
        }
        .windowResizability(.contentSize)
    }
}
