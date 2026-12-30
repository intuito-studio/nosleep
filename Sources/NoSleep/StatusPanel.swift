import AppKit
import Observation
import SwiftUI

/// The menu bar item and the panel it opens, built by hand rather than with
/// MenuBarExtra.
///
/// MenuBarExtra's window has a backdrop the window server draws, with a corner
/// of about 7 pt that the app cannot change. Around 18 pt glass tiles that
/// breaks the rule for nested corners (outer radius = inner radius + the gap
/// between them). This panel is clear, so the outer sheet `PanelView` draws is
/// the only shape there is.
@MainActor
final class StatusPanel: NSObject {
    private let controller: Controller
    private let mascots: MascotStore
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let panel = Panel()
    private let settings: SettingsWindow
    private let presence = PanelPresence()
    private var outsideClicks: Any?
    /// Where the panel's top edge sits, kept while its content grows or shrinks.
    private var top: CGFloat = 0
    /// Open from the click until the close starts. `panel.isVisible` stays
    /// true through the fade-out, so it can't answer the toggle.
    private var isOpen = false
    /// Bumped by every open and close, so a fade-out that finishes after the
    /// panel was opened again doesn't order it out.
    private var transition = 0

    init(controller: Controller, mascots: MascotStore, updater: Updater, lidEffect: LidEffect) {
        self.controller = controller
        self.mascots = mascots
        settings = SettingsWindow(controller: controller, mascots: mascots, lidEffect: lidEffect, updater: updater)
        super.init()
        panel.show(PresentedPanel(presence: presence, content: PanelView(controller: controller, mascot: { mascots.selected }, updater: updater) { [weak self] in
            self?.close()
            self?.settings.show()
        }))
        panel.onCancel = { [weak self] in self?.close() }
        item.button?.target = self
        item.button?.action = #selector(toggle)
        item.button?.imagePosition = .imageLeading
        NotificationCenter.default.addObserver(
            self, selector: #selector(panelResized), name: NSWindow.didResizeNotification, object: panel
        )
        followController()
    }

    @objc func toggle() {
        isOpen ? close() : open()
    }

    func open() {
        guard let button = item.button, let buttonWindow = button.window else { return }
        let anchor = buttonWindow.convertToScreen(button.convert(button.bounds, to: nil))
        let size = panel.contentViewController?.view.fittingSize ?? panel.frame.size
        let screen = buttonWindow.screen?.visibleFrame ?? NSScreen.main?.visibleFrame ?? .zero
        let x = min(max(anchor.midX - size.width / 2, screen.minX + 8), screen.maxX - size.width - 8)
        top = anchor.minY - 4
        isOpen = true
        transition += 1
        panel.setFrame(NSRect(x: x, y: top - size.height, width: size.width, height: size.height), display: true)
        NSApp.activate()
        // Control Center's way in: the sheet fades up while it settles down
        // from just under the menu bar. A reopen mid fade-out starts from
        // wherever the fade had got to.
        if !panel.isVisible { panel.alphaValue = 0 }
        panel.makeKeyAndOrderFront(nil)
        NSAnimationContext.runAnimationGroup { context in
            context.duration = Motion.inDuration
            context.timingFunction = CAMediaTimingFunction(name: .easeOut)
            panel.animator().alphaValue = 1
        }
        presence.show()
        // The window's shadow follows its content, so it was taken from the
        // sheet mid-settle; take it again once the sheet is at rest.
        let opening = transition
        DispatchQueue.main.asyncAfter(deadline: .now() + Motion.settle) { [weak self] in
            guard let self, self.transition == opening else { return }
            self.panel.invalidateShadow()
        }
        button.highlight(true)
        outsideClicks = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            MainActor.assumeIsolated {
                // The menu bar can report a click on our own item as outside;
                // closing here would let the item's action open the panel again.
                guard let self, !self.pointerIsOnItem else { return }
                self.close()
            }
        }
    }

    private var pointerIsOnItem: Bool {
        guard let button = item.button, let window = button.window else { return false }
        return window.convertToScreen(button.convert(button.bounds, to: nil)).contains(NSEvent.mouseLocation)
    }

    func close() {
        guard isOpen else { return }
        isOpen = false
        transition += 1
        let closing = transition
        item.button?.highlight(false)
        if let outsideClicks { NSEvent.removeMonitor(outsideClicks) }
        outsideClicks = nil
        presence.hide()
        NSAnimationContext.runAnimationGroup { context in
            context.duration = Motion.outDuration
            context.timingFunction = CAMediaTimingFunction(name: .easeIn)
            panel.animator().alphaValue = 0
        } completionHandler: { [weak self] in
            MainActor.assumeIsolated {
                guard let self, self.transition == closing else { return }
                self.panel.orderOut(nil)
                self.panel.alphaValue = 1
            }
        }
    }

    /// A problem line or the access row changes the panel's height; keep its
    /// top under the menu bar rather than its bottom where it was.
    @objc private func panelResized() {
        guard panel.isVisible, abs(panel.frame.maxY - top) > 0.5 else { return }
        panel.setFrameOrigin(NSPoint(x: panel.frame.minX, y: top - panel.frame.height))
        panel.invalidateShadow()
    }

    // MARK: - The item itself

    /// Redraws the item whenever something it shows changes.
    private func followController() {
        withObservationTracking {
            render()
        } onChange: { [weak self] in
            DispatchQueue.main.async { self?.followController() }
        }
    }

    private func render() {
        guard let button = item.button else { return }
        let awake = controller.isAwake
        button.image = MascotGlyph(mascot: mascots.selected, awake: awake).menuBarImage()
        if awake, let until = controller.until {
            let left = until.timeIntervalSince(controller.now)
            button.title = " " + Format.compact(left)
            button.setAccessibilityLabel("NoSleep: awake, \(Format.remaining(left)) left")
        } else {
            button.title = ""
            button.setAccessibilityLabel(awake ? "NoSleep: awake" : "NoSleep: normal sleep")
        }
    }

    /// Clear and borderless; the shadow follows the glass sheet's own shape.
    private final class Panel: NSPanel {
        init() {
            super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel],
                       backing: .buffered, defer: true)
            isOpaque = false
            backgroundColor = .clear
            hasShadow = true
            level = .popUpMenu
            collectionBehavior = [.canJoinAllSpaces, .transient, .ignoresCycle]
            isReleasedWhenClosed = false
            hidesOnDeactivate = false
        }

        func show(_ view: PresentedPanel) {
            // A controller, so the window follows the panel's size as it changes.
            let host = NSHostingController(rootView: view)
            host.sizingOptions = [.preferredContentSize]
            contentViewController = host
        }

        // Key, so Esc closes it and ⌘, and ⌘Q reach its buttons.
        override var canBecomeKey: Bool { true }

        /// Esc goes through the same close as a click, so the item's highlight
        /// and the outside-click monitor go with the panel.
        var onCancel: (() -> Void)?

        override func cancelOperation(_ sender: Any?) {
            if let onCancel { onCancel() } else { orderOut(nil) }
        }
    }

    #if DEBUG
    /// `NOSLEEP_PANEL_PROBE=<dir>` opens the real panel at launch, then the
    /// Settings window, and writes a capture of each there, glass and all:
    /// `panel.png` at rest, and `open-<ms>.png` and `close-<ms>.png` on the way
    /// in and out.
    func probe(to directory: URL) {
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let capture = { [panel] (name: String) in
            if let image = Snapshots.captureOwnWindow(panel) {
                try? NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])?
                    .write(to: directory.appendingPathComponent("\(name).png"))
            }
        }
        // The status item has no window of its own until the menu bar lays it out.
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { self.open() }
        for ms in [40, 100, 180, 300] {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1 + Double(ms) / 1000) { capture("open-\(ms)") }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { capture("panel") }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { self.close() }
        for ms in [50, 110] {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3 + Double(ms) / 1000) { capture("close-\(ms)") }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) { self.settings.show() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 6) {
            guard let window = NSApp.windows.first(where: { $0.title == "NoSleep Settings" }),
                  let image = Snapshots.captureOwnWindow(window) else { return }
            try? NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])?
                .write(to: directory.appendingPathComponent("settings.png"))
        }
    }
    #endif
}

// MARK: - Coming and going

private enum Motion {
    static let inDuration: TimeInterval = 0.22
    static let outDuration: TimeInterval = 0.16
    /// How long the opening spring takes to come to rest.
    static let settle: TimeInterval = 0.45
}

/// Whether the sheet is showing, kept apart from `PanelView` so the snapshots,
/// which draw `PanelView` alone, always draw it shown.
@MainActor @Observable
final class PanelPresence {
    private(set) var shown = false

    func show() {
        withAnimation(.spring(response: 0.38, dampingFraction: 0.78)) { shown = true }
    }

    func hide() {
        withAnimation(.easeIn(duration: 0.16)) { shown = false }
    }
}

/// The window fades the sheet in and out; this adds the settle. The sheet
/// grows from the top edge, under the menu bar item, from a little smaller
/// than its size. With Reduce Motion the fade is all there is.
struct PresentedPanel: View {
    let presence: PanelPresence
    let content: PanelView
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        content
            .scaleEffect(presence.shown || reduceMotion ? 1 : 0.94, anchor: .top)
    }
}
