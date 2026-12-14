import SwiftUI

struct GHTMApp: App {
    @StateObject private var state = AppState()

    var body: some Scene {
        MenuBarExtra {
            MenuBarView().environmentObject(state)
        } label: {
            MenuBarLabel().environmentObject(state)
        }
        .menuBarExtraStyle(.menu)

        Window("GH Token Manager", id: AppState.settingsWindowID) {
            SettingsView().environmentObject(state)
        }
        .windowResizability(.contentSize)
    }
}
