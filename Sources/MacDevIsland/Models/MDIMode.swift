enum MDIMode: String, CaseIterable, Identifiable {
    case glance = "Glance"
    case build = "Build"
    case services = "Services"
    case github = "GitHub"
    case drop = "Drop"
    case timer = "Timer"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .glance: "sparkles"
        case .build: "hammer"
        case .services: "network"
        case .github: "bell.badge"
        case .drop: "tray.and.arrow.down"
        case .timer: "timer"
        }
    }
}
