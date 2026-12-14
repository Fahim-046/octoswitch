import Foundation

// The same binary serves as git's credential helper: `OctoSwitch credential get|store|erase`.
// Using one executable means Keychain items created by the app are readable without prompts.
let arguments = CommandLine.arguments
if arguments.count >= 2 && arguments[1] == "credential" {
    exit(CredentialCommand.run(action: arguments.count >= 3 ? arguments[2] : "get"))
} else if arguments.count >= 2 && arguments[1] == "resave-tokens" {
    exit(ResaveTokensCommand.run())
} else {
    OctoSwitchApp.main()
}
