import Foundation

enum GitHubAuthState: Equatable {
    case signedOut
    case missingClientID
    case waitingForBrowser(userCode: String, verificationURL: URL)
    case polling
    case signedIn
    case failed(String)

    var label: String {
        switch self {
        case .signedOut: "Signed out"
        case .missingClientID: "Setup needed"
        case .waitingForBrowser: "Authorize"
        case .polling: "Waiting"
        case .signedIn: "Signed in"
        case .failed: "Failed"
        }
    }
}

struct GitHubDeviceCode: Decodable {
    let deviceCode: String
    let userCode: String
    let verificationURI: URL
    let expiresIn: Int
    let interval: Int

    enum CodingKeys: String, CodingKey {
        case deviceCode = "device_code"
        case userCode = "user_code"
        case verificationURI = "verification_uri"
        case expiresIn = "expires_in"
        case interval
    }
}

struct GitHubAccessTokenResponse: Decodable {
    let accessToken: String?
    let tokenType: String?
    let scope: String?
    let error: String?
    let errorDescription: String?

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case tokenType = "token_type"
        case scope
        case error
        case errorDescription = "error_description"
    }
}
