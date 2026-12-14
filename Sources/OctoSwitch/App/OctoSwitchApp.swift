import SwiftUI

struct OctoSwitchApp: App {
    @StateObject private var state = AppState()

    var body: some Scene {
        MenuBarExtra {
            MenuBarView().environmentObject(state)
        } label: {
            MenuBarLabel().environmentObject(state)
        }
        .menuBarExtraStyle(.menu)

        Window("OctoSwitch", id: AppState.settingsWindowID) {
            SettingsView().environmentObject(state)
        }
        .windowResizability(.contentSize)
    }
}
