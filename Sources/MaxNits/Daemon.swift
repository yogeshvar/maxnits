import AppKit

/// The long-running app process: owns the boost state (brightness engine,
/// HUD, Battery Guard), the menu bar icon, and the IPC socket the `maxnits`
/// command talks to. Started by opening MaxNits.app, at login, or on demand
/// by the CLI; there is only ever one.
@MainActor
enum Daemon {
    static func run() -> Never {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)

        if isatty(fileno(stdout)) != 0 {
            print("MaxNits running in the menu bar. Ctrl+C to stop, or `maxnits quit` from another terminal.")
        }

        let state = BoostState()
        let serverBox = ServerBox()
        guard let server = IPCServer(handler: { command in
            handle(command, state: state, serverBox: serverBox)
        }) else {
            FileHandle.standardError.write(Data("Another MaxNits is already running.\n".utf8))
            exit(1)
        }
        serverBox.server = server
        server.start()

        let menuBar = MenuBarController(state: state)
        state.onChange = { menuBar.refresh() }
        state.start()

        let delegate = AppDelegate(state: state)
        app.delegate = delegate
        withExtendedLifetime((menuBar, delegate)) {
            app.run()
        }
        fatalError("NSApplication.run() returned unexpectedly")
    }

    @MainActor
    private final class ServerBox {
        var server: IPCServer?
    }

    /// Restores the overlays-off state on any normal quit.
    @MainActor
    private final class AppDelegate: NSObject, NSApplicationDelegate {
        let state: BoostState
        init(state: BoostState) { self.state = state }
        func applicationWillTerminate(_ notification: Notification) { state.quit() }
    }

    private static func handle(_ command: Command, state: BoostState, serverBox: ServerBox) -> String {
        switch command {
        case .on:
            state.turnOn()
            return "OK MSG \(state.summary)"
        case .off:
            state.turnOff()
            return "OK MSG \(state.summary)"
        case .set(let n):
            state.set(level: Double(max(0, min(100, n))) / 100)
            return "OK MSG \(state.summary)"
        case .up(let amount):
            if !state.userEnabled { state.turnOn() }
            state.nudge(by: Double(amount) / 100)
            return "OK MSG \(state.summary)"
        case .down(let amount):
            state.nudge(by: -Double(amount) / 100)
            return "OK MSG \(state.summary)"
        case .status:
            let on = state.userEnabled ? "ON" : "OFF"
            return "STATUS \(on) \(state.appliedPercent) \(state.summary) | \(state.controller.statusDescription) | \(state.guardDescription)"
        case .batteryGuard(let enabled):
            state.guardEnabled = enabled
            return "OK GUARD \(enabled ? "ON" : "OFF")"
        case .icon(let show):
            state.hideMenuBarIcon = !show
            return "OK ICON \(show ? "SHOW" : "HIDE")"
        case .quit:
            state.quit()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                serverBox.server?.stop()
                exit(0)
            }
            return "OK BYE"
        }
    }
}
