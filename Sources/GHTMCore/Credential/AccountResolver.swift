import Foundation

/// Decides which account git should use: folder rule > owner rule > active account.
public struct AccountResolver: Sendable {
    public let homeDirectory: String

    public init(homeDirectory: String = FileManager.default.homeDirectoryForCurrentUser.path) {
        self.homeDirectory = homeDirectory
    }

    public func resolve(config: AppConfig, cwd: String, owner: String?) -> Account? {
        let dir = normalize(cwd)
        let folderMatch = config.rules
            .filter { $0.kind == .folder && config.account(id: $0.accountID) != nil }
            .map { (rule: $0, path: normalize(expand($0.pattern))) }
            .filter { dir == $0.path || dir.hasPrefix($0.path + "/") }
            .max { $0.path.count < $1.path.count }
        if let folderMatch { return config.account(id: folderMatch.rule.accountID) }

        if let owner = owner?.lowercased(),
           let rule = config.rules.first(where: {
               $0.kind == .owner && $0.pattern.lowercased() == owner && config.account(id: $0.accountID) != nil
           }) {
            return config.account(id: rule.accountID)
        }
        return config.activeAccount
    }

    /// Expands a leading `~` to the home directory.
    public func expand(_ path: String) -> String {
        if path == "~" { return homeDirectory }
        if path.hasPrefix("~/") { return homeDirectory + path.dropFirst(1) }
        return path
    }

    private func normalize(_ path: String) -> String {
        var p = URL(fileURLWithPath: path).resolvingSymlinksInPath().standardizedFileURL.path
        while p.count > 1 && p.hasSuffix("/") { p.removeLast() }
        return p
    }
}
