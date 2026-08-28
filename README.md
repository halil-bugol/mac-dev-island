# MacDevIsland

MacDevIsland, or `mdi`, is an open-source macOS developer toolbar inspired by DynamicLake-style Dynamic Island utilities. It floats at the top center of the screen, starts as a mini island, and expands into a Liquid Glass developer control surface.

## Features

- Top-center floating `NSPanel` with a DynamicLake-like Liquid Glass style.
- `Select MDI` mode switcher for Glance, Build, Services, Drop, and Timer.
- Git branch and working tree summary.
- Local service checks for common developer ports: `3000`, `8080`, `5173`, and `5432`.
- CPU and memory indicators.
- Drag and drop file capture for quick terminal actions.
- Focus timer for coding sprints.
- Developer actions for refresh, `swift build`, terminal opening, `git status`, and recent commits.
- Menu bar item for refresh, expand, and quit.

## Run

```bash
swift run mdi
```

The app requires macOS 13 or newer.

## Configuration

MacDevIsland uses locked configuration files:

- Local settings live in `~/Library/Application Support/MacDevIsland/config.mdi-config`.
- Config files are encrypted with AES-GCM, not stored as editable JSON.
- The local encryption key is generated on-device and stored in macOS Keychain.
- Secrets such as GitHub OAuth tokens live in macOS Keychain and are never exported.

Open `Control Center > Setup` to export or import `macdevisland.mdi-config`. Transfer files are encrypted with a passphrase so users can move plugin settings, local service ports, and integration setup between Macs without writing readable secrets to disk.

## Control Center

MacDevIsland separates quick status from configuration:

- The island is the always-visible glance surface.
- Control Center handles account login, plugin toggles, setup, and future installation flows.
- Open it from the menu bar item with `Open Control Center`.

Plugin toggles in Control Center immediately affect which MDI modes appear in the island picker.

## GitHub Notifications

MacDevIsland uses GitHub OAuth Device Flow for account connection. The app opens GitHub in your browser, shows a short verification code, then stores the received token in macOS Keychain.

MacDevIsland is designed to ship with one official public GitHub OAuth App client ID. GitHub OAuth Device Flow for desktop apps does not require a client secret, so the official `client_id` can be bundled safely. For self-hosted or development builds, users can override it in `Control Center > Setup` with a custom OAuth App client ID. The requested scopes are `notifications repo` so the app can read unread notifications across public and private repositories.

MacDevIsland polls unread GitHub notifications every 60 seconds and shows them in the `GitHub` MDI mode. See `docs/github-setup.md` for the full OAuth App setup guide.


## Testing

```bash
swift test
```

For UI smoke testing, open `Control Center > Account` and click `Load Demo Notifications`. This injects local sample GitHub notifications without creating issues, mentions, or API writes on GitHub.

## Project Structure

```text
Sources/MacDevIsland/
  Core/          App entry point, floating window controller, Control Center window
  Models/        Plain data types and UI enums
  Services/      Config store, Shell, system metrics, GitHub API clients, Keychain token store
  State/         Observable app state and polling timers
  Utilities/     Formatting and string helpers
  Views/         Root views, reusable components, MDI modes, and settings screens
```

## Customize

Edit `LocalService.defaults` in `Sources/MacDevIsland/Models/LocalService.swift` to track your own ports.

## Open Source

MacDevIsland is licensed under the Apache License 2.0. See `LICENSE` and `NOTICE` for details.

- Read `CONTRIBUTING.md` before opening pull requests.
- Follow `CODE_OF_CONDUCT.md` in project spaces.
- Report sensitive security issues using `SECURITY.md`.
- Check `CHANGELOG.md` for notable changes.
