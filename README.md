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

## Installation

There is no prebuilt download yet. You build OctoSwitch from source, which takes about a minute.

### Requirements

- macOS 14 (Sonoma) or later
- Xcode 16 or later (for the Swift 6 toolchain). Check with `swift --version`.
- git 2.36 or later (macOS ships a recent enough version)
- Optional: the [GitHub CLI](https://cli.github.com) (`gh`), if you want it to switch accounts too

### 1. Build and install the app

```bash
git clone https://github.com/Fahim-046/octoswitch.git
cd octoswitch
./scripts/make-signing-cert.sh    # once: avoids repeated Keychain prompts (see below)
./scripts/bundle.sh --install
open /Applications/OctoSwitch.app
```

`bundle.sh --install` builds `build/OctoSwitch.app`, quits any running copy, and copies the app to `/Applications`. OctoSwitch lives in the **menu bar** and has no Dock icon.

To run the unit tests first: `swift test`.

### 2. Create a token for each GitHub account

Do this while signed in to each account on github.com, at [github.com/settings/tokens](https://github.com/settings/tokens):

- **Classic token:** select the `repo` scope. Add `read:org` and `workflow` if you also use `gh` or push GitHub Actions workflows.
- **Fine-grained token:** give it **Contents: Read and write** on the repositories you push to.

Pick an expiry date. OctoSwitch warns you 7 days before a token expires.

### 3. Add your accounts

Click the OctoSwitch icon in the menu bar → **Settings** (⚙︎) → **Accounts** → **Add Account**, and paste a token. OctoSwitch checks the token with GitHub and fills in the login, name, email, scopes and expiry. Repeat for each account.

The first account you add becomes the active one. Change it at any time from the menu bar.

### 4. Turn on the git integration

Go to **Settings** → **General** → **Install**, or click **Install** in the banner in the menu bar popover.

This registers OctoSwitch as git's credential helper for `https://github.com` (see [What it changes in `~/.gitconfig`](#what-it-changes-in-gitconfig)). If git currently uses another helper for github.com, such as `gh auth git-credential` or `osxkeychain`, OctoSwitch takes over for github.com. Add all your accounts first. The `gh` CLI itself keeps working.

### 5. Add rules (optional)

In **Settings** → **Rules**:

- **Folder rule:** `~/work` → your work account
- **Owner rule:** `github.com/my-company/*` → your work account

A matching rule always wins over the active account, so for those repos you never need to switch.

### 6. Check that it works

```bash
cd some/github/repo
GIT_TRACE=1 git fetch 2>&1 | grep -i octoswitch   # shows OctoSwitch being asked for credentials
git config user.email                             # the email for the account picked here
```

The first time git asks OctoSwitch for a token, macOS asks whether OctoSwitch can use its saved Keychain items. Enter your login password and choose **Always Allow** (not **Allow**, which works only once). You may see this once per account.

Settings → **General** also has a **Which account would git use?** checker for any folder.

### Optional settings

In **Settings** → **General**:

- **Switch gh CLI account too:** runs `gh auth switch` whenever you change the active account
- **Launch at login:** keeps OctoSwitch in the menu bar after a restart (this works when the app is in `/Applications`)

### Updating

```bash
cd octoswitch
git pull
./scripts/bundle.sh --install
open /Applications/OctoSwitch.app
```

Your accounts, rules and tokens are kept. If you created the local signing certificate (see [Code signing](#code-signing-and-keychain-prompts)), updates don't trigger Keychain prompts.

### Uninstalling

1. **Settings** → **General** → **Uninstall**. This removes the OctoSwitch block from `~/.gitconfig` and deletes `~/.config/octoswitch`.
2. Quit OctoSwitch from the menu bar popover (⏻) and delete `/Applications/OctoSwitch.app`.
3. Optionally, remove the saved settings and tokens:
   ```bash
   rm -rf ~/Library/Application\ Support/OctoSwitch
   while security delete-generic-password -s com.ghtm.GHTokenManager.token >/dev/null 2>&1; do :; done
   ```

If git should go back to using `gh` for credentials afterwards, run `gh auth setup-git`.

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

## Code signing and Keychain prompts

macOS only lets an app read its Keychain items without asking if it recognises the app, and that depends on how the app is signed.

**Recommended: a local signing certificate.** Run this once, before your first build:

```bash
./scripts/make-signing-cert.sh
```

It creates a self-signed certificate called **OctoSwitch Local Signing** in your login keychain. The certificate exists only on your Mac and isn't tied to any Apple account. macOS asks for your password once to trust it for code signing. From then on, `scripts/bundle.sh` signs every build with it, so after one **Always Allow** per token, git operations and future rebuilds don't prompt again.

**Fallback: ad-hoc signing.** Without that certificate, the script signs ad-hoc and prints a warning. macOS then trusts only that exact build, so **every rebuild asks for Keychain access again**, once per token.

The bundle script never picks one of your Apple Development certificates by itself. To sign with a specific certificate, or to force ad-hoc signing:

```bash
security find-identity -v -p codesigning                       # list your certificates
OCTOSWITCH_SIGN_IDENTITY="<name or SHA-1>" ./scripts/bundle.sh --install
OCTOSWITCH_SIGN_IDENTITY="-" ./scripts/bundle.sh --install     # ad-hoc
```

After you switch to a different certificate, macOS asks once more per token. Click **Always Allow** on each prompt.

Tokens may still list older builds as allowed, such as builds signed with a previous certificate. To clear those, re-save the tokens so that only the current build can read them. Use **Settings → General → Re-save Tokens**, or run:

```bash
/Applications/OctoSwitch.app/Contents/MacOS/OctoSwitch resave-tokens
```

To remove the local certificate later, open **Keychain Access**, search for "OctoSwitch Local Signing", and delete the certificate and its private key.

## Notes

- Owner rules for `user.name`/`user.email` use git's `hasconfig:remote.*.url`, which needs git 2.36 or later.
- Upgrading from the earlier "GH Token Manager" build: OctoSwitch picks up its settings, Keychain tokens and `~/.gitconfig` block automatically.
- Settings are stored in `~/Library/Application Support/OctoSwitch/config.json` (this file holds no tokens).

## Layout

```
Sources/OctoSwitchCore/  pure logic (unit-tested): models, Keychain vault, resolver,
                         credential protocol, ~/.gitconfig installer, GitHub API client, gh sync
Sources/OctoSwitch/      main.swift (helper mode vs UI), SwiftUI menu bar + settings
Tests/OctoSwitchCoreTests/ Swift Testing suites
scripts/bundle.sh        builds and signs the .app bundle (LSUIElement); --install copies it to /Applications
scripts/make-signing-cert.sh  creates the self-signed "OctoSwitch Local Signing" certificate
scripts/make-icon.sh     regenerates Resources/AppIcon.icns from scripts/make-icon.swift
```
