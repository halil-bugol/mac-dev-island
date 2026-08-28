import SwiftUI

struct ServicePanel: View {
    let service: LocalService

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(service.isRunning ? Color.green : Color.white.opacity(0.24))
                .frame(width: 10, height: 10)
            VStack(alignment: .leading, spacing: 3) {
                Text(service.name)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                Text("localhost:\(service.port)")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.55))
            }
            Spacer()
            Text(service.isRunning ? "On" : "Off")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(service.isRunning ? .green : .white.opacity(0.42))
        }
        .padding(.horizontal, 13)
        .frame(height: 66)
        .background(.white.opacity(0.065), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
