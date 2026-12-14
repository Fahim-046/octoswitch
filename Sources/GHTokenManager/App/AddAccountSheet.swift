import SwiftUI

struct AddAccountSheet: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var token = ""
    @State private var error: String?
    @State private var working = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Add GitHub Account").font(.title2).bold()
            Text("Paste a personal access token (classic needs the **repo** scope; fine-grained needs **Contents: read/write**). The account is detected automatically. Pasting a token for an existing login replaces it.")
                .font(.callout).foregroundStyle(.secondary)
            Link("Create a token on github.com…", destination: URL(string: "https://github.com/settings/tokens")!)
            SecureField("ghp_… or github_pat_…", text: $token)
                .textFieldStyle(.roundedBorder)
                .onSubmit(add)
            if let error { Text(error).foregroundStyle(.red).font(.callout) }
            HStack {
                Spacer()
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Button(working ? "Checking…" : "Add") { add() }
                    .keyboardShortcut(.defaultAction)
                    .disabled(token.trimmingCharacters(in: .whitespaces).isEmpty || working)
            }
        }
        .padding(20)
        .frame(width: 460)
    }

    private func add() {
        working = true
        error = nil
        Task {
            do {
                try await state.addAccount(token: token)
                dismiss()
            } catch {
                self.error = error.localizedDescription
            }
            working = false
        }
    }
}
