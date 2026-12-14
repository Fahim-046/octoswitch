import Foundation

public enum GitHubClientError: LocalizedError, Equatable, Sendable {
    case invalidToken
    case http(Int)
    case malformedResponse

    public var errorDescription: String? {
        switch self {
        case .invalidToken: "GitHub rejected this token (401). Check that it is correct and not expired."
        case .http(let code): "GitHub returned HTTP \(code)."
        case .malformedResponse: "Unexpected response from GitHub."
        }
    }
}
