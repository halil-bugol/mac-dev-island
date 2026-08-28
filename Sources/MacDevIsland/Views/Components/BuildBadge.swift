import SwiftUI

struct BuildBadge: View {
    let status: BuildStatus

    var body: some View {
        Label(status.rawValue, systemImage: status.icon)
            .font(.system(size: 12, weight: .semibold, design: .rounded))
            .foregroundStyle(status.color)
            .padding(.horizontal, 11)
            .padding(.vertical, 7)
            .background(.white.opacity(0.08), in: Capsule())
    }
}
