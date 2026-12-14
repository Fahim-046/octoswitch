import Foundation

/// Implements `git credential-<helper> get|store|erase` for github.com.
public struct CredentialHandler: Sendable {
    public static let supportedHost = "github.com"

    public let vault: TokenVault
    public let resolver: AccountResolver

    public init(vault: TokenVault, resolver: AccountResolver = AccountResolver()) {
        self.vault = vault
        self.resolver = resolver
    }

    /// Returns what should be written to stdout. Empty output tells git to try the next helper or prompt.
    public func handle(action: String, input: String, cwd: String, config: AppConfig) -> String {
        guard action == "get" else { return "" }
        let request = CredentialRequest.parse(input)
        guard request.host?.lowercased() == Self.supportedHost else { return "" }
        guard let account = resolver.resolve(config: config, cwd: cwd, owner: request.owner),
              let token = vault.token(for: account.id) else { return "" }
        return CredentialRequest.response(username: account.login, password: token)
    }

    /// The account a `get` would pick, used to flag rejected tokens on `erase`.
    public func account(forInput input: String, cwd: String, config: AppConfig) -> Account? {
        let request = CredentialRequest.parse(input)
        guard request.host?.lowercased() == Self.supportedHost else { return nil }
        return resolver.resolve(config: config, cwd: cwd, owner: request.owner)
    }
}
