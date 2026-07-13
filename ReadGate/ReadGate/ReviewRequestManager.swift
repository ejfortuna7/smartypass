//
//  ReviewRequestManager.swift
//  ReadGate — App target (growth-plan branch)
//
//  Requests an App Store rating at the moment of peak PARENT satisfaction.
//  On this app the child does the unlocking, so the prompt never fires in
//  the child-facing challenge view — child unlocks are counted as evidence
//  the product is working, and the prompt itself fires only inside the
//  PIN-gated Parent Settings screen (a parent is provably holding the phone).
//
//  Rules enforced:
//   - Only after ≥5 successful child unlocks (the product has visibly worked).
//   - Never within 7 days of a failure/negative feedback.
//   - Max 3 attempts per rolling 365 days (Apple's own cap), ≥60 days apart.
//   - Never twice on the same app version. Never at launch.
//

import Foundation
import StoreKit
import UIKit

final class ReviewRequestManager {
    static let shared = ReviewRequestManager()
    private init() {}

    // MARK: Tunables
    private let minUnlocksBeforePrompt = 5
    private let frustrationCooldownDays = 7
    private let minDaysBetweenPrompts = 60
    private let maxPromptsPerYear = 3

    private enum Key {
        static let lastFrustrationAt = "rrm.lastFrustrationAt"
        static let promptDates = "rrm.promptDates"
        static let lastPromptedVersion = "rrm.lastPromptedVersion"
    }

    private let defaults = UserDefaults.standard

    // MARK: Public API

    /// Called from the child challenge on every successful unlock.
    /// (Counting only — never prompts here.)
    func recordSuccess() { /* success count comes from GrowthAnalytics */ }

    /// Call on unlock failures or negative in-app feedback.
    func recordFrustration() {
        defaults.set(Date().timeIntervalSince1970, forKey: Key.lastFrustrationAt)
    }

    /// Call ONLY from parent-gated UI (Parent Settings onAppear).
    @MainActor
    func requestReviewIfAppropriate() {
        guard shouldPrompt else { return }
        guard let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive }) else { return }

        SKStoreReviewController.requestReview(in: scene)
        markPrompted()
        GrowthAnalytics.shared.track(.reviewPromptShown)
    }

    // MARK: Decision logic

    private var shouldPrompt: Bool {
        guard GrowthAnalytics.shared.count(of: .unlockEarned) >= minUnlocksBeforePrompt else { return false }

        if let last = lastFrustrationDate, daysSince(last) < frustrationCooldownDays { return false }
        if defaults.string(forKey: Key.lastPromptedVersion) == appVersion { return false }

        let recent = promptDates.filter { daysSince($0) < 365 }
        guard recent.count < maxPromptsPerYear else { return false }
        if let mostRecent = recent.max(), daysSince(mostRecent) < minDaysBetweenPrompts { return false }
        return true
    }

    private func markPrompted() {
        let dates = promptDates + [Date()]
        defaults.set(dates.map(\.timeIntervalSince1970), forKey: Key.promptDates)
        defaults.set(appVersion, forKey: Key.lastPromptedVersion)
    }

    // MARK: Helpers

    private var lastFrustrationDate: Date? {
        let t = defaults.double(forKey: Key.lastFrustrationAt)
        return t > 0 ? Date(timeIntervalSince1970: t) : nil
    }

    private var promptDates: [Date] {
        (defaults.array(forKey: Key.promptDates) as? [TimeInterval] ?? [])
            .map(Date.init(timeIntervalSince1970:))
    }

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0"
    }

    private func daysSince(_ date: Date) -> Int {
        Calendar.current.dateComponents([.day], from: date, to: Date()).day ?? 0
    }
}
