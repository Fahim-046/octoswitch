import SwiftUI
import OctoSwitchCore

/// Hero card for the account git and gh are currently using.
struct ActiveAccountCard: View {
    let account: Account

    var body: some View {
        let health = TokenHealth(account)
        HStack(spacing: 14) {
            AvatarView(account: account, size: 54, ring: true)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(account.name).font(.system(size: 15, weight: .bold, design: .rounded)).lineLimit(1)
                    Text("ACTIVE")
                        .font(.system(size: 9, weight: .heavy)).tracking(0.6)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(Theme.brandGradient, in: Capsule())
                }
                Text("@\(account.login)").font(.system(size: 12, weight: .medium)).foregroundStyle(Theme.accent)
                Text(account.email).font(.system(size: 11)).foregroundStyle(.secondary).lineLimit(1).truncationMode(.middle)
                StatusPill(text: health.label, systemImage: health.icon, color: health.color)
                    .padding(.top, 2)
            }
            Spacer(minLength: 0)
        }
        .card(highlighted: true)
    }
}
