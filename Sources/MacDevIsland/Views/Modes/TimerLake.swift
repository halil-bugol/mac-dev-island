import SwiftUI

struct TimerLake: View {
    @ObservedObject var state: IslandState

    var body: some View {
        HStack(spacing: 12) {
            VStack(spacing: 8) {
                Text(format(seconds: state.focusSeconds))
                    .font(.system(size: 46, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                Text(state.timerRunning ? "Focus running" : "Ready for a sprint")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.62))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 22, style: .continuous))

            VStack(spacing: 10) {
                ActionButton(icon: state.timerRunning ? "pause.fill" : "play.fill", title: state.timerRunning ? "Pause timer" : "Start focus", subtitle: "25 minute sprint") {
                    state.toggleFocusTimer()
                }
                ActionButton(icon: "arrow.counterclockwise", title: "Reset timer", subtitle: "Back to 25:00") {
                    state.resetFocusTimer()
                }
            }
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
    }
}
