import Foundation
import Security

/// Stores tokens as generic passwords in the login Keychain.
public struct KeychainTokenVault: TokenVault {
    public let service: String

    /// Kept from the app's original name so tokens saved before the rename stay readable.
    public static let defaultService = "com.ghtm.GHTokenManager.token"

    public init(service: String = KeychainTokenVault.defaultService) {
        self.service = service
    }

    private func query(_ accountID: UUID) -> [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: service,
         kSecAttrAccount as String: accountID.uuidString]
    }

    public func token(for accountID: UUID) -> String? {
        var q = query(accountID)
        q[kSecReturnData as String] = true
        q[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: AnyObject?
        guard SecItemCopyMatching(q as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    /// Deletes any existing item and adds a new one, rather than updating in place. A new item's
    /// access list trusts only the app creating it, so apps that were allowed before (such as
    /// builds signed with an older certificate) are dropped.
    public func save(token: String, for accountID: UUID) throws {
        try deleteToken(for: accountID)
        var q = query(accountID)
        q[kSecValueData as String] = Data(token.utf8)
        q[kSecAttrLabel as String] = "OctoSwitch"
        let status = SecItemAdd(q as CFDictionary, nil)
        guard status == errSecSuccess else { throw KeychainError(status: status) }
    }

    /// Re-saves an existing token so its access list trusts only the current build of the app.
    /// Returns false if there is no token for this account.
    @discardableResult
    public func resave(for accountID: UUID) throws -> Bool {
        guard let token = token(for: accountID) else { return false }
        try save(token: token, for: accountID)
        return true
    }

    public func deleteToken(for accountID: UUID) throws {
        let status = SecItemDelete(query(accountID) as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else { throw KeychainError(status: status) }
    }
}
