import SwiftUI
import OctoSwitchCore

struct MenuBarView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        if state.config.accounts.isEmpty {
            Text("No accounts yet")
        } else {
            Section("Active account") {
                ForEach(state.config.accounts) { account in
                    Toggle(isOn: Binding(
                        get: { state.config.activeAccountID == account.id },
                        set: { if $0 { state.activate(account) } }
                    )) {
                        Text(menuTitle(for: account))
                    }
                }
            }
        }
        if !state.config.rules.isEmpty {
            Text("\(state.config.rules.count) routing rule(s) active")
        }
        if !state.integrationInstalled {
            Button("⚠︎ Install git integration") { state.installIntegration() }
        }
        if let message = state.statusMessage {
            Text(message)
        }
        Divider()
        Button("Settings…") { showSettings() }
            .keyboardShortcut(",")
        Button("Quit OctoSwitch") { NSApplication.shared.terminate(nil) }
            .keyboardShortcut("q")
    }

    private func menuTitle(for account: Account) -> String {
        var title = "\(account.login) — \(account.email)"
        if account.lastError != nil || account.isExpired() { title += "  ⚠︎" }
        else if account.expiresSoon() { title += "  (expires soon)" }
        return title
    }

    private func showSettings() {
        openWindow(id: AppState.settingsWindowID)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }
}
