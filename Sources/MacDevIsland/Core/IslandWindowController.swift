import AppKit
import Combine
import SwiftUI

@MainActor
final class IslandWindowController: NSObject {
    let state: IslandState

    private let window: NSPanel
    private var localMonitor: Any?
    private var cancellables: Set<AnyCancellable> = []

    init(state: IslandState) {
        self.state = state

        window = NSPanel(
            contentRect: NSRect(origin: .zero, size: IslandMetrics.windowSize(isExpanded: false, hasBanner: false)),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        super.init()

        let view = IslandRootView(state: state) { [weak self] expanded in
            self?.setExpanded(expanded)
        }

        window.contentView = NSHostingView(rootView: view)
        window.backgroundColor = .clear
        window.isOpaque = false
        window.hasShadow = false
        window.level = .statusBar
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        window.isMovableByWindowBackground = false
        window.hidesOnDeactivate = false
        window.ignoresMouseEvents = false

        state.$activeBanner
            .sink { [weak self] banner in
                self?.positionWindow(animated: true, hasBanner: banner != nil)
            }
            .store(in: &cancellables)
    }

    deinit {
        if let localMonitor {
            NSEvent.removeMonitor(localMonitor)
        }
    }

    func show() {
        positionWindow(animated: false)
        window.orderFrontRegardless()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screenChanged),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )

        localMonitor = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] event in
            Task { @MainActor in
                self?.collapseIfClickOutside(event)
            }
            return event
        }
    }

    func toggleExpanded() {
        setExpanded(!state.isExpanded)
    }

    func setExpanded(_ expanded: Bool) {
        guard state.isExpanded != expanded else { return }
        state.isExpanded = expanded
        positionWindow(animated: true)
    }

    @objc private func screenChanged() {
        positionWindow(animated: false)
    }

    private func collapseIfClickOutside(_ event: NSEvent) {
        guard state.isExpanded else { return }
        let point = window.convertPoint(fromScreen: NSEvent.mouseLocation)
        if !window.contentView!.bounds.contains(point) {
            setExpanded(false)
        }
    }

    private func positionWindow(animated: Bool, hasBanner: Bool? = nil) {
        guard let screen = NSScreen.main else { return }

        let showingBanner = hasBanner ?? (state.activeBanner != nil)
        let frame = IslandMetrics.windowFrame(
            in: screen.frame,
            isExpanded: state.isExpanded,
            hasBanner: showingBanner
        )

        if animated {
            NSAnimationContext.runAnimationGroup { context in
                context.duration = showingBanner ? 0.32 : 0.24
                context.timingFunction = CAMediaTimingFunction(controlPoints: 0.18, 0.9, 0.22, 1)
                window.animator().setFrame(frame, display: true)
            }
        } else {
            window.setFrame(frame, display: true)
        }
    }
}

enum IslandMetrics {
    static let compact = CGSize(width: 214, height: 38)
    static let notification = CGSize(width: 520, height: 78)
    static let expanded = CGSize(width: 680, height: 408)
    static let topInset: CGFloat = 8

    static func visualSize(isExpanded: Bool, hasBanner: Bool) -> CGSize {
        if isExpanded { return expanded }
        if hasBanner { return notification }
        return compact
    }

    static func windowSize(isExpanded: Bool, hasBanner: Bool) -> CGSize {
        let visual = visualSize(isExpanded: isExpanded, hasBanner: hasBanner)
        return CGSize(width: expanded.width, height: visual.height)
    }

    static func windowFrame(in screenFrame: CGRect, isExpanded: Bool, hasBanner: Bool) -> CGRect {
        let size = windowSize(isExpanded: isExpanded, hasBanner: hasBanner)
        return CGRect(
            x: screenFrame.midX - size.width / 2,
            y: screenFrame.maxY - size.height - topInset,
            width: size.width,
            height: size.height
        )
    }
}
