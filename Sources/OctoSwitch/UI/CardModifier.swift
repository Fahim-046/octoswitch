import SwiftUI

/// Rounded, softly shadowed surface used for cards throughout the app.
struct CardModifier: ViewModifier {
    var highlighted = false
    var padding: CGFloat = 14

    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(padding)
            .background(.background.opacity(0.9), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(highlighted ? AnyShapeStyle(Theme.brandGradient) : AnyShapeStyle(Color.primary.opacity(0.08)),
                                  lineWidth: highlighted ? 1.5 : 1)
            }
            .shadow(color: .black.opacity(highlighted ? 0.10 : 0.05), radius: highlighted ? 10 : 4, y: 2)
    }
}

extension View {
    func card(highlighted: Bool = false, padding: CGFloat = 14) -> some View {
        modifier(CardModifier(highlighted: highlighted, padding: padding))
    }
}
