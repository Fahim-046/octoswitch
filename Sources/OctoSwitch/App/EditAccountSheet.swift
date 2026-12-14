import SwiftUI
import OctoSwitchCore

struct EditAccountSheet: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    let account: Account
    @State private var name = ""
    @State private var email = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Commit identity for \(account.login)").font(.title3).bold()
            Text("Used as git user.name / user.email when this account is active or matched by a rule.")
                .font(.callout).foregroundStyle(.secondary)
            TextField("Name", text: $name).textFieldStyle(.roundedBorder)
            TextField("Email", text: $email).textFieldStyle(.roundedBorder)
            Text("To replace the token, use Add Account… and paste the new token for this login.")
                .font(.caption).foregroundStyle(.secondary)
            HStack {
                Spacer()
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Save") {
                    state.updateIdentity(of: account, name: name, email: email)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(name.isEmpty || email.isEmpty)
            }
        }
        .padding(20)
        .frame(width: 420)
        .onAppear { name = account.name; email = account.email }
    }
}
