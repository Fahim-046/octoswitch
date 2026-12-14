import SwiftUI

struct SettingsView: View {
    var body: some View {
        TabView {
            AccountsView().tabItem { Label("Accounts", systemImage: "person.2") }
            RulesView().tabItem { Label("Rules", systemImage: "arrow.triangle.branch") }
            GeneralView().tabItem { Label("General", systemImage: "gearshape") }
        }
        .padding()
        .frame(width: 640, height: 460)
    }
}
