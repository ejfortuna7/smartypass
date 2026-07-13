//
//  ParentSettingsView.swift
//  ReadGate — App target
//
//  Parent-facing: pick apps via FamilyActivityPicker, persist the opaque
//  tokens to the App Group, engage the shield, and start the repeating
//  enforcement activity so the extension keeps the shield alive.
//

import SwiftUI
import FamilyControls

struct ParentSettingsView: View {
    @State private var selection = FamilyActivitySelection()
    @State private var blockAll = false
    @State private var isPickerPresented = false
    @State private var statusMessage: String?
    @State private var unlockMinutes = ReadGateConfig.defaultUnlockMinutes
    @State private var requiredStreak = ReadGateConfig.defaultRequiredStreak
    @State private var enabledLevels: Set<SightWordLevel> = [.prePrimer]
    @State private var difficulty = ProblemDifficulty.medium
    @StateObject private var premium = PremiumStore()
    @State private var showPaywall = false
    /// Set when "Save & Enable Shield" was blocked by the free limit —
    /// if the parent upgrades on the paywall, we finish the save for them.
    @State private var pendingShieldSave = false
    /// Holds a picker selection that exceeded free entitlements while the
    /// paywall is up. Restored on purchase, discarded on dismissal — so an
    /// unpaid oversized selection can never linger in staging.
    @State private var oversizedSelection: FamilyActivitySelection?
    @State private var showFeedbackSheet = false

    private let selectionStore = SelectionStore()
    private let shield = ShieldController()
    private let scheduler = UnlockScheduler()

    var body: some View {
        Form {
            Section("Blocked Apps") {
                Toggle(isOn: blockAllBinding) {
                    Label("Block Everything", systemImage: "shield.lefthalf.filled")
                }
                Text("Blocks every app and website category. Don't use the picker's \"All Apps & Categories\" row — use this switch.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                Button {
                    isPickerPresented = true
                } label: {
                    Label("Choose Apps to Block", systemImage: "apps.iphone")
                }
                .disabled(blockAll)

                LabeledContent("Apps", value: blockAll ? "All" : "\(selection.applicationTokens.count)")
                LabeledContent("Categories", value: blockAll ? "All" : "\(selection.categoryTokens.count)")
            }

            Section("Word Lists") {
                ForEach(SightWordLevel.allCases, id: \.self) { level in
                    Toggle("\(level.symbol)  \(level.displayName)", isOn: binding(for: level))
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

                Text("Set this per child — each child's device keeps its own settings. Lists are the standard Dolch sight words. At least one list stays on.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section("Unlock Reward") {
                Picker("Words to unlock", selection: $requiredStreak) {
                    ForEach(ReadGateConfig.streakOptions, id: \.self) { count in
                        Text("\(count) in a row").tag(count)
                    }
                }
                .onChange(of: requiredStreak) { _, newValue in
                    selectionStore.requiredStreak = newValue
                }

                Picker("Unlocks apps for", selection: $unlockMinutes) {
                    ForEach(ReadGateConfig.unlockDurationOptions, id: \.self) { minutes in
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

                Text("After reading the streak of words, apps stay unlocked for the chosen time, then the shield re-engages and a new streak is required.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section {
                Button("Save & Enable Shield") { saveAndShield() }
                    .disabled(!blockAll
                              && selection.applicationTokens.isEmpty
                              && selection.categoryTokens.isEmpty)

                Button("Disable Shield", role: .destructive) { disableShield() }
            }

            if !premium.isPremium {
                Section {
                    Button {
                        showPaywall = true
                    } label: {
                        Label("Upgrade to SmartyPass Premium", systemImage: "sparkles")
                    }
                    Text("Free plan: block 1 app, Pre-Primer words only. Premium unlocks everything — 7-day free trial on the annual plan.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            if let statusMessage {
                Section { Text(statusMessage).font(.footnote) }
            }

            Section("PIN Recovery Code") {
                Text(selectionStore.ensureRecoveryCode())
                    .font(.system(.title3, design: .monospaced).bold())
                Text("If you forget your PIN, tap \"Forgot PIN?\" on the Parent Access screen and enter this code. Write it down somewhere your child won't find it.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section("Protect SmartyPass from Deletion") {
                Label("One-time setup on this device", systemImage: "lock.shield")
                    .font(.subheadline.weight(.semibold))
                Text("""
                If SmartyPass is deleted, iOS removes its blocks — so lock deletion with a Screen Time passcode only you know:

                1. Open Settings → Screen Time
                2. Tap Lock Screen Time Settings and set a passcode (different from the device PIN)
                3. Turn on Content & Privacy Restrictions
                4. Tap iTunes & App Store Purchases → Deleting Apps → Don't Allow

                The delete option disappears from the Home Screen and can't come back without your passcode.
                """)
                .font(.footnote)
                .foregroundStyle(.secondary)
            }

            Section("Feedback") {
                Button {
                    showFeedbackSheet = true
                } label: {
                    Label("Enjoying SmartyPass? Tell us", systemImage: "heart.text.square")
                }
                Text("Love it? A rating helps other parents find it. Something wrong? Your note comes straight to the developer.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section("Diagnostics") {
                Text(diagnosticsSummary)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                if let shieldEvent = selectionStore.lastShieldEvent {
                    Text("Shield: \(shieldEvent)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                if let activityEvent = selectionStore.lastActivityEvent {
                    Text("Countdown timer: \(activityEvent)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                if let lastEvent = selectionStore.lastMonitorEvent {
                    Text("System monitor: \(lastEvent)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                } else {
                    Text("System monitor: no events yet — the system extension has never run.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("Parent Settings")
        .familyActivityPicker(isPresented: $isPickerPresented, selection: $selection)
        .onChange(of: isPickerPresented) { _, presented in
            // Intercept the picker's confirmation (blue checkmark): the
            // moment it closes, an over-entitlement selection triggers the
            // paywall — same gate as the Block Everything toggle.
            if !presented { enforceEntitlementsAfterPicker() }
        }
        .fullScreenCover(isPresented: $showPaywall, onDismiss: {
            // Purchased mid-picker: give them back the big selection they
            // chose. Didn't purchase: it's already been reverted; drop it.
            if premium.isPremium, let held = oversizedSelection {
                selection = held
                statusMessage = "Premium active — your full selection was restored. Tap Save & Enable Shield."
            }
            oversizedSelection = nil
            // Parent upgraded mid-save: complete the enable they asked for.
            if pendingShieldSave && premium.isPremium {
                pendingShieldSave = false
                saveAndShield()
            } else {
                pendingShieldSave = false
            }
        }) { PaywallView(store: premium) }
        .sheet(isPresented: $showFeedbackSheet) { FeedbackPromptView() }
        .onAppear {
            if let saved = selectionStore.load() { selection = saved }
            blockAll = selectionStore.blockAllApps
            unlockMinutes = selectionStore.unlockMinutes
            requiredStreak = selectionStore.requiredStreak
            enabledLevels = selectionStore.enabledLevels
            difficulty = selectionStore.difficulty
            // Growth: parent is provably present (PIN gate). Prompts only
            // after ≥5 successful child unlocks, never near a failure,
            // self-throttled to Apple's 3-per-year limit.
            ReviewRequestManager.shared.requestReviewIfAppropriate()
        }
    }

    /// Runs every time the picker closes. If a free-plan parent confirmed a
    /// selection beyond their entitlements, park it, revert the staged
    /// selection to the last saved state, and raise the paywall.
    private func enforceEntitlementsAfterPicker() {
        guard !premium.isPremium,
              PremiumStore.exceedsFreeEntitlements(selection) else { return }
        oversizedSelection = selection
        selection = selectionStore.load() ?? FamilyActivitySelection()
        pendingShieldSave = false   // never auto-save an oversized selection
        statusMessage = "The free plan blocks 1 individual app — categories need Premium. Your picker choice is held until you upgrade."
        showPaywall = true
    }

    /// "Block Everything" is a Premium feature (free plan: 1 app).
    private var blockAllBinding: Binding<Bool> {
        Binding(
            get: { blockAll },
            set: { isOn in
                if isOn && !premium.isPremium {
                    statusMessage = "Blocking everything is a Premium feature. The free plan blocks 1 app."
                    showPaywall = true
                    return
                }
                blockAll = isOn
                selectionStore.blockAllApps = isOn
            }
        )
    }

    /// Toggle binding that refuses to switch off the last enabled list.
    private func binding(for level: SightWordLevel) -> Binding<Bool> {
        Binding(
            get: { enabledLevels.contains(level) },
            set: { isOn in
                if isOn && !premium.allows(level) {
                    showPaywall = true
                    return
                }
                if isOn {
                    enabledLevels.insert(level)
                } else if enabledLevels.count > 1 {
                    enabledLevels.remove(level)
                }
                selectionStore.enabledLevels = enabledLevels
            }
        )
    }

    private func saveAndShield() {
        if blockAll {
            guard premium.isPremium else {
                statusMessage = "Blocking everything is a Premium feature."
                pendingShieldSave = true
                showPaywall = true
                return
            }
            selectionStore.blockAllApps = true
            selectionStore.parentShieldEnabled = true
            shield.applyBlockAll()
            do {
                try scheduler.startEnforcement()
                GrowthAnalytics.shared.track(.shieldEnabled)
                statusMessage = "Shield active — every app is blocked. Enforcement is handled by the system."
            } catch {
                statusMessage = "Shield applied, but enforcement scheduling failed: \(error.localizedDescription)"
            }
            return
        }

        selectionStore.blockAllApps = false
        // Enforcement layer behind the picker intercept: no UI path may
        // save a selection beyond the plan's entitlements.
        if !premium.isPremium && PremiumStore.exceedsFreeEntitlements(selection) {
            statusMessage = "The free plan blocks 1 individual app — categories need Premium. Upgrade, or trim your selection."
            pendingShieldSave = true
            showPaywall = true
            return
        }

        selectionStore.save(selection)
        selectionStore.parentShieldEnabled = true
        shield.apply(selection)
        do {
            try scheduler.startEnforcement()
            GrowthAnalytics.shared.track(.shieldEnabled)
            statusMessage = "Shield active. Enforcement is handled by the system — force-closing the app will not lift it."
        } catch {
            statusMessage = "Shield applied, but enforcement scheduling failed: \(error.localizedDescription)"
        }
    }

    /// One line that localizes any failure: build, shared-storage health,
    /// what's persisted, and the parent's shield intent.
    private var diagnosticsSummary: String {
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "?"
        let groupOK = FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: ReadGateConfig.appGroupID) != nil
        let saved = selectionStore.load()
        let apps = saved?.applicationTokens.count ?? 0
        let cats = saved?.categoryTokens.count ?? 0
        let scope = selectionStore.blockAllApps ? "ALL" : "\(apps) apps/\(cats) cats"
        var line = "Build \(build) · shared storage \(groupOK ? "OK" : "MISSING") · saved \(scope) · intent \(selectionStore.parentShieldEnabled ? "on" : "off")"
        if let expiry = selectionStore.rewardExpiry {
            line += " · window until \(expiry.formatted(date: .omitted, time: .shortened))"
        }
        return line
    }

    private func disableShield() {
        // Record intent FIRST so no in-flight system callback can re-shield.
        selectionStore.parentShieldEnabled = false
        selectionStore.rewardExpiry = nil
        shield.liftShield()
        scheduler.stopAllMonitoring()   // includes the daily enforcement schedule
        UnlockLiveActivity.endAll()
        statusMessage = "Shield disabled. Blocked apps are available again."
    }
}
