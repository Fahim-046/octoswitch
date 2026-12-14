import SwiftUI

/// OctoSwitch brand colours and gradients.
enum Theme {
    static let indigo = Color(red: 0.36, green: 0.31, blue: 0.96)
    static let violet = Color(red: 0.63, green: 0.30, blue: 0.92)
    static let pink = Color(red: 0.94, green: 0.35, blue: 0.62)

    static let accent = violet

    static let brandGradient = LinearGradient(colors: [indigo, violet, pink],
                                              startPoint: .topLeading, endPoint: .bottomTrailing)
    static let brandAngular = AngularGradient(colors: [indigo, violet, pink, indigo], center: .center)

    /// Stable pastel gradient per login, used for avatar placeholders.
    static func gradient(for seed: String) -> LinearGradient {
        let palette: [(Color, Color)] = [
            (indigo, violet), (violet, pink), (.teal, indigo), (.orange, pink), (.mint, .teal), (pink, .orange),
        ]
        let index = abs(seed.unicodeScalars.reduce(0) { $0 &* 31 &+ Int($1.value) }) % palette.count
        return LinearGradient(colors: [palette[index].0, palette[index].1], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}
