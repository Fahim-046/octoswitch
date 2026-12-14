# 🐙 OctoSwitch

A macOS menu bar app for switching between GitHub accounts that use personal access tokens (PATs).

- Tokens are stored in the **macOS Keychain**, never in git config files.
- The app **is git's credential helper** for `https://github.com`, so git asks it for a token on every push, pull or clone. You never paste a token again.
- **Active account**: pick one from the menu bar. It's used everywhere unless a rule says otherwise.
- **Rules** override the active account:
  - **Folder rule**: `~/work` → `me-work` (the longest matching folder wins)
  - **Owner rule**: `github.com/acme-corp/*` → `me-work`
  - Order of precedence: folder rule, then owner rule, then the active account.
- **Commit identity**: `user.name` and `user.email` follow the same account (via `include`/`includeIf` files in `~/.config/octoswitch`).
- **gh CLI sync** (optional): switching the active account also runs `gh auth switch`.
- Warns about expired or soon-to-expire tokens, and flags tokens GitHub rejects.

## Build & install

```bash
swift test                       # 31 unit tests for the core logic
./scripts/bundle.sh --install    # builds build/OctoSwitch.app and copies it to /Applications
open /Applications/OctoSwitch.app
```

Requires macOS 14+ and Xcode (Swift 6).

## First run

1. Menu bar icon → **Settings…** → **Accounts** → **Add Account…** → paste a PAT. The app looks up the login, name, email, scopes and expiry from GitHub.
2. **General** → **Install** git integration.
3. Optionally add **Rules**.

## What it changes in `~/.gitconfig`

It appends one marked block. Everything outside the block stays as it is, and a backup is saved once as `~/.gitconfig.octoswitch-backup`:

```ini
# >>> octoswitch >>>
[credential "https://github.com"]
	helper =
	helper = "!'/Applications/OctoSwitch.app/Contents/MacOS/OctoSwitch' credential"
	useHttpPath = true
[include]
	path = ~/.config/octoswitch/active.gitconfig
[includeIf "hasconfig:remote.*.url:https://github.com/acme-corp/**"]
	path = ~/.config/octoswitch/rules/<id>.gitconfig
[includeIf "gitdir:/Users/you/work/"]
	path = ~/.config/octoswitch/rules/<id>.gitconfig
# <<< octoswitch <<<
```

The empty `helper =` resets any earlier github.com helpers (such as `gh auth git-credential` or `osxkeychain`) so they don't fight over credentials. **Uninstall** removes only this block.

## Debugging

```bash
# Which credential would git get here?
printf 'protocol=https\nhost=github.com\npath=acme-corp/repo.git\n\n' | \
  "/Applications/OctoSwitch.app/Contents/MacOS/OctoSwitch" credential get

GIT_TRACE=1 git ls-remote https://github.com/OWNER/REPO   # shows the helper being called
git config user.email                                    # identity in the current repo
```

## Notes

- The app is ad-hoc signed. After you **rebuild** it, macOS may ask once for Keychain access to existing tokens. Choose **Always Allow**.
- Owner rules for `user.name`/`user.email` use git's `hasconfig:remote.*.url`, which needs git 2.36 or later.
- Upgrading from the earlier "GH Token Manager" build: OctoSwitch picks up its settings, Keychain tokens and `~/.gitconfig` block automatically.
- Settings are stored in `~/Library/Application Support/OctoSwitch/config.json` (this file holds no tokens).

## Layout

```
Sources/OctoSwitchCore/  pure logic (unit-tested): models, Keychain vault, resolver,
                         credential protocol, ~/.gitconfig installer, GitHub API client, gh sync
Sources/OctoSwitch/      main.swift (helper mode vs UI), SwiftUI menu bar + settings
Tests/OctoSwitchCoreTests/ Swift Testing suites
scripts/bundle.sh        builds the .app bundle (LSUIElement, ad-hoc codesign)
```
