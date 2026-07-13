//
//  PremiumStore.swift
//  ReadGate — App target
//
//  StoreKit 2 wrapper for ReadGate Premium.
//  Free tier: block 1 app, Pre-Primer words only.
//  Premium: unlimited apps/categories + all problem types.
//  Product IDs match App Store Connect exactly.
//

import StoreKit
import SwiftUI
import FamilyControls

@MainActor
final class PremiumStore: ObservableObject {
    static let productIDs = [
        "com.fortuna.readgate.premium.monthly",
        "com.fortuna.readgate.premium.yearly",
        "com.fortuna.readgate.lifetime",
    ]

    /// Items (apps + categories + domains) a free account may block.
    static let freeBlockLimit = 1

    /// Single source of truth for the free plan's blocking entitlements:
    /// exactly one INDIVIDUAL app. Categories and web domains are Premium —
    /// one category token ("Games") can contain hundreds of apps, so counting
    /// it as "1 item" would hand out Premium-scale blocking for free.
    static func exceedsFreeEntitlements(_ selection: FamilyActivitySelection) -> Bool {
        selection.applicationTokens.count > freeBlockLimit
            || !selection.categoryTokens.isEmpty
            || !selection.webDomainTokens.isEmpty
    }

    @Published private(set) var products: [Product] = []
    @Published private(set) var isPremium = false
    @Published private(set) var purchaseInFlight = false
    /// Surfaced on the paywall so a failed/pending purchase is never silent
    /// (App Review rejection 2.1(b): "no action was generated after purchase").
    @Published var purchaseMessage: String?

    /// True once a purchase succeeded this session. Guards against
    /// `Transaction.currentEntitlements` lagging behind a just-completed
    /// purchase (seen in the sandbox/review environment), which would
    /// otherwise flip `isPremium` back to false and strand the user
    /// at the paywall.
    private var purchasedThisSession = false

    private var updatesTask: Task<Void, Never>?

    init() {
        updatesTask = Task { await listenForTransactions() }
        Task {
            await loadProducts()
            await refreshEntitlements()
        }
    }

    deinit { updatesTask?.cancel() }

    /// Free accounts get the Pre-Primer list; Premium unlocks all lists.
    func allows(_ level: SightWordLevel) -> Bool {
        isPremium || level == .prePrimer
    }

    func loadProducts() async {
        let loaded = (try? await Product.products(for: Self.productIDs)) ?? []
        products = loaded.sorted { $0.price < $1.price }
    }

    func refreshEntitlements() async {
        var premium = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               Self.productIDs.contains(transaction.productID),
               transaction.revocationDate == nil {
                premium = true
            }
        }
        // Never revoke mid-session right after a successful purchase —
        // currentEntitlements can lag in the sandbox/review environment.
        isPremium = premium || purchasedThisSession
    }

    func purchase(_ product: Product) async {
        purchaseInFlight = true
        purchaseMessage = nil
        defer { purchaseInFlight = false }

        let result: Product.PurchaseResult
        do {
            result = try await product.purchase()
        } catch {
            purchaseMessage = "Purchase couldn't be completed: \(error.localizedDescription)"
            return
        }

        switch result {
        case .success(let verification):
            // Unwrap BOTH verification cases. The customer has been charged
            // either way; withholding the unlock on `.unverified` is exactly
            // the "stuck at paywall" failure App Review rejected.
            let transaction: StoreKit.Transaction
            switch verification {
            case .verified(let t):        transaction = t
            case .unverified(let t, _):   transaction = t
            }
            if Self.productIDs.contains(transaction.productID),
               transaction.revocationDate == nil {
                purchasedThisSession = true
                isPremium = true          // deliver content immediately
                // Growth: on-device counter only, nothing leaves the phone.
                if transaction.productID.hasSuffix(".yearly") {
                    GrowthAnalytics.shared.track(.purchaseYearly)
                } else if transaction.productID.hasSuffix(".monthly") {
                    GrowthAnalytics.shared.track(.purchaseMonthly)
                } else {
                    GrowthAnalytics.shared.track(.purchaseLifetime)
                }
            }
            await transaction.finish()
            await refreshEntitlements()   // reconcile in the background

        case .pending:
            purchaseMessage = "Your purchase is pending approval (Ask to Buy). Premium unlocks automatically once it's approved."

        case .userCancelled:
            break

        @unknown default:
            purchaseMessage = "The App Store returned an unexpected result. If you were charged, tap Restore Purchases."
        }
    }

    func restore() async {
        GrowthAnalytics.shared.track(.restorePurchase)
        try? await AppStore.sync()
        await refreshEntitlements()
    }

    private func listenForTransactions() async {
        for await result in Transaction.updates {
            if case .verified(let transaction) = result {
                if Self.productIDs.contains(transaction.productID),
                   transaction.revocationDate == nil {
                    purchasedThisSession = true
                    isPremium = true
                }
                await transaction.finish()
                await refreshEntitlements()
            }
        }
    }
}

// MARK: - Paywall

struct PaywallView: View {
    @ObservedObject var store: PremiumStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
            VStack(spacing: 18) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 38, weight: .medium))
                    .foregroundStyle(.white)
                    .padding(20)
                    .background(
                        Circle()
                            .fill(SPTheme.purpleGradient)
                            .shadow(color: SPTheme.purple.opacity(0.35), radius: 14, y: 7)
                    )

                Text("SmartyPass Premium")
                    .font(.system(.title, design: .rounded).bold())

                VStack(alignment: .leading, spacing: 10) {
                    benefit("Block unlimited apps and categories")
                    benefit("All sight-word lists, Pre-K through 3rd grade")
                    benefit("One subscription covers the whole family")
                }
                .padding(.vertical, 4)

                if store.products.isEmpty {
                    Text("Plans are loading… check your connection if this persists.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                } else {
                    // Growth: every plan unlocks identical features — say so,
                    // or the three buttons read as three different tiers.
                    Text("Every plan unlocks all of Premium. Just pick how you'd like to pay.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)

                    // Growth: yearly first (anchor), then lifetime, then monthly.
                    // Ascending-price order buried the best-value plan last.
                    ForEach(displayProducts, id: \.id) { product in
                        Button {
                            Task {
                                await store.purchase(product)
                                if store.isPremium { dismiss() }
                            }
                        } label: {
                            VStack(spacing: 2) {
                                Text(planTitle(for: product)).font(.headline)
                                Text(priceLine(for: product)).font(.subheadline)
                                if let detail = planDetail(for: product) {
                                    Text(detail).font(.caption)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 4)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(store.purchaseInFlight)
                    }
                }

                if let message = store.purchaseMessage {
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(.orange)
                        .multilineTextAlignment(.center)
                }

                Button("Restore Purchases") {
                    Task {
                        await store.restore()
                        if store.isPremium { dismiss() }
                    }
                }
                .font(.footnote)

                // MARK: Auto-renew disclosure + required legal links (Guideline 3.1.2)
                Text("Subscriptions renew automatically unless canceled at least 24 hours before the end of the current period. Manage or cancel in your App Store account settings. Payment is charged to your Apple ID at confirmation of purchase.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.top, 4)

                HStack(spacing: 16) {
                    Link("Privacy Policy",
                         destination: URL(string: "https://ejfortuna7.github.io/smartypass/privacy")!)
                    Link("Terms of Use (EULA)",
                         destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
                }
                .font(.caption)
            }
            .padding()
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .onAppear {
                // Growth: on-device funnel counter (paywall exposure).
                GrowthAnalytics.shared.track(.paywallView)
            }
        }
    }

    /// Yearly (anchor) → lifetime → monthly.
    private var displayProducts: [Product] {
        store.products.sorted { displayRank($0) < displayRank($1) }
    }

    private func displayRank(_ product: Product) -> Int {
        if product.id.hasSuffix(".yearly") { return 0 }
        if product.id.hasSuffix(".lifetime") { return 1 }
        return 2
    }

    private func benefit(_ text: String) -> some View {
        Label {
            Text(text)
        } icon: {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
        }
        .font(.subheadline)
    }

    /// Plain-language plan names — three payment schedules, not three tiers.
    /// (Independent of ASC display names, which are queued for rename.)
    private func planTitle(for product: Product) -> String {
        if product.id.hasSuffix(".yearly") { return "Annual — Best Value" }
        if product.id.hasSuffix(".monthly") { return "Monthly" }
        return "Lifetime"
    }

    /// Price WITH its billing period — "$4.99 / month", never a bare "$4.99".
    /// Trials spelled out: "7 days free, then $29.99 / year".
    private func priceLine(for product: Product) -> String {
        guard let sub = product.subscription else {
            return "\(product.displayPrice) once"
        }
        let unit: String
        switch sub.subscriptionPeriod.unit {
        case .year: unit = "year"
        case .month: unit = "month"
        case .week: unit = "week"
        case .day: unit = "day"
        @unknown default: unit = ""
        }
        let base = "\(product.displayPrice) / \(unit)"
        if let intro = sub.introductoryOffer, intro.paymentMode == .freeTrial {
            let p = intro.period
            let days: Int
            switch p.unit {
            case .day: days = p.value
            case .week: days = p.value * 7
            case .month: days = p.value * 30
            case .year: days = p.value * 365
            @unknown default: days = p.value
            }
            return "\(days) days free, then \(base)"
        }
        return base
    }

    /// One clarifying line per plan — answers "why this one?" and "when does it end?"
    private func planDetail(for product: Product) -> String? {
        if product.id.hasSuffix(".yearly") {
            let perMonth = (product.price / 12).formatted(product.priceFormatStyle)
            return "About \(perMonth)/month · cancel anytime during the free week and pay nothing"
        }
        if product.id.hasSuffix(".monthly") {
            return "Renews monthly · cancel anytime"
        }
        return "Pay once, keep Premium forever — no renewals"
    }
}
