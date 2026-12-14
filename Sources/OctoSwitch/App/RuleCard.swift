import SwiftUI
import OctoSwitchCore

/// One routing rule: pattern → account.
struct RuleCard: View {
    @EnvironmentObject var state: AppState
    let rule: Rule
    @State private var hovering = false

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: rule.kind == .folder ? "folder.fill" : "building.2.fill")
                .font(.system(size: 15))
                .foregroundStyle(.white)
                .frame(width: 32, height: 32)
                .background(Theme.brandGradient, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            VStack(alignment: .leading, spacing: 1) {
                Text(rule.kind == .folder ? rule.pattern : "github.com/\(rule.pattern)/*")
                    .font(.system(size: 13, weight: .semibold, design: .monospaced))
                Text(rule.kind == .folder ? "Repositories in this folder" : "Repositories owned by \(rule.pattern)")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "arrow.right").foregroundStyle(.tertiary)
            if let account = state.config.account(id: rule.accountID) {
                HStack(spacing: 6) {
                    AvatarView(account: account, size: 22)
                    Text(account.login).font(.system(size: 12.5, weight: .semibold))
                }
                .padding(.leading, 4).padding(.trailing, 10).padding(.vertical, 4)
                .background(Color.primary.opacity(0.05), in: Capsule())
            }
            Button(role: .destructive) {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) { state.removeRule(rule) }
            } label: { Image(systemName: "trash") }
                .buttonStyle(.borderless)
                .opacity(hovering ? 1 : 0.35)
                .help("Delete rule")
        }
        .card(padding: 10)
        .onHover { hovering = $0 }
    }
}
