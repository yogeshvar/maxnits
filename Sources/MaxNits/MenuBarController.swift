import AppKit

/// The sun icon in the menu bar: boost toggle, a level slider with a live
/// percentage, Battery Guard, Launch at Login and the usual app items.
@MainActor
final class MenuBarController: NSObject, NSMenuDelegate {
    static let website = URL(string: "https://maxnits.vercel.app")!
    static let repo = URL(string: "https://github.com/yogeshvar/maxnits")!

    private let state: BoostState
    private var statusItem: NSStatusItem?
    private let menu = NSMenu()

    private let statusLine = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    private let guardLine = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    private let toggleItem = NSMenuItem(title: "Boost Brightness", action: #selector(toggleBoost), keyEquivalent: "b")
    private let guardItem = NSMenuItem(title: "Battery Guard", action: nil, keyEquivalent: "")
    private let loginItem = NSMenuItem(title: "Launch at Login", action: #selector(toggleLogin), keyEquivalent: "")
    private let hudItem = NSMenuItem(title: "Show Brightness HUD", action: #selector(toggleHUD), keyEquivalent: "")
    private let hideItem = NSMenuItem(title: "Hide Menu Bar Icon", action: #selector(hideIcon), keyEquivalent: "")
    private var slider: NSSlider!
    private var sliderLabel: NSTextField!

    init(state: BoostState) {
        self.state = state
        super.init()
        buildMenu()
        updateVisibility()
    }

    /// Re-reads the state; called whenever BoostState changes.
    func refresh() {
        updateVisibility()
        updateIcon()
        if menu.highlightedItem != nil || slider?.window?.isVisible == true {
            syncMenu()
        }
    }

    // MARK: - Building

    private func buildMenu() {
        menu.delegate = self
        menu.autoenablesItems = false

        statusLine.isEnabled = false
        guardLine.isEnabled = false
        menu.addItem(statusLine)
        menu.addItem(guardLine)
        menu.addItem(.separator())

        toggleItem.target = self
        menu.addItem(toggleItem)
        menu.addItem(sliderItem())
        menu.addItem(.separator())

        guardItem.submenu = guardMenu()
        menu.addItem(guardItem)
        loginItem.target = self
        menu.addItem(loginItem)
        hudItem.target = self
        menu.addItem(hudItem)
        hideItem.target = self
        hideItem.toolTip = "Bring it back with `maxnits icon show` or by opening MaxNits again."
        menu.addItem(hideItem)
        menu.addItem(.separator())

        menu.addItem(link("MaxNits Website", #selector(openWebsite)))
        menu.addItem(link("About MaxNits", #selector(about)))
        menu.addItem(.separator())
        let quit = NSMenuItem(title: "Quit MaxNits", action: #selector(quit), keyEquivalent: "q")
        quit.target = self
        menu.addItem(quit)
    }

    private func link(_ title: String, _ action: Selector) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
        item.target = self
        return item
    }

    private func sliderItem() -> NSMenuItem {
        let container = NSView(frame: NSRect(x: 0, y: 0, width: 250, height: 30))
        slider = NSSlider(value: state.level, minValue: 0, maxValue: 1, target: self, action: #selector(sliderMoved(_:)))
        slider.frame = NSRect(x: 18, y: 4, width: 170, height: 22)
        slider.isContinuous = true
        sliderLabel = NSTextField(labelWithString: "")
        sliderLabel.frame = NSRect(x: 194, y: 6, width: 46, height: 18)
        sliderLabel.alignment = .right
        sliderLabel.font = .monospacedDigitSystemFont(ofSize: 12, weight: .medium)
        sliderLabel.textColor = .secondaryLabelColor
        container.addSubview(slider)
        container.addSubview(sliderLabel)
        let item = NSMenuItem()
        item.view = container
        return item
    }

    private func guardMenu() -> NSMenu {
        let m = NSMenu()
        m.autoenablesItems = false
        let on = NSMenuItem(title: "Use Battery Guard", action: #selector(toggleGuard), keyEquivalent: "")
        on.target = self
        on.tag = 1
        m.addItem(on)
        let note = NSMenuItem(title: "Limits the boost on battery and pauses it when the battery runs low or in Low Power Mode.", action: nil, keyEquivalent: "")
        note.isEnabled = false
        note.attributedTitle = NSAttributedString(string: "Limits the boost on battery, pauses it when\nthe battery is low or in Low Power Mode.",
                                                  attributes: [.font: NSFont.systemFont(ofSize: 11), .foregroundColor: NSColor.secondaryLabelColor])
        m.addItem(note)
        m.addItem(.separator())
        m.addItem(header("Most boost on battery"))
        for pct in [25, 50, 75, 100] {
            let item = NSMenuItem(title: pct == 100 ? "No limit" : "\(pct)%", action: #selector(setCap(_:)), keyEquivalent: "")
            item.target = self
            item.tag = 100 + pct
            item.indentationLevel = 1
            m.addItem(item)
        }
        m.addItem(header("Pause below"))
        for pct in [10, 20, 30] {
            let item = NSMenuItem(title: "\(pct)% battery", action: #selector(setLow(_:)), keyEquivalent: "")
            item.target = self
            item.tag = 200 + pct
            item.indentationLevel = 1
            m.addItem(item)
        }
        return m
    }

    private func header(_ title: String) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        item.isEnabled = false
        return item
    }

    // MARK: - Updating

    private func updateVisibility() {
        if state.hideMenuBarIcon {
            if let item = statusItem {
                NSStatusBar.system.removeStatusItem(item)
                statusItem = nil
            }
        } else if statusItem == nil {
            let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
            item.menu = menu
            statusItem = item
        }
        updateIcon()
    }

    private func updateIcon() {
        guard let button = statusItem?.button else { return }
        let symbol: String
        if !state.userEnabled {
            symbol = "sun.max"
        } else if case .paused = state.guardMode {
            symbol = "sun.min"
        } else {
            symbol = "sun.max.fill"
        }
        button.image = NSImage(systemSymbolName: symbol, accessibilityDescription: "MaxNits")
        button.toolTip = state.userEnabled ? "MaxNits: boost \(state.appliedPercent)%" : "MaxNits: boost off"
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        syncMenu()
    }

    private func syncMenu() {
        statusLine.title = state.controller.statusDescription
        guardLine.title = state.guardDescription
        toggleItem.state = state.userEnabled ? .on : .off
        slider.doubleValue = state.level
        updateSliderLabel()
        loginItem.state = LoginItem.isEnabled ? .on : .off
        hudItem.state = state.showHUD ? .on : .off
        if let sub = guardItem.submenu {
            for item in sub.items {
                switch item.tag {
                case 1: item.state = state.guardEnabled ? .on : .off
                case 101...200:
                    item.state = Int((state.batteryCap * 100).rounded()) == item.tag - 100 ? .on : .off
                    item.isEnabled = state.guardEnabled
                case 201...300:
                    item.state = state.lowBatteryPercent == item.tag - 200 ? .on : .off
                    item.isEnabled = state.guardEnabled
                default: break
                }
            }
        }
    }

    private func updateSliderLabel() {
        let applied = state.appliedPercent
        sliderLabel.stringValue = state.userEnabled && applied != state.levelPercent
            ? "\(applied)%*" : "\(state.levelPercent)%"
        sliderLabel.toolTip = state.userEnabled && applied != state.levelPercent
            ? "Battery Guard is applying \(applied)% right now" : nil
    }

    // MARK: - Actions

    @objc private func toggleBoost() { state.toggle(); syncMenu() }

    @objc private func sliderMoved(_ sender: NSSlider) {
        let isUp = NSApp.currentEvent?.type == .leftMouseUp
        state.set(level: sender.doubleValue, quiet: !isUp)
        toggleItem.state = .on
        updateSliderLabel()
    }

    @objc private func toggleGuard() { state.guardEnabled.toggle(); syncMenu() }

    @objc private func setCap(_ sender: NSMenuItem) { state.batteryCap = Double(sender.tag - 100) / 100; syncMenu() }

    @objc private func setLow(_ sender: NSMenuItem) { state.lowBatteryPercent = sender.tag - 200; syncMenu() }

    @objc private func toggleLogin() {
        _ = LoginItem.isEnabled ? LoginItem.disable(quiet: true) : LoginItem.enable(quiet: true)
        syncMenu()
    }

    @objc private func toggleHUD() { state.showHUD.toggle(); syncMenu() }

    @objc private func hideIcon() {
        let alert = NSAlert()
        alert.messageText = "Hide the MaxNits menu bar icon?"
        alert.informativeText = "MaxNits keeps running. Bring the icon back by opening MaxNits again, or with `maxnits icon show`."
        alert.addButton(withTitle: "Hide Icon")
        alert.addButton(withTitle: "Cancel")
        NSApp.activate(ignoringOtherApps: true)
        if alert.runModal() == .alertFirstButtonReturn {
            state.hideMenuBarIcon = true
        }
    }

    @objc private func openWebsite() { NSWorkspace.shared.open(Self.website) }

    @objc private func about() {
        NSApp.activate(ignoringOtherApps: true)
        NSApp.orderFrontStandardAboutPanel(options: [
            .credits: NSAttributedString(
                string: "Unlocks the full brightness of XDR displays.\nmaxnits.vercel.app · github.com/yogeshvar/maxnits",
                attributes: [.font: NSFont.systemFont(ofSize: 11)]),
        ])
    }

    @objc private func quit() {
        state.quit()
        NSApp.terminate(nil)
    }
}
