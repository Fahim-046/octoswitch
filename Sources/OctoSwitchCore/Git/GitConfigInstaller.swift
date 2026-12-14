import Foundation

/// Manages a marked block in `~/.gitconfig` plus identity include files under `~/.config/octoswitch`.
public struct GitConfigInstaller: Sendable {
    public static let beginMarker = "# >>> octoswitch >>>"
    public static let endMarker = "# <<< octoswitch <<<"
    /// Markers written before the app was renamed from GH Token Manager; recognised and replaced.
    static let legacyMarkers = [(begin: "# >>> ghtm >>>", end: "# <<< ghtm <<<")]
    static var allMarkers: [(begin: String, end: String)] { [(beginMarker, endMarker)] + legacyMarkers }

    public let homeDirectory: URL
    public let helperExecutable: String

    public init(homeDirectory: URL = FileManager.default.homeDirectoryForCurrentUser, helperExecutable: String) {
        self.homeDirectory = homeDirectory
        self.helperExecutable = helperExecutable
    }

    public var gitconfigURL: URL { homeDirectory.appendingPathComponent(".gitconfig") }
    public var backupURL: URL { homeDirectory.appendingPathComponent(".gitconfig.octoswitch-backup") }
    public var managedDirectory: URL { homeDirectory.appendingPathComponent(".config/octoswitch") }
    var legacyBackupURL: URL { homeDirectory.appendingPathComponent(".gitconfig.ghtm-backup") }
    var legacyManagedDirectory: URL { homeDirectory.appendingPathComponent(".config/ghtm") }
    public var activeIdentityFile: URL { managedDirectory.appendingPathComponent("active.gitconfig") }

    public func ruleIdentityFile(for rule: Rule) -> URL {
        managedDirectory.appendingPathComponent("rules/\(rule.id.uuidString).gitconfig")
    }

    public var isInstalled: Bool {
        guard let text = try? String(contentsOf: gitconfigURL, encoding: .utf8) else { return false }
        return Self.allMarkers.contains { text.contains($0.begin) }
    }

    /// Writes identity files and (re)writes the managed block. Safe to call repeatedly.
    public func apply(config: AppConfig) throws {
        let fm = FileManager.default
        let existing = (try? String(contentsOf: gitconfigURL, encoding: .utf8)) ?? ""
        if !fm.fileExists(atPath: backupURL.path) {
            if fm.fileExists(atPath: legacyBackupURL.path) {
                try fm.moveItem(at: legacyBackupURL, to: backupURL)
            } else {
                try existing.write(to: backupURL, atomically: true, encoding: .utf8)
            }
        }
        if fm.fileExists(atPath: legacyManagedDirectory.path) { try fm.removeItem(at: legacyManagedDirectory) }

        if fm.fileExists(atPath: managedDirectory.path) { try fm.removeItem(at: managedDirectory) }
        try fm.createDirectory(at: managedDirectory.appendingPathComponent("rules"), withIntermediateDirectories: true)
        try identity(for: config.activeAccount).write(to: activeIdentityFile, atomically: true, encoding: .utf8)

        let resolver = AccountResolver(homeDirectory: homeDirectory.path)
        var ownerIncludes: [String] = []
        var folderIncludes: [String] = []
        for rule in config.rules {
            guard let account = config.account(id: rule.accountID) else { continue }
            let file = ruleIdentityFile(for: rule)
            try identity(for: account).write(to: file, atomically: true, encoding: .utf8)
            switch rule.kind {
            case .owner:
                ownerIncludes.append("[includeIf \"hasconfig:remote.*.url:https://github.com/\(rule.pattern)/**\"]\n\tpath = \(file.path)")
            case .folder:
                var dir = resolver.expand(rule.pattern)
                if !dir.hasSuffix("/") { dir += "/" }
                folderIncludes.append("[includeIf \"gitdir:\(dir)\"]\n\tpath = \(file.path)")
            }
        }

        let escaped = helperExecutable.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"")
        let block = ([
            Self.beginMarker,
            "# Managed by OctoSwitch. Edits inside this block are overwritten.",
            "[credential \"https://github.com\"]",
            "\thelper =",
            "\thelper = \"!'\(escaped)' credential\"",
            "\tuseHttpPath = true",
            "[include]",
            "\tpath = \(activeIdentityFile.path)",
        ] + ownerIncludes + folderIncludes + [Self.endMarker]).joined(separator: "\n") + "\n"

        var base = removingBlock(from: existing)
        if !base.isEmpty && !base.hasSuffix("\n") { base += "\n" }
        try (base + block).write(to: gitconfigURL, atomically: true, encoding: .utf8)
    }

    /// Removes the managed block and identity files; leaves everything else untouched.
    public func uninstall() throws {
        if let existing = try? String(contentsOf: gitconfigURL, encoding: .utf8) {
            try removingBlock(from: existing).write(to: gitconfigURL, atomically: true, encoding: .utf8)
        }
        for dir in [managedDirectory, legacyManagedDirectory] where FileManager.default.fileExists(atPath: dir.path) {
            try FileManager.default.removeItem(at: dir)
        }
    }

    private func identity(for account: Account?) -> String {
        guard let account else { return "# No active account\n" }
        return "# Generated by OctoSwitch for \(account.login)\n[user]\n\tname = \(account.name)\n\temail = \(account.email)\n"
    }

    /// Strips every managed block, current or legacy.
    private func removingBlock(from text: String) -> String {
        var result = text
        for markers in Self.allMarkers {
            while let start = result.range(of: markers.begin),
                  let end = result.range(of: markers.end, range: start.upperBound..<result.endIndex) {
                var upper = end.upperBound
                if upper < result.endIndex && result[upper] == "\n" { upper = result.index(after: upper) }
                result = String(result[..<start.lowerBound] + result[upper...])
            }
        }
        return result
    }
}
