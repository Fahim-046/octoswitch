import SwiftUI

/// Menu bar item: icon plus the active login.
struct MenuBarLabel: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: state.hasProblem ? "exclamationmark.triangle.fill" : "arrow.triangle.2.circlepath.circle.fill")
            Text(state.config.activeAccount?.login ?? "OctoSwitch")
        }
    }
}
