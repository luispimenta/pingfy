import AppKit
import ServiceManagement

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSPopoverDelegate {
    private let defaults = UserDefaults.standard
    private let monitor = PingMonitor()
    private let hover = ResultPanel()
    private let configuration = NSPopover()
    private let settings = SettingsViewController()
    private let loginService = SMAppService.mainApp

    private var statusItem: NSStatusItem?
    private var hoverTimer: Timer?
    private var hoverStartedAt: TimeInterval?
    private var lastResult = "Clique para configurar um destino."

    func applicationDidFinishLaunching(_ notification: Notification) {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem = item
        guard let button = item.button else { return }
        let mark = NSImage(size: NSSize(width: 20, height: 20), flipped: false) { bounds in
            guard let context = NSGraphicsContext.current?.cgContext else { return false }
            PingfyMark.draw(in: bounds, context: context, color: CGColor(gray: 0, alpha: 1))
            return true
        }
        mark.isTemplate = true
        button.image = mark
        button.setAccessibilityLabel("Pingfy")
        button.setAccessibilityHelp(lastResult)
        button.target = self
        button.action = #selector(toggleConfiguration)
        // The system menu bar can skip tracking-area events for inactive apps.
        let timer = Timer(timeInterval: 0.1, target: self, selector: #selector(checkHover),
                          userInfo: nil, repeats: true)
        timer.tolerance = 0.025
        RunLoop.main.add(timer, forMode: .common)
        hoverTimer = timer

        configuration.contentViewController = settings
        configuration.behavior = .transient
        configuration.delegate = self
        settings.onSubmit = { [weak self] input in self?.submit(input) }
        settings.onToggleLogin = { [weak self] enabled in self?.toggleLogin(enabled) }
        settings.onOpenLoginSettings = { SMAppService.openSystemSettingsLoginItems() }

        monitor.onUpdate = { [weak self] result in self?.showResult(result) }
        if let saved = defaults.string(forKey: "lastTarget"), let target = PingTarget(saved) {
            monitor.start(target)
        }
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        if configuration.isShown {
            refreshLoginStatus()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        hoverTimer?.invalidate()
        monitor.stop()
    }

    @objc private func toggleConfiguration() {
        hideResult()
        if configuration.isShown {
            configuration.performClose(nil)
            return
        }

        guard let button = statusItem?.button else { return }
        settings.prepare(target: defaults.string(forKey: "lastTarget") ?? "")
        refreshLoginStatus()
        NSApp.activate(ignoringOtherApps: true)
        configuration.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
    }

    func popoverDidShow(_ notification: Notification) {
        settings.focusTarget()
    }

    @objc private func checkHover(_ timer: Timer) {
        guard let anchor = hoveredButtonFrame else {
            hideResult()
            return
        }
        guard !hover.isVisible else { return }
        let now = ProcessInfo.processInfo.systemUptime
        if let hoverStartedAt {
            if now - hoverStartedAt >= 0.3 {
                hover.show(lastResult, below: anchor)
            }
        } else {
            hoverStartedAt = now
        }
    }

    private var hoveredButtonFrame: NSRect? {
        guard !configuration.isShown, let item = statusItem, item.isVisible,
              let button = item.button, let window = button.window else { return nil }
        let boundsInWindow = button.convert(button.bounds, to: nil)
        guard boundsInWindow.contains(window.mouseLocationOutsideOfEventStream) else { return nil }
        return window.convertToScreen(boundsInWindow)
    }

    private func showResult(_ result: String) {
        lastResult = result
        statusItem?.button?.setAccessibilityHelp(result)
        if hover.isVisible, let anchor = hoveredButtonFrame {
            hover.show(lastResult, below: anchor)
        }
    }

    private func hideResult() {
        hoverStartedAt = nil
        if hover.isVisible {
            hover.orderOut(nil)
        }
    }

    private func submit(_ input: String) {
        guard let target = PingTarget(input) else {
            settings.showTargetError()
            return
        }
        if defaults.string(forKey: "lastTarget") != target.address {
            defaults.set(target.address, forKey: "lastTarget")
        }
        monitor.start(target)
        configuration.performClose(nil)
    }

    private func toggleLogin(_ enabled: Bool) {
        do {
            if enabled {
                try loginService.register()
            } else {
                try loginService.unregister()
            }
            refreshLoginStatus()
        } catch {
            refreshLoginStatus()
            settings.showLoginError(error.localizedDescription)
        }
    }

    private func refreshLoginStatus() {
        settings.updateLoginStatus(loginService.status)
    }
}
