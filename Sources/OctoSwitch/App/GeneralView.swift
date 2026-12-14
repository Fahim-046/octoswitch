import AppKit
import SwiftUI
import OctoSwitchCore

struct GeneralView: View {
    @EnvironmentObject var state: AppState
    @State private var probeFolder = ""
    @State private var probeOwner = ""

    var body: some View {
        Form {
            Section("Git integration") {
                LabeledContent("Status") {
                    Text(state.integrationInstalled ? "Installed in \(state.gitconfigPath)" : "Not installed")
                        .foregroundStyle(state.integrationInstalled ? Color.green : Color.red)
                }
                Text("Registers this app as git's credential helper for https://github.com and manages user.name/email. Only a marked block at the end of ~/.gitconfig is touched; a backup is saved as ~/.gitconfig.octoswitch-backup.")
                    .font(.caption).foregroundStyle(.secondary)
                HStack {
                    Button(state.integrationInstalled ? "Reinstall" : "Install") { state.installIntegration() }
                    if state.integrationInstalled { Button("Uninstall") { state.uninstallIntegration() } }
                }
            }
            Section("Options") {
                Toggle("Switch gh CLI account too", isOn: Binding(get: { state.config.ghSyncEnabled }, set: { state.setGHSync($0) }))
                    .disabled(!state.ghAvailable)
                if !state.ghAvailable { Text("gh CLI not found").font(.caption).foregroundStyle(.secondary) }
                Toggle("Launch at login", isOn: Binding(get: { state.launchAtLogin }, set: { state.setLaunchAtLogin($0) }))
            }
            Section("Which account would git use?") {
                HStack {
                    TextField("Repository folder", text: $probeFolder)
                    Button("Choose…") {
                        let panel = NSOpenPanel()
                        panel.canChooseDirectories = true
                        panel.canChooseFiles = false
                        if panel.runModal() == .OK, let url = panel.url { probeFolder = url.path }
                    }
                }
                TextField("Owner (optional, e.g. my-company)", text: $probeOwner)
                if !probeFolder.isEmpty {
                    let account = state.whichAccount(folder: probeFolder, owner: probeOwner)
                    Text(account.map { "→ \($0.login) <\($0.email)>" } ?? "→ no account (git will prompt)").bold()
                }
            }
            if let message = state.statusMessage {
                Text(message).font(.caption).foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}
