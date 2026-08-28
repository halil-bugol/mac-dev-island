import SwiftUI

struct GitHubNotificationRow: View {
    let notification: GitHubNotification

    var body: some View {
        Link(destination: notification.webURL ?? URL(string: "https://github.com/notifications")!) {
            HStack(spacing: 11) {
                Image(systemName: icon)
                    .foregroundStyle(.white)
                    .frame(width: 22)
                VStack(alignment: .leading, spacing: 3) {
                    Text(notification.subject.title)
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .lineLimit(1)
                    Text("\(notification.repository.fullName) · \(notification.reason)")
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.55))
                        .lineLimit(1)
                }
                Spacer()
                Text(notification.subject.type)
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white.opacity(0.44))
            }
            .padding(.horizontal, 12)
            .frame(height: 44)
            .background(.white.opacity(0.065), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var icon: String {
        switch notification.subject.type {
        case "PullRequest": "arrow.triangle.pull"
        case "Issue": "circle.dotted"
        case "Commit": "checkmark.seal"
        default: "bell"
        }
    }
}
