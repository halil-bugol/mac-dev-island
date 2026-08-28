import SwiftUI

struct GitHubLake: View {
    @ObservedObject var state: IslandState

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                SectionTitle("GitHub Notifications")
                Spacer()
                Text(state.githubAuthState.label)
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.58))
            }

            content
        }
    }

    @ViewBuilder
    private var content: some View {
        switch state.githubAuthState {
        case .missingClientID:
            EmptyState(icon: "exclamationmark.triangle", text: "GitHub OAuth app is not configured")
        case .signedOut:
            EmptyState(icon: "person.crop.circle.badge.plus", text: "Connect GitHub from Control Center")
        case .waitingForBrowser:
            EmptyState(icon: "safari", text: "Finish GitHub authorization in Control Center")
        case .polling:
            EmptyState(icon: "arrow.triangle.2.circlepath", text: "Waiting for GitHub authorization")
        case .signedIn:
            signedInContent
        case .failed(let message):
            EmptyState(icon: "exclamationmark.triangle", text: message)
        }
    }

    @ViewBuilder
    private var signedInContent: some View {
        if state.githubState == .loading {
            EmptyState(icon: "arrow.triangle.2.circlepath", text: "Loading notifications")
        } else if case .failed(let message) = state.githubState {
            EmptyState(icon: "exclamationmark.triangle", text: message)
        } else if state.githubNotifications.isEmpty {
            EmptyState(icon: "bell.slash", text: "No unread notifications")
        } else {
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(state.githubNotifications) { notification in
                        GitHubNotificationRow(notification: notification)
                    }
                }
            }
        }
    }
}
