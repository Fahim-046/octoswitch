import Foundation

/// Non-persistent vault, used by tests and previews.
public final class InMemoryTokenVault: TokenVault, @unchecked Sendable {
    private var tokens: [UUID: String] = [:]
    private let lock = NSLock()

    public init() {}

    public func token(for accountID: UUID) -> String? {
        lock.withLock { tokens[accountID] }
    }

    public func save(token: String, for accountID: UUID) throws {
        lock.withLock { tokens[accountID] = token }
    }

    public func deleteToken(for accountID: UUID) throws {
        lock.withLock { _ = tokens.removeValue(forKey: accountID) }
    }
}
