import SwiftUI
import OctoSwitchCore

struct EditAccountSheet: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    let account: Account
    @State private var name = ""
    @State private var email = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                AvatarView(account: account, size: 44, ring: true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Commit identity").font(.system(size: 18, weight: .bold, design: .rounded))
                    Text("@\(account.login)").font(.callout).foregroundStyle(Theme.accent)
                }
            }
            Text("Used as git user.name and user.email whenever this account is active or matched by a rule.")
                .font(.callout).foregroundStyle(.secondary)
            Form {
                TextField("Name", text: $name)
                TextField("Email", text: $email)
            }
            .formStyle(.grouped)
            .frame(height: 110)
            Label("To replace the token, use Add Account and paste the new token for this login.", systemImage: "info.circle")
                .font(.caption).foregroundStyle(.secondary)
            HStack {
                Spacer()
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Save") {
                    state.updateIdentity(of: account, name: name, email: email)
                    dismiss()
                }
                .buttonStyle(PrimaryButtonStyle())
                .keyboardShortcut(.defaultAction)
                .disabled(name.isEmpty || email.isEmpty)
            }
        }
        .padding(22)
        .frame(width: 440)
        .onAppear { name = account.name; email = account.email }
    }
}
