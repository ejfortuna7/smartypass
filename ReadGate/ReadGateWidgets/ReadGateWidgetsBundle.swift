//
//  ReadGateWidgetsBundle.swift
//  ReadGate — WidgetKit EXTENSION target.
//
//  Hosts the unlock-countdown Live Activity: after a child completes the
//  streak, the remaining unlock time is pinned in the Dynamic Island (or
//  the pill on non-Pro phones) and on the Lock Screen — exactly like a
//  running Clock timer. The countdown renders entirely from the fixed
//  start/expiry dates, so it needs no updates from the app process.
//

import WidgetKit
import SwiftUI
import ActivityKit

@main
struct ReadGateWidgetsBundle: WidgetBundle {
    var body: some Widget {
        UnlockCountdownLiveActivity()
    }
}

struct UnlockCountdownLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: ReadGateUnlockAttributes.self) { context in
            // MARK: Lock Screen / banner presentation
            HStack(spacing: 14) {
                Image(systemName: "lock.open.fill")
                    .font(.title2)
                    .foregroundStyle(.green)
                VStack(alignment: .leading, spacing: 2) {
                    Text("ReadGate")
                        .font(.headline)
                    Text("Apps unlocked")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text(timerInterval: context.state.start...context.state.expiry,
                     countsDown: true)
                    .font(.title2.bold())
                    .monospacedDigit()
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 76)
            }
            .padding()
            .activityBackgroundTint(Color.green.opacity(0.18))
            .activitySystemActionForegroundColor(.green)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "lock.open.fill")
                        .font(.title2)
                        .foregroundStyle(.green)
                        .padding(.leading, 4)
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(spacing: 2) {
                        Text("Apps unlocked")
                            .font(.headline)
                        Text("Locks again when the timer ends")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(timerInterval: context.state.start...context.state.expiry,
                         countsDown: true)
                        .font(.title3.bold())
                        .monospacedDigit()
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: 64)
                        .padding(.trailing, 4)
                }
            } compactLeading: {
                Image(systemName: "lock.open.fill")
                    .foregroundStyle(.green)
            } compactTrailing: {
                Text(timerInterval: context.state.start...context.state.expiry,
                     countsDown: true)
                    .monospacedDigit()
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 46)
                    .foregroundStyle(.green)
            } minimal: {
                Image(systemName: "lock.open.fill")
                    .foregroundStyle(.green)
            }
        }
    }
}
