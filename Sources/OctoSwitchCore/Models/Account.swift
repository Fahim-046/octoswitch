import Foundation

/// A GitHub account whose token lives in the Keychain (never in this struct).
public struct Account: Codable, Identifiable, Hashable, Sendable {
    public var id: UUID
    public var login: String
    public var name: String
    public var email: String
    public var avatarURL: URL?
    public var scopes: [String]
    public var expiresAt: Date?
    /// Set when git reported the token as rejected, or validation failed.
    public var lastError: String?

    public init(id: UUID = UUID(), login: String, name: String, email: String, avatarURL: URL? = nil,
                scopes: [String] = [], expiresAt: Date? = nil, lastError: String? = nil) {
        self.id = id
        self.login = login
        self.name = name
        self.email = email
        self.avatarURL = avatarURL
        self.scopes = scopes
        self.expiresAt = expiresAt
        self.lastError = lastError
    }

    public func isExpired(now: Date = Date()) -> Bool {
        guard let expiresAt else { return false }
        return expiresAt <= now
    }

    public func expiresSoon(now: Date = Date(), within days: Int = 7) -> Bool {
        guard let expiresAt else { return false }
        return expiresAt > now && expiresAt <= now.addingTimeInterval(TimeInterval(days) * 86_400)
    }
}
