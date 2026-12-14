import Foundation

/// The key=value payload of git's credential helper protocol.
public struct CredentialRequest: Equatable, Sendable {
    public var fields: [String: String]

    public var protocolName: String? { fields["protocol"] }
    public var host: String? { fields["host"] }
    public var path: String? { fields["path"] }

    /// First segment of the repository path, i.e. the GitHub user or organisation.
    public var owner: String? {
        guard let path else { return nil }
        return path.split(separator: "/").first.map(String.init)
    }

    public static func parse(_ text: String) -> CredentialRequest {
        var fields: [String: String] = [:]
        for line in text.split(separator: "\n", omittingEmptySubsequences: false) {
            if line.isEmpty { break }
            guard let eq = line.firstIndex(of: "=") else { continue }
            fields[String(line[..<eq])] = String(line[line.index(after: eq)...])
        }
        return CredentialRequest(fields: fields)
    }

    public static func response(username: String, password: String) -> String {
        "username=\(username)\npassword=\(password)\n\n"
    }
}
