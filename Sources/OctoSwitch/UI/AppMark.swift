import SwiftUI

/// The OctoSwitch logo: the app icon, or a gradient tile when running unbundled.
struct AppMark: View {
    var size: CGFloat = 30

    var body: some View {
        if Bundle.main.bundleURL.pathExtension == "app" {
            Image(nsImage: NSApplication.shared.applicationIconImage)
                .resizable()
                .frame(width: size * 1.2, height: size * 1.2)
        } else {
            RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                .fill(Theme.brandGradient)
                .frame(width: size, height: size)
                .overlay {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.system(size: size * 0.5, weight: .bold))
                        .foregroundStyle(.white)
                }
        }
    }
}
