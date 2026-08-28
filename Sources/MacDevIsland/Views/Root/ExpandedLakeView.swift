import SwiftUI

struct ExpandedLakeView: View {
    @ObservedObject var state: IslandState

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                LakeIdentity()
                Spacer()
                Button {
                    state.refreshNow()
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .buttonStyle(LakeIconButtonStyle())
                .help("Refresh")
            }

            LakeModePicker(state: state)

            ZStack {
                switch state.selectedMode {
                case .glance:
                    GlanceLake(state: state)
                case .build:
                    BuildLake(state: state)
                case .services:
                    ServicesLake(state: state)
                case .github:
                    GitHubLake(state: state)
                case .drop:
                    DropLake(state: state)
                case .timer:
                    TimerLake(state: state)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(18)
    }
}
