import XCTest
@testable import MacDevIsland

final class IslandBannerTests: XCTestCase {
    func testBannerUsesNotificationTitleAndRepository() {
        let notification = GitHubNotificationFixtures.sampleUnread[0]

        let banner = IslandBanner(notification: notification)

        XCTAssertEqual(banner.title, notification.subject.title)
        XCTAssertEqual(banner.subtitle, notification.repository.fullName)
        XCTAssertEqual(banner.icon, "arrow.triangle.pull")
    }

    func testNewestUnreadNotificationIgnoresExistingItems() {
        let existing = [GitHubNotificationFixtures.sampleUnread[0]]
        let current = GitHubNotificationFixtures.sampleUnread

        let notification = IslandState.newestUnreadNotification(previous: existing, current: current)

        XCTAssertEqual(notification?.id, GitHubNotificationFixtures.sampleUnread[1].id)
    }

    func testNewestUnreadNotificationReturnsNilWithoutNewUnreadItems() {
        let current = GitHubNotificationFixtures.sampleUnread

        let notification = IslandState.newestUnreadNotification(previous: current, current: current)

        XCTAssertNil(notification)
    }
}
