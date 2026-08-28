import XCTest
@testable import MacDevIsland

final class GitHubNotificationTests: XCTestCase {
    func testPullRequestAPIURLConvertsToWebURL() throws {
        let notification = GitHubNotificationFixtures.sampleUnread[0]
        XCTAssertEqual(notification.webURL?.absoluteString, "https://github.com/macdevisland/mac-dev-island/pull/42")
    }

    func testIssueAPIURLConvertsToWebURL() throws {
        let notification = GitHubNotificationFixtures.sampleUnread[1]
        XCTAssertEqual(notification.webURL?.absoluteString, "https://github.com/macdevisland/mac-dev-island/issues/18")
    }
}
