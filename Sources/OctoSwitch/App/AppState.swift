import AppKit
import Foundation
import OctoSwitchCore
import ServiceManagement
import UserNotifications

/// Single source of truth for the UI; every change is saved and pushed to git/gh.
@MainActor
final class AppState: ObservableObject {
    static let settingsWindowID = "settings"

    @Published private(set) var config: AppConfig
    @Published private(set) var integrationInstalled: Bool
    @Published var statusMessage: String?
    @Published var launchAtLogin: Bool = SMAppService.mainApp.status == .enabled

    private let store = ConfigStore()
    private let vault: TokenVault = KeychainTokenVault()
    private let client = GitHubClient()
    private let gh = GHCLISync()
    private let installer: GitConfigInstaller
    private var refreshTimer: Timer?

    init() {
        installer = GitConfigInstaller(helperExecutable: Bundle.main.executablePath ?? CommandLine.arguments[0])
        store.migrate()
        config = store.load()
        integrationInstalled = installer.isInstalled
        if integrationInstalled { try? installer.apply(config: config) } // refresh helper path if the app moved
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
        notifyExpiringTokens()
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.reloadFromDisk() }
        }
    }

    var ghAvailable: Bool { gh.isAvailable }

    var hasProblem: Bool {
        !integrationInstalled || config.accounts.contains { $0.lastError != nil || $0.isExpired() }
    }

    func token(for account: Account) -> String? { vault.token(for: account.id) }

    // MARK: Accounts

    /// Validates `token` with GitHub, then stores it. Replaces the token if the login already exists.
    func addAccount(token rawToken: String) async throws {
        let token = rawToken.trimmingCharacters(in: .whitespacesAndNewlines)
        let info = try await client.fetchUser(token: token)
        var account: Account
        if let existing = config.accounts.first(where: { $0.login.caseInsensitiveCompare(info.login) == .orderedSame }) {
            account = existing
        } else {
            account = Account(login: info.login, name: info.name, email: info.email)
        }
        account.avatarURL = info.avatarURL
        account.scopes = info.scopes
        account.expiresAt = info.expiresAt
        account.lastError = nil
        try vault.save(token: token, for: account.id)
        mutate { cfg in
            if let i = cfg.accounts.firstIndex(where: { $0.id == account.id }) { cfg.accounts[i] = account }
            else { cfg.accounts.append(account) }
            if cfg.activeAccountID == nil { cfg.activeAccountID = account.id }
        }
        statusMessage = "Added \(account.login)"
    }

    func updateIdentity(of account: Account, name: String, email: String) {
        mutate { cfg in
            guard let i = cfg.accounts.firstIndex(where: { $0.id == account.id }) else { return }
            cfg.accounts[i].name = name
            cfg.accounts[i].email = email
        }
    }

    func remove(_ account: Account) {
        try? vault.deleteToken(for: account.id)
        mutate { cfg in
            cfg.accounts.removeAll { $0.id == account.id }
            cfg.rules.removeAll { $0.accountID == account.id }
            if cfg.activeAccountID == account.id { cfg.activeAccountID = cfg.accounts.first?.id }
        }
    }

    /// Re-checks a token with GitHub and refreshes scopes/expiry.
    func test(_ account: Account) async -> String {
        guard let token = vault.token(for: account.id) else { return "No token in Keychain." }
        do {
            let info = try await client.fetchUser(token: token)
            mutate { cfg in
                guard let i = cfg.accounts.firstIndex(where: { $0.id == account.id }) else { return }
                cfg.accounts[i].scopes = info.scopes
                cfg.accounts[i].expiresAt = info.expiresAt
                cfg.accounts[i].lastError = nil
            }
            return info.login == account.login ? "OK — authenticated as \(info.login)" : "Token belongs to \(info.login), not \(account.login)!"
        } catch {
            mutate { cfg in
                guard let i = cfg.accounts.firstIndex(where: { $0.id == account.id }) else { return }
                cfg.accounts[i].lastError = error.localizedDescription
            }
            return error.localizedDescription
        }
    }

    func activate(_ account: Account) {
        mutate { $0.activeAccountID = account.id }
        statusMessage = "Active: \(account.login)"
        guard config.ghSyncEnabled, let token = vault.token(for: account.id) else { return }
        let gh = self.gh
        Task.detached {
            do { try gh.activate(login: account.login, token: token) }
            catch { await MainActor.run { self.statusMessage = error.localizedDescription } }
        }
    }

    // MARK: Rules

    func addRule(kind: RuleKind, pattern: String, accountID: UUID) {
        var value = pattern.trimmingCharacters(in: .whitespacesAndNewlines)
        if kind == .owner {
            value = value.replacingOccurrences(of: "https://github.com/", with: "")
                .trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        }
        guard !value.isEmpty else { return }
        mutate { $0.rules.append(Rule(kind: kind, pattern: value, accountID: accountID)) }
    }

    func removeRule(_ rule: Rule) {
        mutate { $0.rules.removeAll { $0.id == rule.id } }
    }

    func whichAccount(folder: String, owner: String?) -> Account? {
        AccountResolver().resolve(config: config, cwd: folder, owner: owner?.isEmpty == true ? nil : owner)
    }

    // MARK: Integration & settings

    func installIntegration() {
        do {
            try installer.apply(config: config)
            integrationInstalled = true
            statusMessage = "Git integration installed"
        } catch {
            statusMessage = "Install failed: \(error.localizedDescription)"
        }
    }

    func uninstallIntegration() {
        do {
            try installer.uninstall()
            integrationInstalled = false
            statusMessage = "Git integration removed"
        } catch {
            statusMessage = "Uninstall failed: \(error.localizedDescription)"
        }
    }

    func setGHSync(_ enabled: Bool) {
        mutate { $0.ghSyncEnabled = enabled }
    }

    func setLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        } catch {
            statusMessage = "Launch at login: \(error.localizedDescription)"
        }
        launchAtLogin = SMAppService.mainApp.status == .enabled
    }

    /// Re-creates each token's Keychain item so only this build of OctoSwitch can read it.
    func resaveTokens() {
        guard let keychain = vault as? KeychainTokenVault else { return }
        var failures: [String] = []
        for account in config.accounts {
            do { try keychain.resave(for: account.id) } catch { failures.append(account.login) }
        }
        statusMessage = failures.isEmpty
            ? "Re-saved \(config.accounts.count) token(s) in the Keychain"
            : "Couldn't re-save: \(failures.joined(separator: ", "))"
    }

    var gitconfigPath: String { installer.gitconfigURL.path }

    // MARK: Internals

    private func mutate(_ change: (inout AppConfig) -> Void) {
        var next = config
        // Keep "token rejected" flags the credential helper may have written since the last reload.
        let disk = store.load()
        for i in next.accounts.indices where next.accounts[i].lastError == nil {
            next.accounts[i].lastError = disk.account(id: next.accounts[i].id)?.lastError
        }
        change(&next)
        config = next
        do {
            try store.save(next)
            if integrationInstalled { try installer.apply(config: next) }
        } catch {
            statusMessage = "Save failed: \(error.localizedDescription)"
        }
    }

    private func reloadFromDisk() {
        let disk = store.load()
        if disk != config { config = disk }
        integrationInstalled = installer.isInstalled
    }

    private func notifyExpiringTokens() {
        for account in config.accounts where account.expiresSoon() || account.isExpired() {
            let content = UNMutableNotificationContent()
            content.title = account.isExpired() ? "GitHub token expired" : "GitHub token expires soon"
            content.body = "\(account.login): replace the token in OctoSwitch."
            let request = UNNotificationRequest(identifier: "expiry-\(account.id)", content: content, trigger: nil)
            UNUserNotificationCenter.current().add(request)
        }
    }
}
