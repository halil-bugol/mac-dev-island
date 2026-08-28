import SwiftUI

enum BuildStatus: String {
    case idle = "Idle"
    case running = "Building"
    case success = "Passing"
    case failed = "Failed"

    var color: Color {
        switch self {
        case .idle: .secondary
        case .running: .yellow
        case .success: .green
        case .failed: .red
        }
    }

    var icon: String {
        switch self {
        case .idle: "hammer"
        case .running: "arrow.triangle.2.circlepath"
        case .success: "checkmark.seal.fill"
        case .failed: "xmark.octagon.fill"
        }
    }
}
