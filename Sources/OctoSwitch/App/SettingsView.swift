import SwiftUI

/// Settings window: sidebar navigation with one page per section.
struct SettingsView: View {
    @EnvironmentObject var state: AppState
    @State private var selection: SettingsSection = .accounts

    var body: some View {
        NavigationSplitView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 8) {
                    AppMark(size: 24)
                    Text("OctoSwitch").font(.system(size: 15, weight: .bold, design: .rounded))
                }
                .padding(.horizontal, 14)
                .padding(.top, 6)
                .padding(.bottom, 10)
                List(SettingsSection.allCases, selection: $selection) { section in
                    Label {
                        HStack {
                            Text(section.title)
                            Spacer()
                            if let count = badge(for: section) {
                                Text("\(count)").font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
                            }
                        }
                    } icon: {
                        Image(systemName: section.icon).foregroundStyle(Theme.brandGradient)
                    }
                    .tag(section)
                }
            }
            .navigationSplitViewColumnWidth(190)
        } detail: {
            ScrollView {
                Group {
                    switch selection {
                    case .accounts: AccountsView()
                    case .rules: RulesView()
                    case .general: GeneralView()
                    case .about: AboutView()
                    }
                }
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .topLeading)
            }
            .background(
                LinearGradient(colors: [Theme.accent.opacity(0.06), .clear], startPoint: .top, endPoint: .center)
            )
        }
        .frame(width: 800, height: 560)
        .tint(Theme.accent)
    }

    private func badge(for section: SettingsSection) -> Int? {
        switch section {
        case .accounts: state.config.accounts.count
        case .rules: state.config.rules.count
        default: nil
        }
    }
}
