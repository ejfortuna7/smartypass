//
//  ParentGateView.swift
//  MathGate — App target
//
//  PIN gate protecting parent settings. Biometrics are deliberately NOT
//  used: on the child's device, Face ID is the child's face. A 4-digit
//  PIN only the parent knows is the correct gate here. Only a SHA-256
//  hash is persisted. The gate re-locks whenever the view disappears
//  (tab switch, backgrounding).
//

import SwiftUI

struct ParentGateView<Content: View>: View {
    @ViewBuilder let content: () -> Content
    @State private var unlocked = false

    var body: some View {
        Group {
            if unlocked {
                content()
            } else {
                ParentPINPad { unlocked = true }
            }
        }
        .onDisappear { unlocked = false }
    }
}

struct ParentPINPad: View {
    let onUnlock: () -> Void

    private let selectionStore = SelectionStore()
    private static let pinLength = 4

    @State private var entry = ""
    @State private var firstEntry: String?
    @State private var message: String?

    private var isCreating: Bool { !selectionStore.hasParentPIN }

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "lock.shield")
                .font(.system(size: 40))
                .foregroundStyle(.tint)

            Text(title)
                .font(.title3.bold())

            HStack(spacing: 16) {
                ForEach(0..<Self.pinLength, id: \.self) { index in
                    Circle()
                        .strokeBorder(.secondary, lineWidth: 1.5)
                        .background(Circle().fill(index < entry.count ? Color.accentColor : .clear))
                        .frame(width: 16, height: 16)
                }
            }

            if let message {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }

            keypad
        }
        .padding()
        .navigationTitle("Parent Access")
    }

    private var title: String {
        if isCreating {
            return firstEntry == nil ? "Create a parent PIN" : "Re-enter to confirm"
        }
        return "Enter parent PIN"
    }

    private var keypad: some View {
        VStack(spacing: 12) {
            ForEach([[1, 2, 3], [4, 5, 6], [7, 8, 9]], id: \.self) { row in
                HStack(spacing: 12) {
                    ForEach(row, id: \.self) { digit in key(digit) }
                }
            }
            HStack(spacing: 12) {
                Color.clear.frame(width: 72, height: 56)
                key(0)
                Button {
                    entry = String(entry.dropLast())
                } label: {
                    Image(systemName: "delete.left")
                        .frame(width: 72, height: 56)
                }
                .buttonStyle(.bordered)
            }
        }
    }

    private func key(_ digit: Int) -> some View {
        Button {
            tap(digit)
        } label: {
            Text("\(digit)")
                .font(.title2)
                .frame(width: 72, height: 56)
        }
        .buttonStyle(.bordered)
    }

    private func tap(_ digit: Int) {
        guard entry.count < Self.pinLength else { return }
        entry.append(String(digit))
        guard entry.count == Self.pinLength else { return }

        if isCreating {
            if let first = firstEntry {
                if entry == first {
                    selectionStore.setParentPIN(entry)
                    onUnlock()
                } else {
                    message = "PINs didn't match — start over"
                    firstEntry = nil
                }
            } else {
                firstEntry = entry
                message = nil
            }
            entry = ""
        } else if selectionStore.validateParentPIN(entry) {
            onUnlock()
        } else {
            message = "Wrong PIN"
            entry = ""
        }
    }
}
