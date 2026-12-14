import Foundation

/// Everything the app and the credential helper share, minus tokens.
public struct AppConfig: Codable, Equatable, Sendable {
    public var accounts: [Account]
    public var rules: [Rule]
    public var activeAccountID: UUID?
    public var ghSyncEnabled: Bool

    public init(accounts: [Account] = [], rules: [Rule] = [], activeAccountID: UUID? = nil, ghSyncEnabled: Bool = true) {
        self.accounts = accounts
        self.rules = rules
        self.activeAccountID = activeAccountID
        self.ghSyncEnabled = ghSyncEnabled
    }

    public var activeAccount: Account? { account(id: activeAccountID) }

    public func account(id: UUID?) -> Account? {
        guard let id else { return nil }
        return accounts.first { $0.id == id }
    }
}
