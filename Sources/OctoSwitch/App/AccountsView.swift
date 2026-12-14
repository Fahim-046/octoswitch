import SwiftUI
import OctoSwitchCore

struct AccountsView: View {
    @EnvironmentObject var state: AppState
    @State private var showingAdd = false
    @State private var editing: Account?

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            SectionHeader(title: "Accounts", subtitle: "Tokens live in your Keychain. The active account is used unless a rule matches.") {
                Button { showingAdd = true } label: { Label("Add Account", systemImage: "plus") }
                    .buttonStyle(PrimaryButtonStyle())
                    .keyboardShortcut("n")
            }
            if state.config.accounts.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "person.crop.circle.badge.plus").font(.system(size: 52)).foregroundStyle(Theme.brandGradient)
                    Text("No accounts yet").font(.title3.bold())
                    Text("Add a GitHub personal access token to get started.").foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 60)
                .card()
            } else {
                ForEach(state.config.accounts) { account in
                    AccountCard(account: account, onEdit: { editing = account })
                }
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: state.config.accounts)
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: state.config.activeAccountID)
        .sheet(isPresented: $showingAdd) { AddAccountSheet() }
        .sheet(item: $editing) { EditAccountSheet(account: $0) }
    }
}
