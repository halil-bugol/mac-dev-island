import Foundation

struct IslandBanner: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let subtitle: String
    let icon: String

    init(notification: GitHubNotification) {
        title = notification.subject.title
        subtitle = notification.repository.fullName

        switch notification.subject.type {
        case "PullRequest":
            icon = "arrow.triangle.pull"
        case "Issue":
            icon = "circle.dotted"
        case "Commit":
            icon = "checkmark.seal"
        default:
            icon = "bell"
        }
    }
}
