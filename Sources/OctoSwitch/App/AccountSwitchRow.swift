import SwiftUI
import OctoSwitchCore

/// One inactive account in the popover; click to make it active.
struct AccountSwitchRow: View {
    let account: Account
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        let health = TokenHealth(account)
        Button(action: action) {
            HStack(spacing: 10) {
                AvatarView(account: account, size: 30)
                VStack(alignment: .leading, spacing: 1) {
                    Text(account.login).font(.system(size: 13, weight: .semibold))
                    Text(account.email).font(.system(size: 11)).foregroundStyle(.secondary).lineLimit(1)
                }
                Spacer()
                if health.isProblem {
                    Image(systemName: health.icon).foregroundStyle(health.color).help(health.label)
                }
                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: 17))
                    .foregroundStyle(Theme.brandGradient)
                    .opacity(hovering ? 1 : 0)
                    .offset(x: hovering ? 0 : -6)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(hovering ? Theme.accent.opacity(0.10) : .clear, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { over in withAnimation(.easeOut(duration: 0.15)) { hovering = over } }
        .help("Switch to \(account.login)")
    }
}
