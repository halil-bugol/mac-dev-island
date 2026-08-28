import CryptoKit
import Foundation

struct ConfigurationStore {
    let fileManager: FileManager
    let keyStore: ConfigurationKeyStore

    init(fileManager: FileManager = .default, keyStore: ConfigurationKeyStore = ConfigurationKeyStore()) {
        self.fileManager = fileManager
        self.keyStore = keyStore
    }

    var configurationURL: URL {
        let base = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        return base.appendingPathComponent("MacDevIsland", isDirectory: true).appendingPathComponent("config.mdi-config")
    }

    func load() -> AppConfiguration {
        do {
            let file = try readEncryptedFile(from: configurationURL)
            let key = try keyStore.localKey()
            return try decrypt(file, using: key)
        } catch {
            return .default
        }
    }

    func save(_ configuration: AppConfiguration) throws {
        let directory = configurationURL.deletingLastPathComponent()
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        let key = try keyStore.localKey()
        let file = try encrypt(configuration, using: key, kdf: "keychain", salt: nil)
        try writeEncryptedFile(file, to: configurationURL)
    }

    func export(_ configuration: AppConfiguration, to url: URL, passphrase: String) throws {
        guard !passphrase.isEmpty else { throw ConfigurationSecurityError.missingPassphrase }
        let salt = SymmetricKey(size: .bits256).withUnsafeBytes { Data($0) }
        let key = transferKey(passphrase: passphrase, salt: salt)
        let file = try encrypt(configuration, using: key, kdf: "hkdf-sha256", salt: salt)
        try writeEncryptedFile(file, to: url)
    }

    func `import`(from url: URL, passphrase: String) throws -> AppConfiguration {
        guard !passphrase.isEmpty else { throw ConfigurationSecurityError.missingPassphrase }
        let file = try readEncryptedFile(from: url)
        guard file.format == EncryptedConfigurationFile.currentFormat else { throw ConfigurationSecurityError.invalidFile }
        guard let encodedSalt = file.salt, let salt = Data(base64Encoded: encodedSalt) else {
            throw ConfigurationSecurityError.invalidFile
        }
        let key = transferKey(passphrase: passphrase, salt: salt)
        return try decrypt(file, using: key)
    }

    private func encrypt(_ configuration: AppConfiguration, using key: SymmetricKey, kdf: String, salt: Data?) throws -> EncryptedConfigurationFile {
        let plain = try JSONEncoder().encode(configuration)
        let sealed = try AES.GCM.seal(plain, using: key)
        guard let combined = sealed.combined else { throw ConfigurationSecurityError.decryptionFailed }
        return EncryptedConfigurationFile(
            format: EncryptedConfigurationFile.currentFormat,
            version: EncryptedConfigurationFile.currentVersion,
            algorithm: EncryptedConfigurationFile.currentAlgorithm,
            kdf: kdf,
            salt: salt?.base64EncodedString(),
            payload: combined.base64EncodedString()
        )
    }

    private func decrypt(_ file: EncryptedConfigurationFile, using key: SymmetricKey) throws -> AppConfiguration {
        guard file.format == EncryptedConfigurationFile.currentFormat,
              file.version == EncryptedConfigurationFile.currentVersion,
              file.algorithm == EncryptedConfigurationFile.currentAlgorithm,
              let payload = Data(base64Encoded: file.payload)
        else { throw ConfigurationSecurityError.invalidFile }

        do {
            let box = try AES.GCM.SealedBox(combined: payload)
            let data = try AES.GCM.open(box, using: key)
            return try JSONDecoder().decode(AppConfiguration.self, from: data)
        } catch {
            throw ConfigurationSecurityError.decryptionFailed
        }
    }

    private func transferKey(passphrase: String, salt: Data) -> SymmetricKey {
        HKDF<SHA256>.deriveKey(
            inputKeyMaterial: SymmetricKey(data: Data(passphrase.utf8)),
            salt: salt,
            info: Data("MacDevIsland Config Transfer".utf8),
            outputByteCount: 32
        )
    }

    private func readEncryptedFile(from url: URL) throws -> EncryptedConfigurationFile {
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(EncryptedConfigurationFile.self, from: data)
    }

    private func writeEncryptedFile(_ file: EncryptedConfigurationFile, to url: URL) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(file)
        try data.write(to: url, options: .atomic)
    }
}
