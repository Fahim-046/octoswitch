import Foundation
import Testing
@testable import OctoSwitchCore

@Suite struct GitHubClientTests {
    @Test func parsesUserAndHeaders() throws {
        let body = #"{"login":"octo","id":42,"name":"Octo Cat","email":null,"avatar_url":"https://a/x.png"}"#
        let info = try GitHubClient.parse(
            status: 200,
            headers: ["X-OAuth-Scopes": "repo, user", "github-authentication-token-expiration": "2027-01-15 10:00:00 UTC"],
            body: Data(body.utf8))
        #expect(info.login == "octo")
        #expect(info.name == "Octo Cat")
        #expect(info.email == "42+octo@users.noreply.github.com")
        #expect(info.scopes == ["repo", "user"])
        #expect(info.expiresAt == ISO8601DateFormatter().date(from: "2027-01-15T10:00:00Z"))
    }

    @Test func nameFallsBackToLoginAndPublicEmailIsUsed() throws {
        let body = #"{"login":"octo","id":1,"name":null,"email":"o@x.com","avatar_url":null}"#
        let info = try GitHubClient.parse(status: 200, headers: [:], body: Data(body.utf8))
        #expect(info.name == "octo")
        #expect(info.email == "o@x.com")
        #expect(info.expiresAt == nil)
        #expect(info.scopes.isEmpty)
    }

    @Test func unauthorizedThrows() {
        #expect(throws: GitHubClientError.invalidToken) {
            try GitHubClient.parse(status: 401, headers: [:], body: Data())
        }
    }
}
