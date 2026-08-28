import Foundation

struct MDIPlugin: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let icon: String
    let mode: MDIMode?
    let defaultEnabled: Bool

    static let builtIns = [
        MDIPlugin(id: "github", title: "GitHub", subtitle: "Unread notifications, PRs, issues, and review flow", icon: "bell.badge", mode: .github, defaultEnabled: true),
        MDIPlugin(id: "build", title: "Build", subtitle: "Project build checks and quick Git commands", icon: "hammer", mode: .build, defaultEnabled: true),
        MDIPlugin(id: "services", title: "Local Services", subtitle: "Track localhost ports for web, API, database, and Vite", icon: "network", mode: .services, defaultEnabled: true),
        MDIPlugin(id: "drop", title: "Drop Actions", subtitle: "Drop files into the island for developer actions", icon: "tray.and.arrow.down", mode: .drop, defaultEnabled: true),
        MDIPlugin(id: "timer", title: "Focus Timer", subtitle: "A small coding sprint timer inside the island", icon: "timer", mode: .timer, defaultEnabled: true)
    ]
}
