import Foundation
import OctoSwitchCore

/// Entry point for git's credential helper protocol (no UI, no AppKit).
enum CredentialCommand {
    static func run(action: String) -> Int32 {
        let input = String(data: FileHandle.standardInput.readDataToEndOfFile(), encoding: .utf8) ?? ""
        let store = ConfigStore()
        store.migrate()
        var config = store.load()
        let handler = CredentialHandler(vault: KeychainTokenVault())
        let cwd = FileManager.default.currentDirectoryPath

        if action == "erase", let account = handler.account(forInput: input, cwd: cwd, config: config),
           let index = config.accounts.firstIndex(where: { $0.id == account.id }) {
            // git only erases after the server rejected the credential: flag it for the menu bar.
            config.accounts[index].lastError = "GitHub rejected this token during a git operation."
            try? store.save(config)
        }

        let output = handler.handle(action: action, input: input, cwd: cwd, config: config)
        FileHandle.standardOutput.write(Data(output.utf8))
        return 0
    }
}
