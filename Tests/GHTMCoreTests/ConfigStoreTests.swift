import Foundation
import Testing
@testable import GHTMCore

@Suite struct ConfigStoreTests {
    @Test func roundTripsConfig() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("ghtm-\(UUID().uuidString)/config.json")
        let store = ConfigStore(fileURL: url)
        #expect(store.load() == AppConfig())
        let me = Account(login: "me", name: "Me", email: "e@x.com", scopes: ["repo"], expiresAt: Date(timeIntervalSince1970: 1_800_000_000))
        let cfg = AppConfig(accounts: [me], rules: [Rule(kind: .owner, pattern: "acme", accountID: me.id)], activeAccountID: me.id, ghSyncEnabled: false)
        try store.save(cfg)
        #expect(store.load() == cfg)
    }
}
