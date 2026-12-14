import Foundation
import Testing
@testable import OctoSwitchCore

@Suite struct AccountResolverTests {
    let personal = Account(login: "me", name: "Me", email: "me@x.com")
    let work = Account(login: "me-work", name: "Me Work", email: "me@work.com")
    let client = Account(login: "me-client", name: "Me Client", email: "me@client.com")

    func config(active: Account?, rules: [Rule]) -> AppConfig {
        AppConfig(accounts: [personal, work, client], rules: rules, activeAccountID: active?.id)
    }

    let resolver = AccountResolver(homeDirectory: "/Users/tester")

    @Test func fallsBackToActiveAccount() {
        let cfg = config(active: personal, rules: [])
        #expect(resolver.resolve(config: cfg, cwd: "/tmp/repo", owner: "anything")?.id == personal.id)
    }

    @Test func noActiveAndNoRuleResolvesNil() {
        let cfg = config(active: nil, rules: [])
        #expect(resolver.resolve(config: cfg, cwd: "/tmp/repo", owner: nil) == nil)
    }

    @Test func folderRuleMatchesSubdirectoriesWithTilde() {
        let cfg = config(active: personal, rules: [Rule(kind: .folder, pattern: "~/work", accountID: work.id)])
        #expect(resolver.resolve(config: cfg, cwd: "/Users/tester/work/api", owner: nil)?.id == work.id)
        #expect(resolver.resolve(config: cfg, cwd: "/Users/tester/work", owner: nil)?.id == work.id)
    }

    @Test func folderRuleRespectsPathComponentBoundary() {
        let cfg = config(active: personal, rules: [Rule(kind: .folder, pattern: "/Users/tester/work", accountID: work.id)])
        #expect(resolver.resolve(config: cfg, cwd: "/Users/tester/workshop", owner: nil)?.id == personal.id)
    }

    @Test func longestFolderPrefixWins() {
        let cfg = config(active: personal, rules: [
            Rule(kind: .folder, pattern: "~/work", accountID: work.id),
            Rule(kind: .folder, pattern: "~/work/client/", accountID: client.id),
        ])
        #expect(resolver.resolve(config: cfg, cwd: "/Users/tester/work/client/site", owner: nil)?.id == client.id)
        #expect(resolver.resolve(config: cfg, cwd: "/Users/tester/work/other", owner: nil)?.id == work.id)
    }

    @Test func ownerRuleMatchesCaseInsensitively() {
        let cfg = config(active: personal, rules: [Rule(kind: .owner, pattern: "Acme-Corp", accountID: work.id)])
        #expect(resolver.resolve(config: cfg, cwd: "/tmp/x", owner: "acme-corp")?.id == work.id)
        #expect(resolver.resolve(config: cfg, cwd: "/tmp/x", owner: "other")?.id == personal.id)
    }

    @Test func folderRuleBeatsOwnerRule() {
        let cfg = config(active: personal, rules: [
            Rule(kind: .owner, pattern: "acme", accountID: work.id),
            Rule(kind: .folder, pattern: "~/client", accountID: client.id),
        ])
        #expect(resolver.resolve(config: cfg, cwd: "/Users/tester/client/r", owner: "acme")?.id == client.id)
    }

    @Test func ruleForDeletedAccountIsSkipped() {
        let ghost = Rule(kind: .folder, pattern: "~/work", accountID: UUID())
        let cfg = config(active: personal, rules: [ghost])
        #expect(resolver.resolve(config: cfg, cwd: "/Users/tester/work/a", owner: nil)?.id == personal.id)
    }
}
