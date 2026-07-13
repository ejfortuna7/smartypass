//
//  ParentSettingsView.swift
//  MathGate — App target
//
//  Parent-facing: pick apps via FamilyActivityPicker, persist the opaque
//  tokens to the App Group, engage the shield, and start the repeating
//  enforcement activity so the extension keeps the shield alive.
//

import SwiftUI
import FamilyControls

struct ParentSettingsView: View {
    @State private var selection = FamilyActivitySelection()
    @State private var isPickerPresented = false
    @State private var statusMessage: String?
    @State private var unlockMinutes = MathGateConfig.defaultUnlockMinutes
    @State private var requiredStreak = MathGateConfig.defaultRequiredStreak
    @State private var enabledOps: Set<MathOperation> = [.multiplication]
    @State private var difficulty = ProblemDifficulty.medium
    @StateObject private var premium = PremiumStore()
    @State private var showPaywall = false

    private let selectionStore = SelectionStore()
    private let shield = ShieldController()
    private let scheduler = UnlockScheduler()

    var body: some View {
        Form {
            Section("Blocked Apps") {
                Button {
                    isPickerPresented = true
                } label: {
                    Label("Choose Apps to Block", systemImage: "apps.iphone")
                }

                LabeledContent("Apps", value: "\(selection.applicationTokens.count)")
                LabeledContent("Categories", value: "\(selection.categoryTokens.count)")
            }

            Section("Problem Types") {
                ForEach(MathOperation.allCases, id: \.self) { op in
                    Toggle("\(op.symbol)  \(op.displayName)", isOn: binding(for: op))
                }

                Picker("Difficulty", selection: $difficulty) {
                    ForEach(ProblemDifficulty.allCases, id: \.self) { level in
                        Text(level.displayName).tag(level)
                    }
                }
                .pickerStyle(.menu)
                .onChange(of: difficulty) { _, newValue in
                    selectionStore.difficulty = newValue
                }

                Text(difficulty.detail)
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                Text("Set this per child — each child's device keeps its own settings. Every level is solvable without pencil and paper. At least one problem type stays on.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section("Unlock Reward") {
                Picker("Problems to unlock", selection: $requiredStreak) {
                    ForEach(MathGateConfig.streakOptions, id: \.self) { count in
                        Text("\(count) in a row").tag(count)
                    }
                }
                .onChange(of: requiredStreak) { _, newValue in
                    selectionStore.requiredStreak = newValue
                }

                Picker("Unlocks apps for", selection: $unlockMinutes) {
                    ForEach(MathGateConfig.unlockDurationOptions, id: \.self) { minutes in
                        Text(minutes < 60
                             ? "\(minutes) minutes"
                             : String(format: "%g hour%@",
                                      Double(minutes) / 60,
                                      minutes == 60 ? "" : "s"))
                        .tag(minutes)
                    }
                }
                .onChange(of: unlockMinutes) { _, newValue in
                    selectionStore.unlockMinutes = newValue
                }

                Text("After completing the streak, apps stay unlocked for the chosen time, then the shield re-engages and a new streak is required.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section {
                Button("Save & Enable Shield") { saveAndShield() }
                    .disabled(selection.applicationTokens.isEmpty
                              && selection.categoryTokens.isEmpty)

                Button("Disable Shield", role: .destructive) { disableShield() }
            }

            if !premium.isPremium {
                Section {
                    Button {
                        showPaywall = true
                    } label: {
                        Label("Upgrade to MathGate Premium", systemImage: "sparkles")
                    }
                    Text("Free plan: block 1 app, multiplication only. Premium unlocks everything — 7-day free trial on the annual plan.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            if let statusMessage {
                Section { Text(statusMessage).font(.footnote) }
            }
        }
        .navigationTitle("Parent Settings")
        .familyActivityPicker(isPresented: $isPickerPresented, selection: $selection)
        .sheet(isPresented: $showPaywall) { PaywallView(store: premium) }
        .onAppear {
            if let saved = selectionStore.load() { selection = saved }
            unlockMinutes = selectionStore.unlockMinutes
            requiredStreak = selectionStore.requiredStreak
            enabledOps = selectionStore.enabledOperations
            difficulty = selectionStore.difficulty
        }
    }

    /// Toggle binding that refuses to switch off the last enabled operation.
    private func binding(for op: MathOperation) -> Binding<Bool> {
        Binding(
            get: { enabledOps.contains(op) },
            set: { isOn in
                if isOn && !premium.allows(op) {
                    showPaywall = true
                    return
                }
                if isOn {
                    enabledOps.insert(op)
                } else if enabledOps.count > 1 {
                    enabledOps.remove(op)
                }
                selectionStore.enabledOperations = enabledOps
            }
        )
    }

    private func saveAndShield() {
        let blockedCount = selection.applicationTokens.count
            + selection.categoryTokens.count
            + selection.webDomainTokens.count
        if !premium.isPremium && blockedCount > PremiumStore.freeBlockLimit {
            statusMessage = "The free plan blocks 1 app. Upgrade to Premium to block them all."
            showPaywall = true
            return
        }

        selectionStore.save(selection)
        shield.apply(selection)
        do {
            try scheduler.startEnforcement()
            statusMessage = "Shield active. Enforcement is handled by the system — force-closing the app will not lift it."
        } catch {
            statusMessage = "Shield applied, but enforcement scheduling failed: \(error.localizedDescription)"
        }
    }

    private func disableShield() {
        shield.liftShield()
        scheduler.stopRewardMonitoring()
        statusMessage = "Shield disabled."
    }
}
