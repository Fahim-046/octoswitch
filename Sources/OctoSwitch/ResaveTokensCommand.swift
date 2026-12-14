import Foundation
import OctoSwitchCore

/// `OctoSwitch resave-tokens`: re-creates every saved token's Keychain item so that only this
/// build of OctoSwitch is allowed to read it. Run after changing the signing certificate.
enum ResaveTokensCommand {
    static func run() -> Int32 {
        let config = ConfigStore().load()
        let vault = KeychainTokenVault()
        var failed = false
        for account in config.accounts {
            do {
                let saved = try vault.resave(for: account.id)
                print("\(account.login): \(saved ? "re-saved" : "no token in Keychain")")
            } catch {
                failed = true
                print("\(account.login): failed: \(error.localizedDescription)")
            }
        }
        if config.accounts.isEmpty { print("No accounts.") }
        return failed ? 1 : 0
    }
}
