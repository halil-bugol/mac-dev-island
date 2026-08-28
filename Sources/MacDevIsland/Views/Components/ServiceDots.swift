import SwiftUI

struct ServiceDots: View {
    let services: [LocalService]

    var body: some View {
        HStack(spacing: 5) {
            ForEach(services.prefix(4)) { service in
                Circle()
                    .fill(service.isRunning ? Color.green : Color.white.opacity(0.25))
                    .frame(width: 6, height: 6)
                    .help("\(service.name): \(service.port)")
            }
        }
    }
}
