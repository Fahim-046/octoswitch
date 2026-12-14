import Foundation

/// Raw `GET /user` body.
struct GitHubUserPayload: Decodable {
    let login: String
    let id: Int
    let name: String?
    let email: String?
    let avatar_url: String?
}
