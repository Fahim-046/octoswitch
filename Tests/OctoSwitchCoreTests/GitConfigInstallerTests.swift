import Foundation
import Testing
@testable import OctoSwitchCore

@Suite struct GitConfigInstallerTests {
    let home: URL
    let installer: GitConfigInstaller
    let me = Account(login: "me", name: "Me Personal", email: "me@x.com")
    let work = Account(login: "me-work", name: "Me Work", email: "me@work.com")

    init() throws {
        home = FileManager.default.temporaryDirectory.appendingPathComponent("octoswitch-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: home, withIntermediateDirectories: true)
        installer = GitConfigInstaller(homeDirectory: home, helperExecutable: "/Applications/OctoSwitch.app/Contents/MacOS/OctoSwitch")
    }

    var gitconfig: URL { home.appendingPathComponent(".gitconfig") }
    func read(_ url: URL) throws -> String { try String(contentsOf: url, encoding: .utf8) }

    func config(_ rules: [Rule] = []) -> AppConfig {
        AppConfig(accounts: [me, work], rules: rules, activeAccountID: me.id)
    }

    @Test func installPreservesUserContentAndAppendsBlock() throws {
        try "[core]\n\tautocrlf = input\n".write(to: gitconfig, atomically: true, encoding: .utf8)
        try installer.apply(config: config())
        let text = try read(gitconfig)
        #expect(text.hasPrefix("[core]\n\tautocrlf = input\n"))
        #expect(text.contains("# >>> octoswitch >>>"))
        #expect(text.contains("helper = \"!'/Applications/OctoSwitch.app/Contents/MacOS/OctoSwitch' credential\""))
        #expect(text.contains("useHttpPath = true"))
        #expect(FileManager.default.fileExists(atPath: home.appendingPathComponent(".gitconfig.octoswitch-backup").path))
    }

    @Test func applyIsIdempotent() throws {
        try installer.apply(config: config())
        let first = try read(gitconfig)
        try installer.apply(config: config())
        #expect(try read(gitconfig) == first)
        #expect(first.components(separatedBy: "# >>> octoswitch >>>").count == 2)
    }

    @Test func writesActiveIdentityFile() throws {
        try installer.apply(config: config())
        let active = try read(installer.activeIdentityFile)
        #expect(active.contains("name = Me Personal"))
        #expect(active.contains("email = me@x.com"))
    }

    @Test func folderAndOwnerRulesGetConditionalIncludesAfterActive() throws {
        let folder = Rule(kind: .folder, pattern: "~/work", accountID: work.id)
        let owner = Rule(kind: .owner, pattern: "acme", accountID: work.id)
        try installer.apply(config: config([folder, owner]))
        let text = try read(gitconfig)
        let activeIdx = try #require(text.range(of: "active.gitconfig")).lowerBound
        let ownerIdx = try #require(text.range(of: "[includeIf \"hasconfig:remote.*.url:https://github.com/acme/**\"]")).lowerBound
        let folderIdx = try #require(text.range(of: "[includeIf \"gitdir:\(home.path)/work/\"]")).lowerBound
        #expect(activeIdx < ownerIdx)
        #expect(ownerIdx < folderIdx)
        let ruleFile = try read(installer.ruleIdentityFile(for: folder))
        #expect(ruleFile.contains("email = me@work.com"))
    }

    @Test func uninstallRemovesOnlyBlockAndFiles() throws {
        try "[user]\n\tname = Original\n".write(to: gitconfig, atomically: true, encoding: .utf8)
        try installer.apply(config: config([Rule(kind: .folder, pattern: "~/w", accountID: work.id)]))
        try installer.uninstall()
        #expect(try read(gitconfig) == "[user]\n\tname = Original\n")
        #expect(!FileManager.default.fileExists(atPath: installer.managedDirectory.path))
    }

    @Test func isInstalledReflectsBlockPresence() throws {
        #expect(!installer.isInstalled)
        try installer.apply(config: config())
        #expect(installer.isInstalled)
    }

    @Test func realGitParsesGeneratedConfig() throws {
        try installer.apply(config: config([Rule(kind: .folder, pattern: "~/work", accountID: work.id)]))
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        process.arguments = ["git", "config", "--file", gitconfig.path, "--get-all", "credential.https://github.com.helper"]
        let pipe = Pipe()
        process.standardOutput = pipe
        try process.run()
        process.waitUntilExit()
        let out = String(data: pipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
        #expect(process.terminationStatus == 0)
        #expect(out == "\n!'/Applications/OctoSwitch.app/Contents/MacOS/OctoSwitch' credential\n")
    }

    @Test func applyReplacesLegacyGhtmBlockAndDirectory() throws {
        let legacyDir = home.appendingPathComponent(".config/ghtm")
        try FileManager.default.createDirectory(at: legacyDir, withIntermediateDirectories: true)
        try "[user]\n\tname = Original\n# >>> ghtm >>>\n[include]\n\tpath = old\n# <<< ghtm <<<\n"
            .write(to: gitconfig, atomically: true, encoding: .utf8)
        try "old backup".write(to: home.appendingPathComponent(".gitconfig.ghtm-backup"), atomically: true, encoding: .utf8)
        #expect(installer.isInstalled)
        try installer.apply(config: config())
        let text = try read(gitconfig)
        #expect(!text.contains("ghtm"))
        #expect(text.hasPrefix("[user]\n\tname = Original\n# >>> octoswitch >>>"))
        #expect(!FileManager.default.fileExists(atPath: legacyDir.path))
        // The pre-OctoSwitch backup is kept, renamed, rather than overwritten by a backup that contains a block.
        #expect(try read(installer.backupURL) == "old backup")
    }

    @Test func uninstallAlsoRemovesLegacyBlock() throws {
        try "[core]\n\tx = 1\n# >>> ghtm >>>\n[include]\n# <<< ghtm <<<\n".write(to: gitconfig, atomically: true, encoding: .utf8)
        try installer.uninstall()
        #expect(try read(gitconfig) == "[core]\n\tx = 1\n")
    }
}
