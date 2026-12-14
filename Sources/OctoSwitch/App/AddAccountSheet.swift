import SwiftUI

struct AddAccountSheet: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var token = ""
    @State private var error: String?
    @State private var working = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: "key.horizontal.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(Theme.brandGradient, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Add GitHub Account").font(.system(size: 18, weight: .bold, design: .rounded))
                    Text("We'll detect the account from the token.").font(.callout).foregroundStyle(.secondary)
                }
            }
            VStack(alignment: .leading, spacing: 6) {
                SecureField("ghp_… or github_pat_…", text: $token)
                    .textFieldStyle(.plain)
                    .font(.system(.body, design: .monospaced))
                    .padding(10)
                    .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(error == nil ? Color.primary.opacity(0.1) : .red.opacity(0.6)))
                    .onSubmit(add)
                if let error {
                    Label(error, systemImage: "xmark.octagon.fill").font(.caption).foregroundStyle(.red)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Label("Classic tokens need the **repo** scope", systemImage: "checkmark.circle")
                Label("Fine-grained tokens need **Contents: Read and write**", systemImage: "checkmark.circle")
                Label("A token for an existing login replaces the old one", systemImage: "arrow.triangle.2.circlepath")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            HStack {
                Link(destination: URL(string: "https://github.com/settings/tokens")!) {
                    Label("Create a token", systemImage: "arrow.up.right.square")
                }
                .font(.callout)
                Spacer()
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Button { add() } label: {
                    HStack(spacing: 6) {
                        if working { ProgressView().controlSize(.mini).tint(.white) }
                        Text(working ? "Checking…" : "Add Account")
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .keyboardShortcut(.defaultAction)
                .disabled(token.trimmingCharacters(in: .whitespaces).isEmpty || working)
            }
        }
        .padding(22)
        .frame(width: 480)
    }

    private func add() {
        guard !working else { return }
        working = true
        error = nil
        Task {
            do {
                try await state.addAccount(token: token)
                dismiss()
            } catch {
                withAnimation { self.error = error.localizedDescription }
            }
            working = false
        }
    }
}
