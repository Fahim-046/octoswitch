import Foundation

/// Validates a token against the GitHub REST API.
public struct GitHubClient: Sendable {
    public let session: URLSession
    public let apiBase: URL

    public init(session: URLSession = .shared, apiBase: URL = URL(string: "https://api.github.com")!) {
        self.session = session
        self.apiBase = apiBase
    }

    public func fetchUser(token: String) async throws -> GitHubUserInfo {
        var request = URLRequest(url: apiBase.appendingPathComponent("user"))
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("GHTokenManager", forHTTPHeaderField: "User-Agent")
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw GitHubClientError.malformedResponse }
        var headers: [String: String] = [:]
        for (key, value) in http.allHeaderFields {
            if let k = key as? String, let v = value as? String { headers[k] = v }
        }
        return try Self.parse(status: http.statusCode, headers: headers, body: data)
    }

    static func parse(status: Int, headers: [String: String], body: Data) throws -> GitHubUserInfo {
        if status == 401 { throw GitHubClientError.invalidToken }
        guard (200..<300).contains(status) else { throw GitHubClientError.http(status) }
        guard let user = try? JSONDecoder().decode(GitHubUserPayload.self, from: body) else {
            throw GitHubClientError.malformedResponse
        }
        func header(_ name: String) -> String? {
            headers.first { $0.key.caseInsensitiveCompare(name) == .orderedSame }?.value
        }
        let scopes = (header("X-OAuth-Scopes") ?? "")
            .split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        let name = (user.name?.isEmpty == false) ? user.name! : user.login
        let email = (user.email?.isEmpty == false) ? user.email! : "\(user.id)+\(user.login)@users.noreply.github.com"
        return GitHubUserInfo(
            login: user.login, name: name, email: email,
            avatarURL: user.avatar_url.flatMap(URL.init(string:)),
            scopes: scopes,
            expiresAt: header("github-authentication-token-expiration").flatMap(parseExpiration))
    }

    /// GitHub sends e.g. `2027-01-15 10:00:00 UTC`.
    static func parseExpiration(_ value: String) -> Date? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        for format in ["yyyy-MM-dd HH:mm:ss zzz", "yyyy-MM-dd HH:mm:ss Z"] {
            formatter.dateFormat = format
            if let date = formatter.date(from: value) { return date }
        }
        return nil
    }
}
