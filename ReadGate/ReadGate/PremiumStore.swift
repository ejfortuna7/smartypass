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
                    .font(.system(size: 44))
                    .foregroundStyle(.tint)

                Text("SmartyPass Premium")
                    .font(.title.bold())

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
                    ForEach(store.products, id: \.id) { product in
                        Button {
                            Task {
                                await store.purchase(product)
                                if store.isPremium { dismiss() }
                            }
                        } label: {
                            VStack(spacing: 2) {
                                Text(product.displayName).font(.headline)
                                Text(priceLine(for: product)).font(.subheadline)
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
        }
    }

    private func benefit(_ text: String) -> some View {
        Label(text, systemImage: "checkmark.circle.fill")
            .font(.subheadline)
    }

    /// "$29.99 · 7-day free trial" when an intro offer exists, else the price.
    private func priceLine(for product: Product) -> String {
        if let intro = product.subscription?.introductoryOffer,
           intro.paymentMode == .freeTrial {
            let p = intro.period
            let unit: String
            switch p.unit {
            case .day: unit = p.value == 1 ? "day" : "\(p.value)-day"
            case .week: unit = p.value == 1 ? "week" : "\(p.value)-week"
            case .month: unit = p.value == 1 ? "month" : "\(p.value)-month"
            case .year: unit = p.value == 1 ? "year" : "\(p.value)-year"
            @unknown default: unit = ""
            }
            let trial = p.unit == .week && p.value == 1 ? "7-day" : unit
            return "\(product.displayPrice) · \(trial) free trial"
        }
        return product.displayPrice
    }
}
