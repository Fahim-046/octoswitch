import SwiftUI
import OctoSwitchCore

/// The popover shown from the menu bar icon.
struct MenuBarView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.openWindow) private var openWindow

    private var others: [Account] {
        state.config.accounts.filter { $0.id != state.config.activeAccountID }
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            VStack(alignment: .leading, spacing: 12) {
                if !state.integrationInstalled { integrationBanner }
                if let active = state.config.activeAccount {
                    ActiveAccountCard(account: active)
                        .transition(.asymmetric(insertion: .scale(scale: 0.96).combined(with: .opacity), removal: .opacity))
                        .id(active.id)
                } else {
                    emptyState
                }
                if !others.isEmpty {
                    Text("SWITCH TO")
                        .font(.system(size: 10, weight: .bold)).tracking(0.8)
                        .foregroundStyle(.secondary)
                        .padding(.leading, 4)
                    VStack(spacing: 2) {
                        ForEach(others) { account in
                            AccountSwitchRow(account: account) {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { state.activate(account) }
                            }
                        }
                    }
                }
            }
            .padding(14)
            Divider()
            footer
        }
        .frame(width: 340)
        .background(.regularMaterial)
    }

    private var header: some View {
        HStack(spacing: 10) {
            AppMark(size: 28)
            VStack(alignment: .leading, spacing: 1) {
                Text("OctoSwitch").font(.system(size: 15, weight: .bold, design: .rounded))
                Text("GitHub account switcher").font(.system(size: 11)).foregroundStyle(.secondary)
            }
            Spacer()
            if state.integrationInstalled {
                StatusPill(text: "git connected", systemImage: "bolt.fill", color: .green)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Theme.brandGradient.opacity(0.14))
    }

    private var integrationBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange).font(.title3)
            VStack(alignment: .leading, spacing: 1) {
                Text("Git isn't using OctoSwitch yet").font(.system(size: 12, weight: .semibold))
                Text("Install the credential helper to switch automatically.").font(.system(size: 11)).foregroundStyle(.secondary)
            }
            Spacer(minLength: 4)
            Button("Install") { state.installIntegration() }.buttonStyle(PrimaryButtonStyle())
        }
        .padding(10)
        .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "person.crop.circle.badge.plus")
                .font(.system(size: 38))
                .foregroundStyle(Theme.brandGradient)
            Text("No accounts yet").font(.headline)
            Text("Add a personal access token to get started.").font(.caption).foregroundStyle(.secondary)
            Button("Add Account") { showSettings() }.buttonStyle(PrimaryButtonStyle())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
    }

    private var footer: some View {
        HStack(spacing: 6) {
            Image(systemName: "arrow.triangle.branch").foregroundStyle(.secondary)
            Text(state.config.rules.isEmpty ? "No routing rules" : "\(state.config.rules.count) routing rule\(state.config.rules.count == 1 ? "" : "s")")
                .font(.system(size: 11)).foregroundStyle(.secondary)
            if let message = state.statusMessage {
                Text("· \(message)").font(.system(size: 11)).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer()
            FooterIconButton(systemImage: "gearshape.fill", help: "Settings") { showSettings() }
                .keyboardShortcut(",")
            FooterIconButton(systemImage: "power", help: "Quit OctoSwitch") { NSApplication.shared.terminate(nil) }
                .keyboardShortcut("q")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
    }

    private func showSettings() {
        openWindow(id: AppState.settingsWindowID)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }
}
