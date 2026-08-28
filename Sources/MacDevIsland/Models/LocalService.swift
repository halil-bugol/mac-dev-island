import Foundation

struct LocalService: Identifiable {
    let id: UUID
    let name: String
    let port: Int
    var isRunning: Bool

    init(configuration: LocalServiceConfiguration, isRunning: Bool = false) {
        id = configuration.id
        name = configuration.name
        port = configuration.port
        self.isRunning = isRunning
    }
}
