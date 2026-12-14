import SwiftUI
import OctoSwitchCore

struct AccountRow: View {
    @EnvironmentObject var state: AppState
    let account: Account
    let onEdit: () -> Void
    @State private var testResult: String?
    @State private var confirmDelete = false

    private var isActive: Bool { state.config.activeAccountID == account.id }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            AsyncImage(url: account.avatarURL) { $0.resizable() } placeholder: { Image(systemName: "person.circle").resizable() }
                .frame(width: 36, height: 36)
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(account.login).bold()
                    if isActive { Text("ACTIVE").font(.caption2).padding(.horizontal, 4).background(.green.opacity(0.25), in: Capsule()) }
                }
                Text("\(account.name) <\(account.email)>").font(.caption).foregroundStyle(.secondary)
                Text(expiryText).font(.caption).foregroundStyle(account.isExpired() || account.expiresSoon() ? .red : .secondary)
                if !account.scopes.isEmpty {
                    Text("Scopes: \(account.scopes.joined(separator: ", "))").font(.caption2).foregroundStyle(.secondary)
                }
                if let error = account.lastError { Text(error).font(.caption).foregroundStyle(.red) }
                if let testResult { Text(testResult).font(.caption) }
            }
            Spacer()
            VStack(alignment: .trailing) {
                if !isActive { Button("Make Active") { state.activate(account) } }
                HStack {
                    Button("Test") { Task { testResult = await state.test(account) } }
                    Button("Edit") { onEdit() }
                    Button(role: .destructive) { confirmDelete = true } label: { Image(systemName: "trash") }
                }
            }
        }
        .padding(.vertical, 4)
        .confirmationDialog("Remove \(account.login)?", isPresented: $confirmDelete) {
            Button("Remove account and token", role: .destructive) { state.remove(account) }
        } message: {
            Text("The token is deleted from the Keychain and any rules using this account are removed.")
        }
    }

    private var expiryText: String {
        guard let date = account.expiresAt else { return "No expiry date (classic token or no expiration)" }
        let formatted = date.formatted(date: .abbreviated, time: .omitted)
        return account.isExpired() ? "Expired \(formatted)" : "Expires \(formatted)"
    }
}
