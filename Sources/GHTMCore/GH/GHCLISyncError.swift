import Foundation

public struct GHCLISyncError: LocalizedError, Sendable {
    public let message: String
    public var errorDescription: String? { "gh CLI: \(message)" }
}
