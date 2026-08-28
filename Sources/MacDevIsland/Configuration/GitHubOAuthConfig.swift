import Foundation

enum GitHubOAuthConfig {
    // Public by design. GitHub OAuth Device Flow for desktop apps does not use a client secret.
    // Replace this placeholder after registering the official MacDevIsland OAuth App.
    static let officialClientID = "Ov23liN87oTvLt2ahEiO"
    static let scopes = "notifications repo"

    static var environmentOverrideClientID: String? {
        let value = ProcessInfo.processInfo.environment["MDI_GITHUB_CLIENT_ID"] ?? ""
        return value.isEmpty ? nil : value
    }

    static var hasOfficialClientID: Bool {
        !officialClientID.isEmpty
    }
}
