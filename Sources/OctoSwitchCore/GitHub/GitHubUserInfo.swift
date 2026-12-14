import Foundation

/// What GitHub tells us about the owner of a token.
public struct GitHubUserInfo: Equatable, Sendable {
    public var login: String
    public var name: String
    public var email: String
    public var avatarURL: URL?
    public var scopes: [String]
    public var expiresAt: Date?
}
