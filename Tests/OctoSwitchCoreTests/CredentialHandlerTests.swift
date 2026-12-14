import Foundation
import Testing
@testable import OctoSwitchCore

@Suite struct CredentialHandlerTests {
    let me = Account(login: "me", name: "Me", email: "me@x.com")

    func makeHandler(tokens: [UUID: String]) -> CredentialHandler {
        let vault = InMemoryTokenVault()
        for (id, token) in tokens { try? vault.save(token: token, for: id) }
        return CredentialHandler(vault: vault, resolver: AccountResolver(homeDirectory: "/Users/tester"))
    }

    @Test func getReturnsLoginAndToken() {
        let cfg = AppConfig(accounts: [me], rules: [], activeAccountID: me.id)
        let out = makeHandler(tokens: [me.id: "ghp_123"]).handle(
            action: "get", input: "protocol=https\nhost=github.com\npath=a/b.git\n\n", cwd: "/tmp", config: cfg)
        #expect(out == "username=me\npassword=ghp_123\n\n")
    }

    @Test func getIgnoresOtherHosts() {
        let cfg = AppConfig(accounts: [me], rules: [], activeAccountID: me.id)
        let out = makeHandler(tokens: [me.id: "ghp_123"]).handle(
            action: "get", input: "protocol=https\nhost=gitlab.com\n\n", cwd: "/tmp", config: cfg)
        #expect(out == "")
    }

    @Test func getWithoutTokenReturnsNothing() {
        let cfg = AppConfig(accounts: [me], rules: [], activeAccountID: me.id)
        let out = makeHandler(tokens: [:]).handle(
            action: "get", input: "protocol=https\nhost=github.com\n\n", cwd: "/tmp", config: cfg)
        #expect(out == "")
    }

    @Test func storeAndEraseProduceNoOutput() {
        let cfg = AppConfig(accounts: [me], rules: [], activeAccountID: me.id)
        let handler = makeHandler(tokens: [me.id: "t"])
        #expect(handler.handle(action: "store", input: "host=github.com\n", cwd: "/tmp", config: cfg) == "")
        #expect(handler.handle(action: "erase", input: "host=github.com\n", cwd: "/tmp", config: cfg) == "")
    }
}
