import AppKit
import SwiftUI
import OctoSwitchCore

struct RulesView: View {
    @EnvironmentObject var state: AppState
    @State private var kind: RuleKind = .folder
    @State private var pattern = ""
    @State private var accountID: UUID?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Rules override the active account. Folder rules win over owner rules; the longest matching folder wins.")
                .font(.callout).foregroundStyle(.secondary)
            List {
                ForEach(state.config.rules) { rule in
                    HStack {
                        Image(systemName: rule.kind == .folder ? "folder" : "building.2")
                        Text(rule.kind == .folder ? rule.pattern : "github.com/\(rule.pattern)/*")
                        Image(systemName: "arrow.right").foregroundStyle(.secondary)
                        Text(state.config.account(id: rule.accountID)?.login ?? "?").bold()
                        Spacer()
                        Button(role: .destructive) { state.removeRule(rule) } label: { Image(systemName: "trash") }
                            .buttonStyle(.borderless)
                    }
                }
            }
            GroupBox("New rule") {
                HStack {
                    Picker("", selection: $kind) {
                        Text("Folder").tag(RuleKind.folder)
                        Text("Owner / org").tag(RuleKind.owner)
                    }
                    .pickerStyle(.segmented).frame(width: 170).labelsHidden()
                    TextField(kind == .folder ? "~/work" : "my-company", text: $pattern)
                        .textFieldStyle(.roundedBorder)
                    if kind == .folder { Button("Choose…", action: chooseFolder) }
                    Picker("", selection: $accountID) {
                        Text("Account").tag(UUID?.none)
                        ForEach(state.config.accounts) { Text($0.login).tag(UUID?.some($0.id)) }
                    }
                    .labelsHidden().frame(width: 140)
                    Button("Add") {
                        guard let accountID else { return }
                        state.addRule(kind: kind, pattern: pattern, accountID: accountID)
                        pattern = ""
                    }
                    .disabled(pattern.isEmpty || accountID == nil)
                }
                .padding(4)
            }
        }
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
