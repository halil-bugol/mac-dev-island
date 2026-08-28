import XCTest
@testable import MacDevIsland

final class IslandMetricsTests: XCTestCase {
    func testWindowCenterDoesNotMoveBetweenCompactAndNotification() {
        let screen = CGRect(x: 0, y: 0, width: 1512, height: 982)

        let compact = IslandMetrics.windowFrame(in: screen, isExpanded: false, hasBanner: false)
        let notification = IslandMetrics.windowFrame(in: screen, isExpanded: false, hasBanner: true)

        XCTAssertEqual(compact.midX, notification.midX)
        XCTAssertEqual(compact.width, IslandMetrics.expanded.width)
        XCTAssertEqual(notification.width, IslandMetrics.expanded.width)
    }

    func testVisualIslandGrowsInsideStableWindow() {
        let compact = IslandMetrics.visualSize(isExpanded: false, hasBanner: false)
        let notification = IslandMetrics.visualSize(isExpanded: false, hasBanner: true)
        let expanded = IslandMetrics.visualSize(isExpanded: true, hasBanner: false)

        XCTAssertGreaterThan(notification.width, compact.width)
        XCTAssertGreaterThan(notification.height, compact.height)
        XCTAssertEqual(expanded, IslandMetrics.expanded)
    }
}
