import Foundation
import IOKit.ps

/// Reads the current power situation and calls back when it changes
/// (plugged in / unplugged, battery level, Low Power Mode).
///
/// Set `MAXNITS_FAKE_BATTERY=<percent>` to pretend the Mac is on battery at
/// that level, for testing Battery Guard on a plugged-in machine.
@MainActor
final class PowerMonitor {
    struct Snapshot: Equatable {
        var onBattery: Bool
        var batteryPercent: Int?
        var lowPowerMode: Bool
    }

    private var runLoopSource: CFRunLoopSource?
    private var lowPowerObserver: NSObjectProtocol?
    private var pollTimer: Timer?
    private var onChange: (() -> Void)?

    static var current: Snapshot {
        let lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
        if let fake = ProcessInfo.processInfo.environment["MAXNITS_FAKE_BATTERY"], let pct = Int(fake) {
            return Snapshot(onBattery: true, batteryPercent: pct, lowPowerMode: lowPower)
        }
        guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue() else {
            return Snapshot(onBattery: false, batteryPercent: nil, lowPowerMode: lowPower)
        }
        let providing = IOPSGetProvidingPowerSourceType(info)?.takeUnretainedValue() as String?
        var percent: Int?
        if let list = IOPSCopyPowerSourcesList(info)?.takeRetainedValue() as? [CFTypeRef] {
            for source in list {
                guard let desc = IOPSGetPowerSourceDescription(info, source)?.takeUnretainedValue() as? [String: Any],
                      (desc[kIOPSTypeKey] as? String) == kIOPSInternalBatteryType,
                      let current = desc[kIOPSCurrentCapacityKey] as? Int,
                      let max = desc[kIOPSMaxCapacityKey] as? Int, max > 0 else { continue }
                percent = Int((Double(current) / Double(max) * 100).rounded())
            }
        }
        return Snapshot(onBattery: providing == kIOPSBatteryPowerValue, batteryPercent: percent, lowPowerMode: lowPower)
    }

    func start(onChange: @escaping () -> Void) {
        self.onChange = onChange

        // IOKit power-source notifications (plug/unplug, level changes).
        let context = Unmanaged.passUnretained(self).toOpaque()
        if let source = IOPSNotificationCreateRunLoopSource({ ctx in
            guard let ctx else { return }
            let monitor = Unmanaged<PowerMonitor>.fromOpaque(ctx).takeUnretainedValue()
            MainActor.assumeIsolated { monitor.onChange?() }
        }, context)?.takeRetainedValue() {
            CFRunLoopAddSource(CFRunLoopGetMain(), source, .defaultMode)
            runLoopSource = source
        }

        lowPowerObserver = NotificationCenter.default.addObserver(
            forName: Notification.Name.NSProcessInfoPowerStateDidChange,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in self?.onChange?() }
        }

        // Belt and braces: battery percentage notifications can be sparse.
        let timer = Timer(timeInterval: 60, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.onChange?() }
        }
        RunLoop.main.add(timer, forMode: .common)
        pollTimer = timer
    }
}
