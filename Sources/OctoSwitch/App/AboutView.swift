import SwiftUI

struct AboutView: View {
    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "dev"
    }

    var body: some View {
        VStack(spacing: 14) {
            AppMark(size: 96)
                .shadow(color: Theme.violet.opacity(0.35), radius: 20, y: 8)
            Text("OctoSwitch").font(.system(size: 30, weight: .heavy, design: .rounded))
                .foregroundStyle(Theme.brandGradient)
            Text("Version \(version)").font(.callout).foregroundStyle(.secondary)
            Text("Switch GitHub accounts in one click. Tokens stay in your Keychain; git picks the right one for every repo.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .frame(maxWidth: 380)
            Link(destination: URL(string: "https://github.com/Fahim-046/octoswitch")!) {
                Label("github.com/Fahim-046/octoswitch", systemImage: "chevron.left.forwardslash.chevron.right")
            }
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 50)
    }
}
