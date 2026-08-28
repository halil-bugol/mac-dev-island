import AppKit
import SwiftUI

@MainActor
final class ControlCenterWindowController: NSObject {
    private let window: NSWindow

    init(state: IslandState) {
        window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 760, height: 520),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )

        super.init()

        window.title = "MacDevIsland"
        window.center()
        window.minSize = NSSize(width: 680, height: 460)
        window.contentView = NSHostingView(rootView: ControlCenterView(state: state))
    }

    func show() {
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
