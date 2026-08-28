import XCTest
@testable import MacDevIsland

final class ConfigurationStoreTests: XCTestCase {
    func testExportImportEncryptedConfigurationWithPassphrase() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let exportURL = directory.appendingPathComponent("config.mdi-config")
        let store = ConfigurationStore()

        var config = AppConfiguration.default
        config.plugins.github = false
        config.github.customOAuthClientID = "test-client-id"

        try store.export(config, to: exportURL, passphrase: "correct horse battery staple")
        let raw = try String(contentsOf: exportURL)

        XCTAssertFalse(raw.contains("test-client-id"))
        XCTAssertFalse(raw.contains("github"))

        let imported = try store.import(from: exportURL, passphrase: "correct horse battery staple")
        XCTAssertEqual(imported.github.customOAuthClientID, "test-client-id")
        XCTAssertFalse(imported.plugins.github)
    }
}
