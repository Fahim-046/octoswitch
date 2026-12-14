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

    public func save(token: String, for accountID: UUID) throws {
        let data = Data(token.utf8)
        let status = SecItemUpdate(query(accountID) as CFDictionary, [kSecValueData as String: data] as CFDictionary)
        if status == errSecItemNotFound {
            var q = query(accountID)
            q[kSecValueData as String] = data
            q[kSecAttrLabel as String] = "OctoSwitch"
            let addStatus = SecItemAdd(q as CFDictionary, nil)
            guard addStatus == errSecSuccess else { throw KeychainError(status: addStatus) }
        } else if status != errSecSuccess {
            throw KeychainError(status: status)
        }
    }

    public func deleteToken(for accountID: UUID) throws {
        let status = SecItemDelete(query(accountID) as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else { throw KeychainError(status: status) }
    }
}
