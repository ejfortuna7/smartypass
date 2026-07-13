//
//  DeviceActivityMonitorExtension.swift
//  ReadGate — DeviceActivityMonitor EXTENSION target (separate target!)
//
//  Runs inside the system's deviceactivityd sandbox. It executes even when
//  the main app is force-closed, which is what makes the lock/unlock loop
//  bypass-resistant. It talks to ManagedSettings via the SAME named store
//  and reads the SAME App Group defaults as the app (ReadGateShared.swift
//  is a member of this target too).
//
//  Extension setup:
//    • Info.plist → NSExtension →
//        NSExtensionPointIdentifier: com.apple.deviceactivity.monitor-extension
//        NSExtensionPrincipalClass: $(PRODUCT_MODULE_NAME).ReadGateMonitorExtension
//    • Entitlements: Family Controls + App Group group.com.fortuna.readgate
//

import Foundation
import DeviceActivity
import FamilyControls
import ManagedSettings
import UserNotifications

final class ReadGateMonitorExtension: DeviceActivityMonitor {

    private let shield = ShieldController()
    private let selectionStore = SelectionStore()

    // MARK: - Interval lifecycle

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        breadcrumb(activity, "didStart")

        switch activity {
        case .enforcement:
            // Daily repeating interval: re-assert the shield from persisted
            // tokens unless a reward window is currently live.
            if !isRewardWindowActive {
                shield.applyStoredShield()
            }

        case .rewardWindow:
            // Defense in depth: guarantee the shield is down for the reward
            // window even if the app died right after scheduling it.
            shield.liftShield()

        case .relock:
            // Redundant re-lock path: this activity STARTS at reward expiry,
            // so re-assert the shield here — independent of rewardWindow's
            // intervalDidEnd delivery.
            selectionStore.rewardExpiry = nil
            shield.applyStoredShield()
            notifyRelocked()

        default:
            break
        }
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        breadcrumb(activity, "didEnd")

        switch activity {
        case .rewardWindow:
            // The reward minutes are up — the SYSTEM re-engages the shield.
            // No app process, no timers, no cooperation from the child needed.
            selectionStore.rewardExpiry = nil
            shield.applyStoredShield()
            notifyRelocked()

        case .relock:
            // Safety net behind the safety net: if didStart was missed but
            // didEnd arrives (16 min later), still re-assert.
            if !isRewardWindowActive {
                shield.applyStoredShield()
            }

        case .enforcement:
            // Repeating schedule rolls over at midnight; keep shield state
            // consistent for the next interval.
            if !isRewardWindowActive {
                shield.applyStoredShield()
            }

        default:
            break
        }
    }

    /// User-visible proof of re-lock: tells the child time's up, tells the
    /// parent the system enforced it (and tells us the extension ran).
    /// Deduplicated so rewardWindow-didEnd and relock-didStart don't both fire.
    private var didNotifyRelock = false
    private func notifyRelocked() {
        guard !didNotifyRelock, selectionStore.parentShieldEnabled else { return }
        didNotifyRelock = true
        let content = UNMutableNotificationContent()
        content.title = "Time's up! 🔒"
        content.body = "Apps are locked again. Solve your math in ReadGate to unlock."
        content.sound = .default
        let request = UNNotificationRequest(identifier: "readgate.relocked",
                                            content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }

    /// Written to the App Group so the app can verify the extension runs —
    /// and exactly what it can see from its side of the shared storage.
    private func breadcrumb(_ activity: DeviceActivityName, _ phase: String) {
        let sel = selectionStore.load()
        let apps = sel?.applicationTokens.count ?? -1     // -1 = no selection visible
        let cats = sel?.categoryTokens.count ?? -1
        let stamp = Date().formatted(date: .abbreviated, time: .standard)
        selectionStore.lastMonitorEvent =
            "\(activity.rawValue) \(phase) @ \(stamp) · sees \(apps) apps/\(cats) cats · intent \(selectionStore.parentShieldEnabled ? "on" : "off")"
    }

    // MARK: - Event thresholds (unused in MVP, kept as extension points)

    override func eventDidReachThreshold(_ event: DeviceActivityEvent.Name,
                                         activity: DeviceActivityName) {
        super.eventDidReachThreshold(event, activity: activity)
    }

    override func intervalWillStartWarning(for activity: DeviceActivityName) {
        super.intervalWillStartWarning(for: activity)
    }

    override func intervalWillEndWarning(for activity: DeviceActivityName) {
        super.intervalWillEndWarning(for: activity)
    }

    // MARK: - Helpers

    private var isRewardWindowActive: Bool {
        guard let expiry = selectionStore.rewardExpiry else { return false }
        return expiry > Date()
    }
}
