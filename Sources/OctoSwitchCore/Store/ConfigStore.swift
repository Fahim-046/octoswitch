import Foundation

/// Reads and writes `AppConfig` as JSON. Shared by the app and the credential helper.
public struct ConfigStore: Sendable {
    public let fileURL: URL

    public init(fileURL: URL = ConfigStore.defaultURL) {
        self.fileURL = fileURL
    }

    public static var defaultURL: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/OctoSwitch/config.json")
    }

    /// Where the app kept its settings when it was called GH Token Manager.
    public static var legacyURL: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/GHTokenManager/config.json")
    }

    /// Moves a config file from an older location, if there is one and no current config exists yet.
    public func migrate(from legacy: URL = ConfigStore.legacyURL) {
        let fm = FileManager.default
        guard fm.fileExists(atPath: legacy.path), !fm.fileExists(atPath: fileURL.path) else { return }
        try? fm.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        guard (try? fm.moveItem(at: legacy, to: fileURL)) != nil else { return }
        let legacyDir = legacy.deletingLastPathComponent()
        if (try? fm.contentsOfDirectory(atPath: legacyDir.path))?.isEmpty == true {
            try? fm.removeItem(at: legacyDir)
        }
    }

    public func load() -> AppConfig {
        guard let data = try? Data(contentsOf: fileURL) else { return AppConfig() }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return (try? decoder.decode(AppConfig.self, from: data)) ?? AppConfig()
    }

    public func save(_ config: AppConfig) throws {
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        try encoder.encode(config).write(to: fileURL, options: .atomic)
    }
}
