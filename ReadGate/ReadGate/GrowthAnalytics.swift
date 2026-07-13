//
//  GrowthAnalytics.swift
//  ReadGate — App target (growth-plan branch)
//
//  Privacy-preserving funnel counters. Consistent with the App Store
//  privacy label ("Data Not Collected"): counts live in UserDefaults on
//  the device only — nothing leaves the phone. No IDFA, no network, no SDK.
//  View the numbers in Parent Settings → Diagnostics.
//

import Foundation

enum FunnelEvent: String, CaseIterable {
    case shieldEnabled = "shield_enabled"        // parent finished setup
    case unlockEarned = "unlock_earned"          // child completed a streak
    case unlockFailed = "unlock_failed"          // grantUnlock threw
    case paywallView = "paywall_view"
    case purchaseMonthly = "purchase_monthly"
    case purchaseYearly = "purchase_yearly"
    case purchaseLifetime = "purchase_lifetime"
    case restorePurchase = "restore_purchase"
    case reviewPromptShown = "review_prompt_shown"
    case feedbackNegative = "feedback_negative"
}

final class GrowthAnalytics {
    static let shared = GrowthAnalytics()
    private init() {}

    private let defaults = UserDefaults.standard
    private let prefix = "growth.count."

    func track(_ event: FunnelEvent) {
        defaults.set(count(of: event) + 1, forKey: prefix + event.rawValue)
    }

    func count(of event: FunnelEvent) -> Int {
        defaults.integer(forKey: prefix + event.rawValue)
    }

    /// One line for the Diagnostics section.
    var diagnosticsLine: String {
        "Growth: setup \(count(of: .shieldEnabled)) · unlocks \(count(of: .unlockEarned)) · paywall \(count(of: .paywallView)) · buys \(count(of: .purchaseMonthly) + count(of: .purchaseYearly) + count(of: .purchaseLifetime))"
    }
}
