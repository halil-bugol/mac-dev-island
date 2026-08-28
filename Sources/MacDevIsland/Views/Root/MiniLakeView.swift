import SwiftUI

struct MiniLakeView: View {
    @ObservedObject var state: IslandState

    var body: some View {
        HStack(spacing: 9) {
            Image(systemName: state.selectedMode.icon)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 22, height: 22)
                .background(.white.opacity(0.12), in: Circle())

            VStack(alignment: .leading, spacing: 0) {
                Text("MacDevIsland")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .lineLimit(1)
                Text(miniStatus)
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.62))
                    .lineLimit(1)
            }

            Spacer(minLength: 4)
            ServiceDots(services: state.localServices)
        }
        .padding(.horizontal, 13)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var miniStatus: String {
        switch state.selectedMode {
        case .glance:
            return state.gitBranch
        case .build:
            return state.buildStatus.rawValue
        case .services:
            return "\(state.localServices.filter(\.isRunning).count) online"
        case .github:
            return "\(state.githubNotifications.count) unread"
        case .drop:
            return state.droppedItems.first.map { URL(fileURLWithPath: $0).lastPathComponent } ?? "Drop files"
        case .timer:
            return format(seconds: state.focusSeconds)
        }
    }
}
