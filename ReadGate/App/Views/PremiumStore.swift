//
//  PremiumStore.swift
//  MathGate — App target
//
//  StoreKit 2 wrapper for MathGate Premium.
//  Free tier: block 1 app, multiplication only.
//  Premium: unlimited apps/categories + all problem types.
//  Product IDs match App Store Connect exactly.
//

import StoreKit
import SwiftUI

@MainActor
final class PremiumStore: ObservableObject {
    static let productIDs = [
        "com.fortuna.mathgate.premium.monthly",
        "com.fortuna.mathgate.premium.yearly",
        "com.fortuna.mathgate.lifetime",
    ]

    /// Items (apps + categories + domains) a free account may block.
    static let freeBlockLimit = 1

    @Published private(set) var products: [Product] = []
    @Published private(set) var isPremium = false
    @Published private(set) var purchaseInFlight = false

    private var updatesTask: Task<Void, Never>?

    init() {
        updatesTask = Task { await listenForTransactions() }
        Task {
            await loadProducts()
            await refreshEntitlements()
        }
    }

    deinit { updatesTask?.cancel() }

    /// Free accounts get multiplication; Premium unlocks all operations.
    func allows(_ operation: MathOperation) -> Bool {
        isPremium || operation == .multiplication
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
        isPremium = premium
    }

    func purchase(_ product: Product) async {
        purchaseInFlight = true
        defer { purchaseInFlight = false }

        guard let result = try? await product.purchase() else { return }
        if case .success(let verification) = result,
           case .verified(let transaction) = verification {
            await transaction.finish()
            await refreshEntitlements()
        }
    }

    func restore() async {
        try? await AppStore.sync()
        await refreshEntitlements()
    }

    private func listenForTransactions() async {
        for await result in Transaction.updates {
            if case .verified(let transaction) = result {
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
            VStack(spacing: 18) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(.tint)

                Text("MathGate Premium")
                    .font(.title.bold())

                VStack(alignment: .leading, spacing: 10) {
                    benefit("Block unlimited apps and categories")
                    benefit("All four problem types, every difficulty")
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
                                Text(product.displayPrice).font(.subheadline)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 4)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(store.purchaseInFlight)
                    }
                }

                Button("Restore Purchases") {
                    Task {
                        await store.restore()
                        if store.isPremium { dismiss() }
                    }
                }
                .font(.footnote)
            }
            .padding()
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
}
