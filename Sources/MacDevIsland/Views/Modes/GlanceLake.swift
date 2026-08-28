import SwiftUI

struct GlanceLake: View {
    @ObservedObject var state: IslandState

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                BigSignalCard(title: "Branch", value: state.gitBranch, detail: state.gitStatus, icon: "point.3.connected.trianglepath.dotted", tint: .cyan)
                BigSignalCard(title: "Build", value: state.buildStatus.rawValue, detail: "swift build ready", icon: state.buildStatus.icon, tint: state.buildStatus.color)
            }

            HStack(spacing: 12) {
                MetricTile(title: "CPU", value: "\(Int(state.cpuLoad * 100))%", icon: "cpu", tint: .orange)
                MetricTile(title: "Memory", value: "\(Int(state.memoryUsed * 100))%", icon: "memorychip", tint: .mint)
                MetricTile(title: "Services", value: "\(state.localServices.filter(\.isRunning).count)/\(state.localServices.count)", icon: "network", tint: .green)
            }
        }
    }
}
