import Foundation

/// Keeps the `gh` CLI's active github.com account in step with the app.
public struct GHCLISync: Sendable {
    public let executable: String?

    public init(executable: String? = GHCLISync.locate()) {
        self.executable = executable
    }

    public static func locate() -> String? {
        ["/opt/homebrew/bin/gh", "/usr/local/bin/gh", "/usr/bin/gh"]
            .first { FileManager.default.isExecutableFile(atPath: $0) }
    }

    public var isAvailable: Bool { executable != nil }

    /// Switches gh to `login`, logging it in with `token` first if gh doesn't know it yet.
    public func activate(login: String, token: String) throws {
        guard let executable else { return }
        if try run(executable, ["auth", "switch", "--hostname", "github.com", "--user", login]).status == 0 { return }
        let result = try run(executable, ["auth", "login", "--hostname", "github.com", "--git-protocol", "https", "--with-token"], stdin: token)
        guard result.status == 0 else {
            throw GHCLISyncError(message: result.stderr.isEmpty ? "gh auth login failed" : result.stderr)
        }
    }

    private func run(_ exe: String, _ args: [String], stdin: String? = nil) throws -> (status: Int32, stderr: String) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: exe)
        process.arguments = args
        let errPipe = Pipe()
        process.standardError = errPipe
        process.standardOutput = FileHandle.nullDevice
        let inPipe = Pipe()
        process.standardInput = inPipe
        try process.run()
        if let stdin { inPipe.fileHandleForWriting.write(Data(stdin.utf8)) }
        try inPipe.fileHandleForWriting.close()
        process.waitUntilExit()
        let err = String(data: errPipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
        return (process.terminationStatus, err.trimmingCharacters(in: .whitespacesAndNewlines))
    }
}
