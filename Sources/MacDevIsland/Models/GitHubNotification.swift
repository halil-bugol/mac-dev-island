import Foundation

struct GitHubNotification: Identifiable, Decodable {
    let id: String
    let repository: Repository
    let subject: Subject
    let reason: String
    let unread: Bool
    let updatedAt: Date

    init(id: String, repository: Repository, subject: Subject, reason: String, unread: Bool, updatedAt: Date) {
        self.id = id
        self.repository = repository
        self.subject = subject
        self.reason = reason
        self.unread = unread
        self.updatedAt = updatedAt
    }

    struct Repository: Decodable {
        let fullName: String

        init(fullName: String) {
            self.fullName = fullName
        }

        enum CodingKeys: String, CodingKey {
            case fullName = "full_name"
        }
    }

    struct Subject: Decodable {
        let title: String
        let type: String
        let url: String?

        init(title: String, type: String, url: String?) {
            self.title = title
            self.type = type
            self.url = url
        }
    }

    enum CodingKeys: String, CodingKey {
        case id
        case repository
        case subject
        case reason
        case unread
        case updatedAt = "updated_at"
    }

    var webURL: URL? {
        guard let apiURL = subject.url else { return nil }
        let web = apiURL
            .replacingOccurrences(of: "https://api.github.com/repos/", with: "https://github.com/")
            .replacingOccurrences(of: "/pulls/", with: "/pull/")
        return URL(string: web)
    }
}

enum GitHubNotificationState: Equatable {
    case missingToken
    case loading
    case loaded
    case failed(String)

    var label: String {
        switch self {
        case .missingToken: "Token needed"
        case .loading: "Loading"
        case .loaded: "Connected"
        case .failed: "Failed"
        }
    }
}
