// SPDX-License-Identifier: GPL-3.0-or-later

import AppKit
import Network

final class KeepAwakeGuards {
    private var idleTimer: Timer?
    private var idleMinutes: Int?
    private var wifiMinutes: Int?
    private var wifi: NWPathMonitor?
    private var grace = WiFiLossGrace()
    private var sleepTimer: Timer?
    private var observers: [NSObjectProtocol] = []
    private var sleeping = false
    var onLoss: (() -> Void)?

    func sync(active: Bool, locked: Bool) {
        let prefs = UserDefaults.standard
        func delay(_ key: String, _ minutes: String) -> Int? {
            guard active, !sleeping, prefs.bool(forKey: key) else { return nil }
            return min(240, max(1, prefs.object(forKey: minutes) as? Int ?? 5))
        }
        let idle = locked ? nil : delay(DefaultsKey.lockWhenIdle, DefaultsKey.idleLockMinutes)
        if idle != idleMinutes {
            idleMinutes = idle
            idleTimer?.invalidate()
            idleTimer = nil
            if idle != nil { checkIdle() }
        }
        let minutes = delay(DefaultsKey.sleepWithoutWiFi, DefaultsKey.wifiLossMinutes)
        guard minutes != wifiMinutes else { return }
        wifiMinutes = minutes
        sleepTimer?.invalidate()
        sleepTimer = nil
        guard minutes != nil else {
            wifi?.cancel()
            wifi = nil
            grace = WiFiLossGrace()
            return
        }
        if let wifi {
            update(wifi.currentPath)
            return
        }
        let monitor = NWPathMonitor(requiredInterfaceType: .wifi)
        wifi = monitor
        monitor.pathUpdateHandler = { [weak self, weak monitor] path in
            guard let self, let monitor, monitor === self.wifi else { return }
            self.update(path)
        }
        monitor.start(queue: .main)
    }

    // Only wake up at the earliest possible deadline. New input pushes
    // the deadline back without any Accessibility or Input Monitoring grant.
    private func checkIdle() {
        guard let idleMinutes else { return }
        let idle = CGEventSource.secondsSinceLastEventType(.hidSystemState,
                                                           eventType: CGEventType(rawValue: ~UInt32(0))!)
        let remaining = Double(idleMinutes * 60) - idle
        if remaining <= 0, QuickTogglesService.lockSession() { return }
        idleTimer = Timer.scheduledTimer(withTimeInterval: remaining > 0 ? remaining : 15,
                                         repeats: false) { [weak self] _ in self?.checkIdle() }
    }

    private func update(_ path: NWPath) {
        sleepTimer?.invalidate()
        sleepTimer = nil
        guard let wifiMinutes,
              let seconds = grace.update(connected: path.status == .satisfied,
                                         now: ProcessInfo.processInfo.systemUptime,
                                         minutes: wifiMinutes) else { return }
        if seconds == 0 {
            guard wifi?.currentPath.status != .satisfied else {
                if let wifi { update(wifi.currentPath) }
                return
            }
            onLoss?()
            return
        }
        sleepTimer = Timer.scheduledTimer(withTimeInterval: seconds, repeats: false) { [weak self] _ in
            guard let self, let wifi = self.wifi else { return }
            self.update(wifi.currentPath)
        }
    }

    func observeSleep(resync: @escaping () -> Void) {
        guard observers.isEmpty else { return }
        let center = NSWorkspace.shared.notificationCenter
        observers = [NSWorkspace.willSleepNotification, NSWorkspace.didWakeNotification].map { name in
            center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                self?.sleeping = name == NSWorkspace.willSleepNotification
                resync()
            }
        }
    }
}
