import SwiftUI

struct MenuBarLabel: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        if state.hasProblem {
            Label(state.config.activeAccount?.login ?? "GitHub", systemImage: "exclamationmark.triangle.fill")
        } else {
            Label(state.config.activeAccount?.login ?? "GitHub", systemImage: "person.crop.circle.badge.checkmark")
        }
    }
}
