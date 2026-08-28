import AppKit
import SwiftUI

@main
struct MacDevIslandApp {
    @MainActor
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        app.run()
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var state: IslandState?
    private var controller: IslandWindowController?
    private var controlCenterController: ControlCenterWindowController?
    private var statusItem: NSStatusItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let state = IslandState()
        self.state = state
        controller = IslandWindowController(state: state)
        controlCenterController = ControlCenterWindowController(state: state)
        controller?.show()
        buildStatusMenu()
    }

    private func buildStatusMenu() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.image = NSImage(systemSymbolName: "chevron.left.forwardslash.chevron.right", accessibilityDescription: "MacDevIsland")
        item.button?.imagePosition = .imageOnly

        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "MacDevIsland", action: nil, keyEquivalent: ""))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Open Control Center", action: #selector(openControlCenter), keyEquivalent: ","))
        menu.addItem(NSMenuItem(title: "Refresh", action: #selector(refresh), keyEquivalent: "r"))
        menu.addItem(NSMenuItem(title: "Toggle Expanded", action: #selector(toggleExpanded), keyEquivalent: "e"))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(quit), keyEquivalent: "q"))
        item.menu = menu
        statusItem = item
    }

    @objc @MainActor private func openControlCenter() {
        controlCenterController?.show()
    }

    @objc @MainActor private func refresh() {
        controller?.state.refreshNow()
    }

    @objc @MainActor private func toggleExpanded() {
        controller?.toggleExpanded()
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}
