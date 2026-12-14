import SwiftUI
import OctoSwitchCore

/// One account on the Accounts page.
struct AccountCard: View {
    @EnvironmentObject var state: AppState
    let account: Account
    let onEdit: () -> Void
    @State private var testResult: String?
    @State private var testing = false
    @State private var confirmDelete = false

    private var isActive: Bool { state.config.activeAccountID == account.id }

    var body: some View {
        let health = TokenHealth(account)
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 14) {
                AvatarView(account: account, size: 48, ring: isActive)
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(account.name).font(.system(size: 15, weight: .bold, design: .rounded))
                        if isActive {
                            Text("ACTIVE").font(.system(size: 9, weight: .heavy)).tracking(0.6).foregroundStyle(.white)
                                .padding(.horizontal, 6).padding(.vertical, 2)
                                .background(Theme.brandGradient, in: Capsule())
                        }
                    }
                    Text("@\(account.login)").font(.system(size: 12, weight: .medium)).foregroundStyle(Theme.accent)
                    Text(account.email).font(.system(size: 11.5)).foregroundStyle(.secondary).textSelection(.enabled)
                }
                Spacer()
                if isActive {
                    Image(systemName: "checkmark.circle.fill").font(.title2).foregroundStyle(Theme.brandGradient)
                } else {
                    Button("Make Active") { state.activate(account) }.buttonStyle(PrimaryButtonStyle())
                }
            }

            HStack(spacing: 6) {
                StatusPill(text: health.label, systemImage: health.icon, color: health.color)
                ForEach(account.scopes.prefix(3), id: \.self) { scope in
                    Text(scope)
                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(Color.primary.opacity(0.06), in: Capsule())
                }
                if account.scopes.count > 3 {
                    Text("+\(account.scopes.count - 3)").font(.system(size: 10)).foregroundStyle(.secondary)
                        .help(account.scopes.joined(separator: ", "))
                }
                Spacer()
                Button { Task { testing = true; testResult = await state.test(account); testing = false } } label: {
                    if testing { ProgressView().controlSize(.small) } else { Label("Test", systemImage: "bolt.horizontal.circle") }
                }
                .disabled(testing)
                Button { onEdit() } label: { Label("Edit", systemImage: "pencil") }
                Button(role: .destructive) { confirmDelete = true } label: { Image(systemName: "trash") }
                    .help("Remove account")
            }
            .buttonStyle(.borderless)
            .controlSize(.small)

            if case .rejected(let error) = health {
                Label(error, systemImage: "exclamationmark.triangle.fill").font(.caption).foregroundStyle(.red)
            }
            if let testResult {
                Label(testResult, systemImage: testResult.hasPrefix("OK") ? "checkmark.circle.fill" : "info.circle.fill")
                    .font(.caption)
                    .foregroundStyle(testResult.hasPrefix("OK") ? .green : .secondary)
                    .transition(.opacity)
            }
        }
        .card(highlighted: isActive, padding: 16)
        .confirmationDialog("Remove \(account.login)?", isPresented: $confirmDelete) {
            Button("Remove account and token", role: .destructive) { state.remove(account) }
        } message: {
            Text("The token is deleted from the Keychain and any rules using this account are removed.")
        }
    }
}
