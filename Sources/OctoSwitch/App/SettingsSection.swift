/// Pages of the settings window sidebar.
enum SettingsSection: String, CaseIterable, Identifiable {
    case accounts, rules, general, about

    var id: Self { self }

    var title: String {
        switch self {
        case .accounts: "Accounts"
        case .rules: "Rules"
        case .general: "General"
        case .about: "About"
        }
    }

    var icon: String {
        switch self {
        case .accounts: "person.2.fill"
        case .rules: "arrow.triangle.branch"
        case .general: "gearshape.fill"
        case .about: "info.circle.fill"
        }
    }
}
