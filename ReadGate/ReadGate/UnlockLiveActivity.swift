//
//  UnlockLiveActivity.swift
//  ReadGate — App target
//
//  Starts/ends the unlock-countdown Live Activity (Dynamic Island +
//  Lock Screen). The countdown is self-rendering from fixed dates, so
//  the app process doesn't need to stay alive to keep it ticking.
//

import ActivityKit
import Foundation

@MainActor
enum UnlockLiveActivity {

    /// Pin the countdown to the Dynamic Island / Lock Screen.
    /// Every outcome is recorded so Diagnostics can explain a missing timer.
    /// IMPORTANT: old activities are ended and AWAITED before requesting the
    /// new one — a fire-and-forget cleanup task can otherwise run late and
    /// kill the activity it was supposed to make room for.
    static func start(until expiry: Date) {
        let store = SelectionStore()
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            store.lastActivityEvent = "blocked — Live Activities are off in Settings → SmartyPass"
            return
        }
        Task { @MainActor in
            for activity in Activity<ReadGateUnlockAttributes>.activities {
                await activity.end(activity.content, dismissalPolicy: .immediate)
            }
            let state = ReadGateUnlockAttributes.ContentState(start: Date(), expiry: expiry)
            do {
                _ = try Activity.request(
                    attributes: ReadGateUnlockAttributes(),
                    content: .init(state: state, staleDate: expiry)
                )
                store.lastActivityEvent = "started, runs until \(expiry.formatted(date: .omitted, time: .shortened))"
            } catch {
                store.lastActivityEvent = "failed — \(error.localizedDescription)"
            }
        }
    }

    /// Remove any active countdowns (window expired, shield disabled, …).
    static func endAll() {
        Task {
            for activity in Activity<ReadGateUnlockAttributes>.activities {
                await activity.end(activity.content, dismissalPolicy: .immediate)
            }
        }
    }
}
