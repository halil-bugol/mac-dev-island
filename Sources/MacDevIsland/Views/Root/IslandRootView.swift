import SwiftUI

struct IslandRootView: View {
    @ObservedObject var state: IslandState
    @State private var collapseTask: Task<Void, Never>?
    let expansionChanged: (Bool) -> Void

    var body: some View {
        let hasBanner = state.activeBanner != nil
        let visualSize = IslandMetrics.visualSize(isExpanded: state.isExpanded, hasBanner: hasBanner)
        let windowSize = IslandMetrics.windowSize(isExpanded: state.isExpanded, hasBanner: hasBanner)

        ZStack(alignment: .top) {
            ZStack(alignment: .top) {
                LiquidLakeBackground(isExpanded: state.isExpanded, hasBanner: hasBanner)

                if state.isExpanded {
                    ExpandedLakeView(state: state)
                        .transition(.opacity.combined(with: .scale(scale: 0.97, anchor: .top)))
                } else if let banner = state.activeBanner {
                    IslandBannerView(banner: banner)
                        .transition(
                            .asymmetric(
                                insertion: .opacity.combined(with: .scale(scale: 0.72, anchor: .top)),
                                removal: .opacity.combined(with: .scale(scale: 0.86, anchor: .top))
                            )
                        )
                } else {
                    MiniLakeView(state: state)
                        .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .top)))
                }
            }
            .frame(width: visualSize.width, height: visualSize.height, alignment: .top)
            .animation(.spring(response: 0.34, dampingFraction: 0.72), value: visualSize)
        }
        .frame(
            width: windowSize.width,
            height: windowSize.height,
            alignment: .top
        )
        .foregroundStyle(.white)
        .animation(.spring(response: 0.34, dampingFraction: 0.86), value: state.isExpanded)
        .animation(.spring(response: 0.34, dampingFraction: 0.72), value: hasBanner)
        .animation(.spring(response: 0.24, dampingFraction: 0.88), value: state.activeBanner?.id)
        .animation(.spring(response: 0.24, dampingFraction: 0.9), value: state.selectedMode)
        .onHover { hover in
            collapseTask?.cancel()

            if hover {
                expansionChanged(true)
            } else {
                collapseTask = Task {
                    try? await Task.sleep(nanoseconds: 200_000_000)
                    guard !Task.isCancelled else { return }
                    await MainActor.run {
                        expansionChanged(false)
                    }
                }
            }
        }
        .onTapGesture {
            expansionChanged(!state.isExpanded)
        }
    }
}
