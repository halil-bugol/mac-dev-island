# GitHub Setup

MacDevIsland uses GitHub OAuth Device Flow so users can connect their GitHub account from the macOS app without creating personal tokens manually.

## Create the Official OAuth App

1. Open GitHub Developer Settings:
   https://github.com/settings/developers
2. Select `OAuth Apps`.
3. Click `New OAuth App`.
4. Use these values:

```text
Application name: MacDevIsland
Homepage URL: https://github.com/halil-bugol/mac-dev-island
Authorization callback URL: http://localhost
```

Device Flow does not use the callback URL in the app, but GitHub requires one for OAuth App registration.

5. Create the app.
6. Enable `Device Flow` in the OAuth App settings.
7. Copy the `Client ID`.
8. Paste it into:

```swift
// Sources/MacDevIsland/Configuration/GitHubOAuthConfig.swift
static let officialClientID = "YOUR_CLIENT_ID"
```

## Recommended OAuth Settings

```text
[x] Enable Device Flow
[ ] Expire user access tokens
```

Expiring tokens are a good future upgrade, but they require refresh-token handling. For the current app flow, tokens are stored locally in macOS Keychain.

## Requested Scopes

MacDevIsland currently requests:

```text
notifications repo
```

`notifications` lets the app read GitHub notifications. `repo` is needed when notification subjects include private repository resources.

## Security Model

The OAuth `client_id` is public by design and can be bundled with the open-source app. Device Flow does not require a `client_secret`.

MacDevIsland must never store GitHub access tokens in config files. Tokens are stored only in macOS Keychain. Exported `.mdi-config` files are encrypted and do not include access tokens.

## User Flow

1. User opens `Control Center > Account`.
2. User clicks `Connect GitHub`.
3. MacDevIsland requests a device code from GitHub.
4. MacDevIsland opens the browser at `https://github.com/login/device`.
5. MacDevIsland shows the code in both Control Center and the island.
6. User enters the code in GitHub.
7. GitHub returns an access token to the app.
8. MacDevIsland stores the token in Keychain and starts polling notifications.

## Custom Client ID

Self-hosted or development builds can override the official OAuth App client ID from `Control Center > Setup`. This value is saved in the encrypted `.mdi-config` file.
