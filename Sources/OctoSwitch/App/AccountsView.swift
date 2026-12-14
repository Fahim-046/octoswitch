import SwiftUI
import OctoSwitchCore

struct AccountsView: View {
    @EnvironmentObject var state: AppState
    @State private var showingAdd = false
    @State private var editing: Account?

    var body: some View {
        VStack(alignment: .leading) {
            if state.config.accounts.isEmpty {
                ContentUnavailableView("No accounts", systemImage: "person.crop.circle.badge.plus",
                                       description: Text("Add a GitHub personal access token to get started."))
            } else {
                List(state.config.accounts) { account in
                    AccountRow(account: account, onEdit: { editing = account })
                }
            }
            HStack {
                Spacer()
                Button("Add Account…") { showingAdd = true }.keyboardShortcut("n")
            }
        }
        .sheet(isPresented: $showingAdd) { AddAccountSheet() }
        .sheet(item: $editing) { EditAccountSheet(account: $0) }
    }
}
