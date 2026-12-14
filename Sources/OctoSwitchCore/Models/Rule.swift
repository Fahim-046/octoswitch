import Foundation

/// Routes repositories to a specific account, overriding the active account.
public struct Rule: Codable, Identifiable, Hashable, Sendable {
    public var id: UUID
    public var kind: RuleKind
    /// A folder path (may start with `~`) or an owner name.
    public var pattern: String
    public var accountID: UUID

    public init(id: UUID = UUID(), kind: RuleKind, pattern: String, accountID: UUID) {
        self.id = id
        self.kind = kind
        self.pattern = pattern
        self.accountID = accountID
    }
}
