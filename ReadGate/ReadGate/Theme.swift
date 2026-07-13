//
//  Theme.swift
//  ReadGate — App target (growth-plan branch)
//
//  SmartyPass brand palette + shared visual language, anchored to the app
//  icon (purple shield, gold lock/key) plus the established green used for
//  child success. Pure styling — no logic.
//

import SwiftUI

enum SPTheme {
    /// Brand purple pulled from the app icon's shield.
    static let purple = Color(red: 0.58, green: 0.36, blue: 0.83)
    static let purpleDeep = Color(red: 0.42, green: 0.24, blue: 0.66)
    /// Icon's gold lock — reserved for celebratory accents.
    static let gold = Color(red: 1.00, green: 0.72, blue: 0.20)
    /// Readable deep green for word-card text (green-500 is too light on white).
    static let greenDeep = Color(red: 0.09, green: 0.46, blue: 0.27)

    /// Soft page wash used behind full screens — subtle in light AND dark mode.
    static var page: LinearGradient {
        LinearGradient(colors: [purple.opacity(0.14), .clear],
                       startPoint: .top, endPoint: .bottom)
    }

    static var purpleGradient: LinearGradient {
        LinearGradient(colors: [purple, purpleDeep],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    static var greenGradient: LinearGradient {
        LinearGradient(colors: [.green, .mint],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

/// Soft elevated card — one shadow language across the app.
struct SPCard: ViewModifier {
    var cornerRadius: CGFloat = 20
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color(.secondarySystemGroupedBackground))
                    .shadow(color: .black.opacity(0.08), radius: 10, y: 4)
            )
    }
}

extension View {
    func spCard(cornerRadius: CGFloat = 20) -> some View {
        modifier(SPCard(cornerRadius: cornerRadius))
    }
}
