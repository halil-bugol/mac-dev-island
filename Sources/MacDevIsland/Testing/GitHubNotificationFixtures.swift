import Foundation

enum GitHubNotificationFixtures {
    static let sampleUnread: [GitHubNotification] = [
        GitHubNotification(
            id: "demo-pr-review",
            repository: .init(fullName: "macdevisland/mac-dev-island"),
            subject: .init(
                title: "Review requested: Add plugin permission manifest",
                type: "PullRequest",
                url: "https://api.github.com/repos/macdevisland/mac-dev-island/pulls/42"
            ),
            reason: "review_requested",
            unread: true,
            updatedAt: Date()
        ),
        GitHubNotification(
            id: "demo-issue-mention",
            repository: .init(fullName: "macdevisland/mac-dev-island"),
            subject: .init(
                title: "GitHub auth code should stay visible in Control Center",
                type: "Issue",
                url: "https://api.github.com/repos/macdevisland/mac-dev-island/issues/18"
            ),
            reason: "mention",
            unread: true,
            updatedAt: Date().addingTimeInterval(-320)
        ),
        GitHubNotification(
            id: "demo-ci-failed",
            repository: .init(fullName: "macdevisland/plugin-sdk"),
            subject: .init(
                title: "CI failed on main after settings refactor",
                type: "Commit",
                url: "https://api.github.com/repos/macdevisland/plugin-sdk/commits/abc123"
            ),
            reason: "ci_activity",
            unread: true,
            updatedAt: Date().addingTimeInterval(-920)
        )
    ]
}
