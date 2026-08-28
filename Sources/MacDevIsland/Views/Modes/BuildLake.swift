import SwiftUI

struct BuildLake: View {
    @ObservedObject var state: IslandState

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 12) {
                BigSignalCard(title: "Build Status", value: state.buildStatus.rawValue, detail: "Current project check", icon: state.buildStatus.icon, tint: state.buildStatus.color)
                ActionButton(icon: "hammer", title: "Run build check", subtitle: "swift build") {
                    state.runBuildCheck()
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                SectionTitle("Quick Git")
                ActionButton(icon: "doc.text.magnifyingglass", title: "Changed files", subtitle: "git status --short") {
                    Shell.openTerminal(command: "git status --short")
                }
                ActionButton(icon: "arrow.triangle.branch", title: "Recent commits", subtitle: "git log --oneline -5") {
                    Shell.openTerminal(command: "git log --oneline -5")
                }
                ActionButton(icon: "terminal", title: "Project terminal", subtitle: FileManager.default.currentDirectoryPath) {
                    Shell.openTerminal()
                }
            }
        }
    }
}
