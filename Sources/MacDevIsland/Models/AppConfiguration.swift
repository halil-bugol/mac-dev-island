import Foundation

struct AppConfiguration: Codable, Equatable {
    var version = 1
    var plugins = PluginConfiguration()
    var github = GitHubConfiguration()
    var localServices = LocalServiceConfiguration.defaults

    static let `default` = AppConfiguration()
}

struct PluginConfiguration: Codable, Equatable {
    var github = true
    var build = true
    var services = true
    var drop = true
    var timer = true

    func isEnabled(_ mode: MDIMode) -> Bool {
        switch mode {
        case .glance: true
        case .github: github
        case .build: build
        case .services: services
        case .drop: drop
        case .timer: timer
        }
    }

    mutating func setEnabled(_ enabled: Bool, for mode: MDIMode) {
        switch mode {
        case .glance: break
        case .github: github = enabled
        case .build: build = enabled
        case .services: services = enabled
        case .drop: drop = enabled
        case .timer: timer = enabled
        }
    }
}

struct GitHubConfiguration: Codable, Equatable {
    var customOAuthClientID = ""
}

struct LocalServiceConfiguration: Codable, Equatable, Identifiable {
    var id = UUID()
    var name: String
    var port: Int

    static let defaults = [
        LocalServiceConfiguration(name: "Web", port: 3000),
        LocalServiceConfiguration(name: "API", port: 8080),
        LocalServiceConfiguration(name: "Vite", port: 5173),
        LocalServiceConfiguration(name: "DB", port: 5432)
    ]
}
