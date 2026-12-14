import SwiftUI
import OctoSwitchCore

/// Round GitHub avatar with an initials fallback and an optional animated brand ring.
struct AvatarView: View {
    let account: Account
    var size: CGFloat = 32
    var ring = false

    var body: some View {
        ZStack {
            Circle().fill(Theme.gradient(for: account.login))
            Text(String(account.login.prefix(1)).uppercased())
                .font(.system(size: size * 0.42, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            AsyncImage(url: account.avatarURL) { phase in
                if let image = phase.image { image.resizable().scaledToFill() }
            }
            .clipShape(Circle())
        }
        .frame(width: size, height: size)
        .padding(ring ? size * 0.07 : 0)
        .overlay {
            if ring {
                Circle().strokeBorder(Theme.brandAngular, lineWidth: max(2, size * 0.06))
            }
        }
        .shadow(color: .black.opacity(ring ? 0.18 : 0.08), radius: ring ? 6 : 2, y: 1)
    }
}
