import Foundation

struct EncryptedConfigurationFile: Codable {
    let format: String
    let version: Int
    let algorithm: String
    let kdf: String
    let salt: String?
    let payload: String

    static let currentFormat = "com.macdevisland.config"
    static let currentVersion = 1
    static let currentAlgorithm = "AES.GCM.256"
}

enum ConfigurationSecurityError: LocalizedError {
    case invalidFile
    case missingPassphrase
    case decryptionFailed

    var errorDescription: String? {
        switch self {
        case .invalidFile: "Invalid MacDevIsland config file"
        case .missingPassphrase: "Passphrase is required"
        case .decryptionFailed: "Could not unlock config file"
        }
    }
}
