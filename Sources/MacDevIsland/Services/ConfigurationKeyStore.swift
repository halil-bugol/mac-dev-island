import CryptoKit
import Foundation
import Security

struct ConfigurationKeyStore {
    private let service = "com.macdevisland.mdi.config"
    private let account = "local-encryption-key"

    func localKey() throws -> SymmetricKey {
        if let data = readKeyData() {
            return SymmetricKey(data: data)
        }

        let key = SymmetricKey(size: .bits256)
        try saveKeyData(key.withUnsafeBytes { Data($0) })
        return key
    }

    private func readKeyData() -> Data? {
        var query = baseQuery()
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        guard status == errSecSuccess else { return nil }
        return item as? Data
    }

    private func saveKeyData(_ data: Data) throws {
        var query = baseQuery()
        query[kSecValueData as String] = data
        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else { throw KeychainError.status(status) }
    }

    private func baseQuery() -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
    }
}
