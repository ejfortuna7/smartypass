//
//  ReadGateShared.swift
//  ReadGate — Shared logic (Simulator-demoable copy)
//
//  Identical architecture to Shared/ReadGateShared.swift, with
//  targetEnvironment(simulator) fallbacks: Simulator has no App Group
//  entitlement, no functional ManagedSettings, and no DeviceActivity.
//

import Foundation
import CryptoKit
import FamilyControls
import ManagedSettings
import DeviceActivity

// MARK: - Constants

public enum ReadGateConfig {
    public static let appGroupID = "group.com.fortuna.readgate"
    public static let storeName = ManagedSettingsStore.Name("com.fortuna.readgate.shield")

    public enum Keys {
        public static let selection = "readgate.familyActivitySelection"
        public static let shieldActive = "readgate.shieldActive"
        public static let rewardExpiry = "readgate.rewardExpiry"
        public static let unlockMinutes = "readgate.unlockMinutes"
        public static let requiredStreak = "readgate.requiredStreak"
        public static let operations = "readgate.operations"
        public static let difficulty = "readgate.difficulty"
        public static let parentPINHash = "readgate.parentPINHash"
        public static let lastMonitorEvent = "readgate.lastMonitorEvent"
        public static let parentShieldEnabled = "readgate.parentShieldEnabled"
        public static let blockAllApps = "readgate.blockAllApps"
        public static let lastActivityEvent = "readgate.lastActivityEvent"
        public static let lastShieldEvent = "readgate.lastShieldEvent"
        public static let recoveryCode = "readgate.recoveryCode"
    }

    /// Parent-selectable unlock durations. DeviceActivitySchedule enforces
    /// a 15-minute minimum interval, so no option may go below 15.
    public static let unlockDurationOptions = [15, 30, 45, 60, 90, 120]
    public static let defaultUnlockMinutes = 30

    /// Parent-selectable consecutive-correct streak lengths.
    public static let streakOptions = [5, 10, 15, 20]
    public static let defaultRequiredStreak = 10
}

/// Dolch sight-word lists a parent can enable — configured per device,
/// so each child's device carries its own set.
public enum SightWordLevel: String, CaseIterable, Codable {
    case prePrimer, primer, grade1, grade2, grade3

    public var displayName: String {
        switch self {
        case .prePrimer: return "Pre-K (Pre-Primer)"
        case .primer: return "Kindergarten (Primer)"
        case .grade1: return "1st Grade"
        case .grade2: return "2nd Grade"
        case .grade3: return "3rd Grade"
        }
    }

    public var symbol: String {
        switch self {
        case .prePrimer: return "🐣"
        case .primer: return "🌱"
        case .grade1: return "1️⃣"
        case .grade2: return "2️⃣"
        case .grade3: return "3️⃣"
        }
    }
}

/// Parent-selected difficulty. Every level is solvable mentally —
/// no pencil and paper required.
public enum ProblemDifficulty: String, CaseIterable, Codable {
    case easy, medium, hard

    public var displayName: String {
        switch self {
        case .easy: return "Easy"
        case .medium: return "Medium"
        case .hard: return "Hard"
        }
    }

    public var detail: String {
        switch self {
        case .easy: return "Choices look clearly different from each other"
        case .medium: return "Some look-alike words mixed in"
        case .hard: return "Tricky look-alikes (was/saw, there/their)"
        }
    }
}

public extension DeviceActivityName {
    static let enforcement = DeviceActivityName("readgate.enforcement")
    static let rewardWindow = DeviceActivityName("readgate.rewardWindow")
    /// Belt-and-braces re-lock: a second one-shot activity that STARTS at
    /// reward expiry, so the shield is re-asserted from intervalDidStart
    /// even if rewardWindow's intervalDidEnd is never delivered.
    static let relock = DeviceActivityName("readgate.relock")
}

// MARK: - Selection persistence

public struct SelectionStore {
    private let defaults: UserDefaults

    public init() {
        // Fall back to .standard when the App Group isn't configured
        // (e.g. Simulator demo builds without entitlements).
        defaults = UserDefaults(suiteName: ReadGateConfig.appGroupID) ?? .standard
    }

    public func save(_ selection: FamilyActivitySelection) {
        guard let data = try? JSONEncoder().encode(selection) else { return }
        defaults.set(data, forKey: ReadGateConfig.Keys.selection)
    }

    public func load() -> FamilyActivitySelection? {
        guard let data = defaults.data(forKey: ReadGateConfig.Keys.selection) else { return nil }
        return try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)
    }

    public var isShieldActive: Bool {
        get { defaults.bool(forKey: ReadGateConfig.Keys.shieldActive) }
        nonmutating set { defaults.set(newValue, forKey: ReadGateConfig.Keys.shieldActive) }
    }

    public var rewardExpiry: Date? {
        get { defaults.object(forKey: ReadGateConfig.Keys.rewardExpiry) as? Date }
        nonmutating set { defaults.set(newValue, forKey: ReadGateConfig.Keys.rewardExpiry) }
    }

    /// The PARENT'S INTENT: true from "Save & Enable Shield" until
    /// "Disable Shield". Distinct from isShieldActive (which toggles during
    /// reward windows). Every automatic re-shield path checks this, so a
    /// parent's explicit disable can never be overridden by a late callback.
    /// Missing key (legacy installs) falls back to "a selection exists".
    public var parentShieldEnabled: Bool {
        get {
            if defaults.object(forKey: ReadGateConfig.Keys.parentShieldEnabled) == nil {
                return load() != nil
            }
            return defaults.bool(forKey: ReadGateConfig.Keys.parentShieldEnabled)
        }
        nonmutating set { defaults.set(newValue, forKey: ReadGateConfig.Keys.parentShieldEnabled) }
    }

    /// "Block Everything" mode. Apple's picker returns EMPTY token sets for
    /// "All Apps & Categories", so blanket blocking must be tracked as our
    /// own flag and applied with ShieldSettings .all() — never via tokens.
    public var blockAllApps: Bool {
        get { defaults.bool(forKey: ReadGateConfig.Keys.blockAllApps) }
        nonmutating set { defaults.set(newValue, forKey: ReadGateConfig.Keys.blockAllApps) }
    }

    /// Last shield operation (apply/lift/blockAll), with token counts and
    /// which process ran it — the definitive trace for re-lock debugging.
    public var lastShieldEvent: String? {
        get { defaults.string(forKey: ReadGateConfig.Keys.lastShieldEvent) }
        nonmutating set { defaults.set(newValue, forKey: ReadGateConfig.Keys.lastShieldEvent) }
    }

    /// Result of the most recent Live Activity start attempt — surfaced in
    /// Diagnostics because ActivityKit failures are otherwise silent.
    public var lastActivityEvent: String? {
        get { defaults.string(forKey: ReadGateConfig.Keys.lastActivityEvent) }
        nonmutating set { defaults.set(newValue, forKey: ReadGateConfig.Keys.lastActivityEvent) }
    }

    /// Diagnostic breadcrumb written by the monitor extension every time the
    /// system wakes it. Lets the app (and support) verify the extension runs.
    public var lastMonitorEvent: String? {
        get { defaults.string(forKey: ReadGateConfig.Keys.lastMonitorEvent) }
        nonmutating set { defaults.set(newValue, forKey: ReadGateConfig.Keys.lastMonitorEvent) }
    }

    /// Parent-configured unlock window length (minutes). Clamped to the
    /// DeviceActivity 15-minute floor; defaults to 30.
    public var unlockMinutes: Int {
        get {
            let stored = defaults.integer(forKey: ReadGateConfig.Keys.unlockMinutes)
            return stored >= 15 ? stored : ReadGateConfig.defaultUnlockMinutes
        }
        nonmutating set {
            defaults.set(max(15, newValue), forKey: ReadGateConfig.Keys.unlockMinutes)
        }
    }

    /// Parent-enabled word lists. Defaults to Pre-Primer only.
    /// Never returns an empty set — at least one list is always active.
    public var enabledLevels: Set<SightWordLevel> {
        get {
            guard let raw = defaults.stringArray(forKey: ReadGateConfig.Keys.operations) else {
                return [.prePrimer]
            }
            let levels = Set(raw.compactMap(SightWordLevel.init(rawValue:)))
            return levels.isEmpty ? [.prePrimer] : levels
        }
        nonmutating set {
            let levels = newValue.isEmpty ? [.prePrimer] : newValue
            defaults.set(levels.map(\.rawValue), forKey: ReadGateConfig.Keys.operations)
        }
    }

    /// Parent-selected difficulty. Defaults to medium.
    public var difficulty: ProblemDifficulty {
        get {
            guard let raw = defaults.string(forKey: ReadGateConfig.Keys.difficulty),
                  let value = ProblemDifficulty(rawValue: raw) else { return .medium }
            return value
        }
        nonmutating set {
            defaults.set(newValue.rawValue, forKey: ReadGateConfig.Keys.difficulty)
        }
    }

    // MARK: Parent PIN (SHA-256 hash only; the PIN itself is never stored)

    public var hasParentPIN: Bool {
        defaults.string(forKey: ReadGateConfig.Keys.parentPINHash) != nil
    }

    public func setParentPIN(_ pin: String) {
        defaults.set(Self.hash(pin), forKey: ReadGateConfig.Keys.parentPINHash)
    }

    public func validateParentPIN(_ pin: String) -> Bool {
        defaults.string(forKey: ReadGateConfig.Keys.parentPINHash) == Self.hash(pin)
    }

    private static func hash(_ pin: String) -> String {
        SHA256.hash(data: Data(pin.utf8)).map { String(format: "%02x", $0) }.joined()
    }

    /// Used by PIN recovery: after a valid recovery code, the PIN is cleared
    /// so the pad returns to create mode and the parent sets a fresh one.
    public func clearParentPIN() {
        defaults.removeObject(forKey: ReadGateConfig.Keys.parentPINHash)
    }

    // MARK: Recovery code (lets a parent reset a forgotten PIN)

    public var recoveryCode: String? {
        get { defaults.string(forKey: ReadGateConfig.Keys.recoveryCode) }
        nonmutating set { defaults.set(newValue, forKey: ReadGateConfig.Keys.recoveryCode) }
    }

    /// Returns the recovery code, generating one on first use. The alphabet
    /// omits look-alike characters (0/O, 1/I/L) so a hand-copied code always
    /// re-enters cleanly.
    @discardableResult
    public func ensureRecoveryCode() -> String {
        if let code = recoveryCode { return code }
        let alphabet = Array("23456789ABCDEFGHJKMNPQRSTUVWXYZ")
        let code = (0..<2)
            .map { _ in String((0..<4).map { _ in alphabet.randomElement()! }) }
            .joined(separator: "-")
        recoveryCode = code
        return code
    }

    /// Case-insensitive; ignores spaces and dashes.
    public func validateRecoveryCode(_ input: String) -> Bool {
        guard let code = recoveryCode else { return false }
        let normalize: (String) -> String = { $0.uppercased().filter { $0.isLetter || $0.isNumber } }
        return normalize(input) == normalize(code)
    }

    /// Parent-configured consecutive-correct answers required to unlock.
    /// Defaults to 10; clamped to at least 1.
    public var requiredStreak: Int {
        get {
            let stored = defaults.integer(forKey: ReadGateConfig.Keys.requiredStreak)
            return stored >= 1 ? stored : ReadGateConfig.defaultRequiredStreak
        }
        nonmutating set {
            defaults.set(max(1, newValue), forKey: ReadGateConfig.Keys.requiredStreak)
        }
    }
}

// MARK: - Shield controller

public struct ShieldController {
    /// The DEFAULT store — shared between the app and all its extensions
    /// (iOS 16+), and the store used by every confirmed-working re-lock
    /// implementation. Named stores added no value here and were the one
    /// structural difference from Apple's reference pattern.
    private let store = ManagedSettingsStore()
    /// Legacy named store from earlier builds — cleared on every lift so no
    /// stale shield from an old build can linger.
    private let legacyStore = ManagedSettingsStore(named: ReadGateConfig.storeName)
    private let selectionStore = SelectionStore()

    public init() {}

    private static var processTag: String {
        Bundle.main.bundlePath.hasSuffix(".appex") ? "ext" : "app"
    }

    private func trace(_ what: String) {
        let stamp = Date().formatted(date: .omitted, time: .standard)
        selectionStore.lastShieldEvent = "\(what) [\(Self.processTag)] @ \(stamp)"
    }

    public func applyStoredShield() {
        // Respect the parent's explicit choice: if they disabled the shield,
        // no automatic path (midnight rollover, reward expiry, app failsafe)
        // may silently re-enable it.
        guard selectionStore.parentShieldEnabled else {
            trace("apply skipped — intent off")
            return
        }
        if selectionStore.blockAllApps {
            applyBlockAll()
        } else if let selection = selectionStore.load() {
            apply(selection)
        } else {
            trace("apply FAILED — no stored selection")
        }
    }

    /// Blanket shield — blocks every app and website category. This is the
    /// only correct way to implement "block everything"; token-based
    /// shielding can't express it.
    public func applyBlockAll() {
        store.shield.applicationCategories = .all()
        store.shield.webDomainCategories = .all()
        store.shield.applications = nil
        store.shield.webDomains = nil
        selectionStore.isShieldActive = true
        trace("blockAll applied")
    }

    public func apply(_ selection: FamilyActivitySelection) {
        store.shield.applications = selection.applicationTokens.isEmpty
            ? nil : selection.applicationTokens
        store.shield.applicationCategories = selection.categoryTokens.isEmpty
            ? nil : .specific(selection.categoryTokens)
        store.shield.webDomains = selection.webDomainTokens.isEmpty
            ? nil : selection.webDomainTokens
        selectionStore.isShieldActive = true
        trace("applied \(selection.applicationTokens.count)a/\(selection.categoryTokens.count)c")
    }

    public func liftShield() {
        for s in [store, legacyStore] {
            s.shield.applications = nil
            s.shield.applicationCategories = nil
            s.shield.webDomains = nil
            s.shield.webDomainCategories = nil
        }
        selectionStore.isShieldActive = false
        trace("lifted")
    }
}

// MARK: - Unlock scheduler

public struct UnlockScheduler {
    private let center = DeviceActivityCenter()
    private let shield = ShieldController()
    private let selectionStore = SelectionStore()

    public init() {}

    public func startEnforcement() throws {
        #if targetEnvironment(simulator)
        return // DeviceActivity unavailable in Simulator
        #else
        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: 0, minute: 0),
            intervalEnd: DateComponents(hour: 23, minute: 59),
            repeats: true
        )
        try center.startMonitoring(.enforcement, during: schedule)
        #endif
    }

    public func grantUnlock(minutes: Int? = nil) throws {
        let duration = minutes ?? selectionStore.unlockMinutes
        let calendar = Calendar.current
        let start = Date()
        let end = calendar.date(byAdding: .minute, value: duration, to: start)!

        #if targetEnvironment(simulator)
        // Simulator demo: record the window; on device the system extension
        // re-locks via DeviceActivity.
        selectionStore.rewardExpiry = end
        shield.liftShield()
        #else
        // Clear any stale windows first — startMonitoring an already-active
        // activity name can fail silently otherwise.
        center.stopMonitoring([.rewardWindow, .relock])

        let components: Set<Calendar.Component> = [.year, .month, .day, .hour, .minute, .second]
        let schedule = DeviceActivitySchedule(
            intervalStart: calendar.dateComponents(components, from: start),
            intervalEnd: calendar.dateComponents(components, from: end),
            repeats: false
        )
        // Schedule the re-lock FIRST; lift only after the system accepts it.
        try center.startMonitoring(.rewardWindow, during: schedule)

        // Redundant re-lock: a second activity STARTING at expiry. The shield
        // is re-asserted from its intervalDidStart — an independent code path
        // in case rewardWindow's intervalDidEnd is dropped by the system.
        let relockEnd = calendar.date(byAdding: .minute, value: 16, to: end)!
        let relockSchedule = DeviceActivitySchedule(
            intervalStart: calendar.dateComponents(components, from: end),
            intervalEnd: calendar.dateComponents(components, from: relockEnd),
            repeats: false
        )
        try? center.startMonitoring(.relock, during: relockSchedule)

        selectionStore.rewardExpiry = end
        shield.liftShield()
        #endif
    }

    public func stopRewardMonitoring() {
        center.stopMonitoring([.rewardWindow, .relock])
    }

    /// Full teardown for "Disable Shield" — without stopping the repeating
    /// enforcement activity, the extension would re-apply the shield at the
    /// next midnight rollover.
    public func stopAllMonitoring() {
        center.stopMonitoring([.enforcement, .rewardWindow, .relock])
    }
}
