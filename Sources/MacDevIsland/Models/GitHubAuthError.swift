import Foundation

enum GitHubAuthError: LocalizedError {
    case expired
    case missingToken
    case oauth(String)

    var errorDescription: String? {
        switch self {
        case .expired: "GitHub authorization expired"
        case .missingToken: "GitHub did not return an access token"
        case .oauth(let error): "GitHub authorization failed: \(error)"
        }
    }
}
