import AppKit

/// The single source of truth for what the user asked for (boost on/off and
/// level), Battery Guard's settings, and what is actually applied after
/// Battery Guard has had its say. The menu bar and the CLI (over IPC) both
/// go through here, so they always agree.
@MainActor
final class BoostState {
    enum GuardMode: Equatable {
        /// Battery Guard isn't limiting anything.
        case inactive
        /// On battery: the boost is capped at `batteryCap`.
        case capped
        /// Battery low or Low Power Mode: the boost is paused.
        case paused(reason: String)
    }

    private enum Key {
        static let boost = "boost"
        static let boostEnabled = "boostEnabled"
        static let guardEnabled = "batteryGuard"
        static let batteryCap = "batteryGuardCap"
        static let lowBattery = "batteryGuardLowPercent"
        static let showHUD = "showHUD"
        static let hideIcon = "hideMenuBarIcon"
    }

    let controller = BrightnessController()
    let hud = HUDController()
    private let power = PowerMonitor()
    private let defaults = UserDefaults.standard
    private var lastMode: GuardMode = .inactive

    /// Called after anything changes, so the menu can refresh.
    var onChange: (() -> Void)?

    init() {
        defaults.register(defaults: [
            Key.boost: 1.0,
            Key.guardEnabled: true,
            Key.batteryCap: 0.5,
            Key.lowBattery: 20,
            Key.showHUD: true,
        ])
    }

    // MARK: - Settings

    /// The level the user chose, 0...1 (Battery Guard may apply less).
    var level: Double {
        get { defaults.double(forKey: Key.boost) }
        set { defaults.set(max(0, min(1, newValue)), forKey: Key.boost) }
    }

    var userEnabled: Bool {
        get { defaults.bool(forKey: Key.boostEnabled) }
        set { defaults.set(newValue, forKey: Key.boostEnabled) }
    }

    var guardEnabled: Bool {
        get { defaults.bool(forKey: Key.guardEnabled) }
        set { defaults.set(newValue, forKey: Key.guardEnabled); reconcile(announce: true) }
    }

    /// Highest boost allowed on battery, 0...1.
    var batteryCap: Double {
        get { defaults.double(forKey: Key.batteryCap) }
        set { defaults.set(max(0, min(1, newValue)), forKey: Key.batteryCap); reconcile(announce: true) }
    }

    /// Below this battery percentage the boost is paused.
    var lowBatteryPercent: Int {
        get { defaults.integer(forKey: Key.lowBattery) }
        set { defaults.set(newValue, forKey: Key.lowBattery); reconcile(announce: true) }
    }

    var showHUD: Bool {
        get { defaults.bool(forKey: Key.showHUD) }
        set { defaults.set(newValue, forKey: Key.showHUD) }
    }

    var hideMenuBarIcon: Bool {
        get { defaults.bool(forKey: Key.hideIcon) }
        set { defaults.set(newValue, forKey: Key.hideIcon); onChange?() }
    }

    var levelPercent: Int { Int((level * 100).rounded()) }

    // MARK: - What is applied

    var guardMode: GuardMode {
        guard guardEnabled else { return .inactive }
        let p = PowerMonitor.current
        if p.lowPowerMode { return .paused(reason: "Low Power Mode") }
        guard p.onBattery else { return .inactive }
        if let pct = p.batteryPercent, pct < lowBatteryPercent {
            return .paused(reason: "battery below \(lowBatteryPercent)%")
        }
        return .capped
    }

    /// The boost actually applied right now, 0...1 (0 when off or paused).
    var appliedLevel: Double {
        guard userEnabled else { return 0 }
        switch guardMode {
        case .inactive: return level
        case .capped: return min(level, batteryCap)
        case .paused: return 0
        }
    }

    var appliedPercent: Int { Int((appliedLevel * 100).rounded()) }

    func start() {
        lastMode = guardMode
        power.start { [weak self] in self?.reconcile(announce: true) }
        reconcile(announce: false)
    }

    // MARK: - User actions (menu and CLI)

    func turnOn() { userEnabled = true; reconcile(); announce() }

    func turnOff() { userEnabled = false; reconcile(); announce() }

    func toggle() { userEnabled ? turnOff() : turnOn() }

    /// Sets the level and turns the boost on, like moving the slider.
    func set(level newLevel: Double, quiet: Bool = false) {
        level = newLevel
        userEnabled = true
        reconcile()
        if !quiet { announce() }
    }

    func nudge(by delta: Double) {
        if delta < 0 && !userEnabled { return }
        set(level: level + delta)
    }

    func quit() {
        controller.disable()
    }

    // MARK: - Internals

    /// Brings the overlays in line with the settings and the power state.
    private func reconcile(announce guardChanges: Bool = false) {
        let applied = appliedLevel
        if applied > 0 {
            controller.boost = applied
            controller.enable()
        } else {
            controller.disable()
        }
        let mode = guardMode
        if guardChanges, userEnabled, mode != lastMode {
            switch mode {
            case .paused(let reason): showHUD(symbol: "battery.25", text: "Paused: \(reason)")
            case .capped: showHUD(symbol: "battery.50", text: "On battery: \(appliedPercent)%")
            case .inactive: showHUD(symbol: "sun.max.fill", text: "Boost \(appliedPercent)%")
            }
        }
        lastMode = mode
        onChange?()
    }

    private func announce() {
        guard userEnabled else { showHUD(symbol: "sun.min", text: "Boost Off"); return }
        switch guardMode {
        case .paused(let reason): showHUD(symbol: "battery.25", text: "Paused: \(reason)")
        case .capped where level > batteryCap: showHUD(symbol: "battery.50", text: "Boost \(appliedPercent)% (battery)")
        default: showHUD(symbol: "sun.max.fill", text: "Boost \(appliedPercent)%")
        }
    }

    private func showHUD(symbol: String, text: String) {
        guard showHUD else { return }
        hud.show(symbol: symbol, text: text)
    }

    // MARK: - Status text

    /// One line for the CLI: what the user asked for and what is applied.
    var summary: String {
        guard userEnabled else { return "Boost off (level \(levelPercent)%)" }
        switch guardMode {
        case .paused(let reason): return "Boost \(levelPercent)%, paused by Battery Guard (\(reason))"
        case .capped where level > batteryCap: return "Boost \(appliedPercent)% (Battery Guard caps it on battery; \(levelPercent)% when plugged in)"
        default: return "Boost on, \(appliedPercent)%"
        }
    }

    var guardDescription: String {
        guard guardEnabled else { return "Battery Guard off" }
        switch guardMode {
        case .inactive: return "Battery Guard on (\(Int(batteryCap * 100))% max on battery)"
        case .capped: return "Battery Guard: on battery, capped at \(Int(batteryCap * 100))%"
        case .paused(let reason): return "Battery Guard: paused, \(reason)"
        }
    }
}
