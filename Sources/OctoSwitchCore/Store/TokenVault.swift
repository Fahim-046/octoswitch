import Foundation

/// Secure storage for personal access tokens, keyed by account id.
public protocol TokenVault: Sendable {
    func token(for accountID: UUID) -> String?
    func save(token: String, for accountID: UUID) throws
    func deleteToken(for accountID: UUID) throws
}
