import AppKit
import SwiftUI
import OctoSwitchCore

struct GeneralView: View {
    @EnvironmentObject var state: AppState
    @State private var probeFolder = ""
    @State private var probeOwner = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            SectionHeader(title: "General", subtitle: "Git integration, gh CLI and startup.") { EmptyView() }

            HStack(alignment: .top, spacing: 14) {
                Image(systemName: state.integrationInstalled ? "bolt.circle.fill" : "bolt.slash.circle.fill")
                    .font(.system(size: 34))
                    .foregroundStyle(state.integrationInstalled ? AnyShapeStyle(Theme.brandGradient) : AnyShapeStyle(Color.orange))
                VStack(alignment: .leading, spacing: 4) {
                    Text(state.integrationInstalled ? "Git integration is on" : "Git integration is off").font(.headline)
                    Text("OctoSwitch acts as git's credential helper for https://github.com and manages user.name / user.email. Only a marked block at the end of \(state.gitconfigPath) is touched; a backup is saved as ~/.gitconfig.octoswitch-backup.")
                        .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    HStack {
                        Button(state.integrationInstalled ? "Reinstall" : "Install") { state.installIntegration() }
                            .buttonStyle(PrimaryButtonStyle())
                        if state.integrationInstalled {
                            Button("Uninstall", role: .destructive) { state.uninstallIntegration() }
                        }
                    }
                    .padding(.top, 4)
                }
            }
            .card(highlighted: state.integrationInstalled)

            VStack(alignment: .leading, spacing: 12) {
                ToggleRow(title: "Switch gh CLI account too",
                          subtitle: state.ghAvailable ? "Runs gh auth switch when you change the active account." : "gh CLI not found.",
                          systemImage: "terminal.fill",
                          isOn: Binding(get: { state.config.ghSyncEnabled }, set: { state.setGHSync($0) }))
                    .disabled(!state.ghAvailable)
                Divider()
                ToggleRow(title: "Launch at login",
                          subtitle: "Keep OctoSwitch in your menu bar after restarts.",
                          systemImage: "power.circle.fill",
                          isOn: Binding(get: { state.launchAtLogin }, set: { state.setLaunchAtLogin($0) }))
                Divider()
                HStack(spacing: 12) {
                    Image(systemName: "key.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 28, height: 28)
                        .background(Theme.brandGradient, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Repair Keychain access")
                        Text("Re-saves your tokens so only this build of OctoSwitch can read them. Use it after changing the signing certificate.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("Re-save Tokens") { state.resaveTokens() }
                        .disabled(state.config.accounts.isEmpty)
                }
            }
            .card()

            VStack(alignment: .leading, spacing: 10) {
                Label("Which account would git use?", systemImage: "magnifyingglass").font(.headline)
                HStack {
                    TextField("Repository folder", text: $probeFolder).textFieldStyle(.roundedBorder)
                    Button("Choose…") {
                        let panel = NSOpenPanel()
                        panel.canChooseDirectories = true
                        panel.canChooseFiles = false
                        if panel.runModal() == .OK, let url = panel.url { probeFolder = url.path }
                    }
                }
                TextField("Owner (optional, e.g. my-company)", text: $probeOwner).textFieldStyle(.roundedBorder)
                if !probeFolder.isEmpty {
                    if let account = state.whichAccount(folder: probeFolder, owner: probeOwner) {
                        HStack(spacing: 8) {
                            AvatarView(account: account, size: 26)
                            Text(account.login).bold()
                            Text(account.email).foregroundStyle(.secondary)
                        }
                        .transition(.opacity)
                    } else {
                        Label("No account. Git will prompt.", systemImage: "questionmark.circle").foregroundStyle(.secondary)
                    }
                }
            }
            .card()

            if let message = state.statusMessage {
                Label(message, systemImage: "info.circle").font(.caption).foregroundStyle(.secondary)
            }
        }
    }
}
