import Foundation
import Testing
@testable import OctoSwitchCore

@Suite struct ConfigStoreTests {
    @Test func roundTripsConfig() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("octoswitch-\(UUID().uuidString)/config.json")
        let store = ConfigStore(fileURL: url)
        #expect(store.load() == AppConfig())
        let me = Account(login: "me", name: "Me", email: "e@x.com", scopes: ["repo"], expiresAt: Date(timeIntervalSince1970: 1_800_000_000))
        let cfg = AppConfig(accounts: [me], rules: [Rule(kind: .owner, pattern: "acme", accountID: me.id)], activeAccountID: me.id, ghSyncEnabled: false)
        try store.save(cfg)
        #expect(store.load() == cfg)
    }

    @Test func migratesLegacyConfigFile() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("octoswitch-\(UUID().uuidString)")
        let legacy = root.appendingPathComponent("GHTokenManager/config.json")
        let me = Account(login: "me", name: "Me", email: "e@x.com")
        try ConfigStore(fileURL: legacy).save(AppConfig(accounts: [me], activeAccountID: me.id))
        let store = ConfigStore(fileURL: root.appendingPathComponent("OctoSwitch/config.json"))
        store.migrate(from: legacy)
        #expect(store.load().activeAccount?.login == "me")
        #expect(!FileManager.default.fileExists(atPath: legacy.path))
        store.migrate(from: legacy) // no-op the second time
        #expect(store.load().activeAccount?.login == "me")
    }
}
