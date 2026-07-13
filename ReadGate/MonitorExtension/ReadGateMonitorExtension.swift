//
//  MathGateMonitorExtension.swift
//  MathGate — DeviceActivityMonitor EXTENSION target (separate target!)
//
//  Runs inside the system's deviceactivityd sandbox. It executes even when
//  the main app is force-closed, which is what makes the lock/unlock loop
//  bypass-resistant. It talks to ManagedSettings via the SAME named store
//  and reads the SAME App Group defaults as the app (MathGateShared.swift
//  must be a member of this target too).
//
//  Extension setup:
//    • Info.plist → NSExtension →
//        NSExtensionPointIdentifier: com.apple.deviceactivity.monitor-extension
//        NSExtensionPrincipalClass: $(PRODUCT_MODULE_NAME).MathGateMonitorExtension
//    • Entitlements: Family Controls + App Group group.com.yourteam.mathgate
//

import DeviceActivity
import ManagedSettings

final class MathGateMonitorExtension: DeviceActivityMonitor {

    private let shield = ShieldController()
    private let selectionStore = SelectionStore()

    // MARK: - Interval lifecycle

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)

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

        default:
            break
        }
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)

        switch activity {
        case .rewardWindow:
            // The 30 minutes are up — the SYSTEM re-engages the shield.
            // No app process, no timers, no cooperation from the child needed.
            selectionStore.rewardExpiry = nil
            shield.applyStoredShield()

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
