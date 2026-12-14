import AppKit
import SwiftUI
import OctoSwitchCore

struct RulesView: View {
    @EnvironmentObject var state: AppState
    @State private var kind: RuleKind = .folder
    @State private var pattern = ""
    @State private var accountID: UUID?

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            SectionHeader(title: "Rules", subtitle: "Route repositories to an account, overriding the active one.") { EmptyView() }

            HStack(spacing: 8) {
                precedenceStep("folder.fill", "Folder rule")
                Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                precedenceStep("building.2.fill", "Owner rule")
                Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                precedenceStep("person.crop.circle.fill", "Active account")
            }
            .font(.caption)

            if state.config.rules.isEmpty {
                HStack(spacing: 12) {
                    Image(systemName: "arrow.triangle.branch").font(.title).foregroundStyle(Theme.brandGradient)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("No rules yet").font(.headline)
                        Text("Example: everything under ~/work uses your work account.").font(.callout).foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .card()
            } else {
                VStack(spacing: 8) {
                    ForEach(state.config.rules) { rule in RuleCard(rule: rule) }
                }
            }

            VStack(alignment: .leading, spacing: 12) {
                Text("New rule").font(.headline)
                Picker("", selection: $kind) {
                    Label("Folder", systemImage: "folder").tag(RuleKind.folder)
                    Label("Owner / org", systemImage: "building.2").tag(RuleKind.owner)
                }
                .pickerStyle(.segmented).labelsHidden().fixedSize()
                HStack(spacing: 8) {
                    HStack(spacing: 4) {
                        if kind == .owner { Text("github.com/").foregroundStyle(.secondary) }
                        TextField(kind == .folder ? "~/work" : "my-company", text: $pattern).textFieldStyle(.plain)
                        if kind == .owner { Text("/*").foregroundStyle(.secondary) }
                    }
                    .font(.system(.body, design: .monospaced))
                    .padding(8)
                    .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    if kind == .folder {
                        Button { chooseFolder() } label: { Image(systemName: "folder.badge.plus") }.help("Choose folder…")
                    }
                    Image(systemName: "arrow.right").foregroundStyle(Theme.brandGradient)
                    Picker("", selection: $accountID) {
                        Text("Choose account").tag(UUID?.none)
                        ForEach(state.config.accounts) { Text($0.login).tag(UUID?.some($0.id)) }
                    }
                    .labelsHidden().frame(width: 160)
                    Button("Add Rule") {
                        guard let accountID else { return }
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                            state.addRule(kind: kind, pattern: pattern, accountID: accountID)
                        }
                        pattern = ""
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(pattern.isEmpty || accountID == nil)
                }
            }
            .card()
        }
    }

    private func precedenceStep(_ icon: String, _ text: String) -> some View {
        Label(text, systemImage: icon)
            .padding(.horizontal, 10).padding(.vertical, 5)
            .background(Theme.accent.opacity(0.10), in: Capsule())
            .foregroundStyle(Theme.accent)
    }

    private func chooseFolder() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        if panel.runModal() == .OK, let url = panel.url {
            let home = FileManager.default.homeDirectoryForCurrentUser.path
            pattern = url.path.hasPrefix(home) ? "~" + url.path.dropFirst(home.count) : url.path
        }
    }
}
