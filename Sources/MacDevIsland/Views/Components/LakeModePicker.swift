import SwiftUI

struct LakeModePicker: View {
    @ObservedObject var state: IslandState

    var body: some View {
        HStack(spacing: 8) {
            Text("Select MDI")
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.52))
                .frame(width: 78, alignment: .leading)

            ForEach(visibleModes) { mode in
                Button {
                    state.selectMode(mode)
                } label: {
                    Image(systemName: mode.icon)
                        .font(.system(size: 13, weight: .bold))
                        .frame(width: 38, height: 30)
                        .foregroundStyle(state.selectedMode == mode ? .black : .white.opacity(0.74))
                        .background(modeBackground(mode), in: Capsule())
                }
                .buttonStyle(.plain)
                .help(mode.rawValue)
            }

            Spacer()
            BuildBadge(status: state.buildStatus)
        }
        .padding(.horizontal, 11)
        .frame(height: 42)
        .background(.white.opacity(0.06), in: Capsule())
        .overlay {
            Capsule().strokeBorder(.white.opacity(0.09), lineWidth: 1)
        }
    }

    private var visibleModes: [MDIMode] {
        MDIMode.allCases.filter(state.isPluginEnabled)
    }

    func modeBackground(_ mode: MDIMode) -> some ShapeStyle {
        state.selectedMode == mode ? AnyShapeStyle(.white) : AnyShapeStyle(.white.opacity(0.07))
    }
}
