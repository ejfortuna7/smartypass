//
//  ParentGateView.swift
//  ReadGate — App target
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
    /// One fixed size for every key AND the bottom-row spacer — alignment
    /// is geometric, not dependent on a button style's internal padding.
    private static let keySize: CGFloat = 76

    @State private var entry = ""
    @State private var firstEntry: String?
    @State private var message: String?
    /// Set right after a PIN is created — shows the write-this-down screen.
    @State private var newRecoveryCode: String?
    @State private var showRecoverySheet = false
    @State private var recoveryEntry = ""
    @State private var recoveryMessage: String?

    private var isCreating: Bool { !selectionStore.hasParentPIN }

    var body: some View {
        if let code = newRecoveryCode {
            recoveryCodeView(code)
        } else {
            pinPad
        }
    }

    private var pinPad: some View {
        VStack(spacing: 24) {
            Image(systemName: "lock.shield")
                .font(.system(size: 32, weight: .medium))
                .foregroundStyle(.tint)
                .padding(18)
                .background(Circle().fill(Color.accentColor.opacity(0.1)))

            Text(title)
                .font(.system(.title3, design: .rounded).bold())

            HStack(spacing: 16) {
                ForEach(0..<Self.pinLength, id: \.self) { index in
                    Circle()
                        .strokeBorder(index < entry.count ? Color.accentColor : .secondary.opacity(0.5),
                                      lineWidth: 1.5)
                        .background(Circle().fill(index < entry.count ? Color.accentColor : .clear))
                        .frame(width: 15, height: 15)
                        .scaleEffect(index < entry.count ? 1.15 : 1)
                }
            }
            .animation(.spring(duration: 0.2), value: entry.count)

            if let message {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }

            keypad

            if !isCreating {
                Button("Forgot PIN?") {
                    recoveryEntry = ""
                    recoveryMessage = nil
                    showRecoverySheet = true
                }
                .font(.footnote)
            }
        }
        .padding()
        .navigationTitle("Parent Access")
        .sheet(isPresented: $showRecoverySheet) { recoverySheet }
    }

    /// Shown once, immediately after a PIN is created.
    private func recoveryCodeView(_ code: String) -> some View {
        VStack(spacing: 20) {
            Image(systemName: "key.horizontal")
                .font(.system(size: 40))
                .foregroundStyle(.tint)

            Text("Your recovery code")
                .font(.title3.bold())

            Text(code)
                .font(.system(.title, design: .monospaced).bold())
                .padding(.vertical, 10)
                .padding(.horizontal, 20)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color.accentColor.opacity(0.12)))

            Text("Write this down somewhere your child won't find it. If you ever forget your PIN, this code is the only way back in. You can also view it later in Parent Settings.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Button {
                newRecoveryCode = nil
                onUnlock()
            } label: {
                Text("I wrote it down — continue")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .padding(.horizontal)
        }
        .padding()
    }

    private var recoverySheet: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Enter your recovery code")
                    .font(.title3.bold())
                Text("It was shown when you created your PIN (format ABCD-EFGH) and is also in Parent Settings. Entering it correctly lets you create a new PIN.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                TextField("XXXX-XXXX", text: $recoveryEntry)
                    .font(.system(.title3, design: .monospaced))
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .multilineTextAlignment(.center)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal)

                if let recoveryMessage {
                    Text(recoveryMessage)
                        .font(.footnote)
                        .foregroundStyle(.red)
                }

                Button {
                    verifyRecoveryCode()
                } label: {
                    Text("Verify")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(recoveryEntry.isEmpty)
                .padding(.horizontal)

                Spacer()
            }
            .padding(.top, 28)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showRecoverySheet = false }
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func verifyRecoveryCode() {
        guard selectionStore.recoveryCode != nil else {
            recoveryMessage = "No recovery code exists on this device yet."
            return
        }
        if selectionStore.validateRecoveryCode(recoveryEntry) {
            selectionStore.clearParentPIN()
            showRecoverySheet = false
            entry = ""
            firstEntry = nil
            message = "Code accepted — create a new PIN"
        } else {
            recoveryMessage = "That code doesn't match."
            recoveryEntry = ""
        }
    }

    private var title: String {
        if isCreating {
            return firstEntry == nil ? "Create a parent PIN" : "Re-enter to confirm"
        }
        return "Enter parent PIN"
    }

    private var keypad: some View {
        VStack(spacing: 14) {
            ForEach([[1, 2, 3], [4, 5, 6], [7, 8, 9]], id: \.self) { row in
                HStack(spacing: 14) {
                    ForEach(row, id: \.self) { digit in key(digit) }
                }
            }
            HStack(spacing: 14) {
                // Same fixed size as a key, so 0 sits exactly under 8.
                Color.clear.frame(width: Self.keySize, height: Self.keySize)
                key(0)
                Button {
                    entry = String(entry.dropLast())
                } label: {
                    Image(systemName: "delete.left")
                        .font(.title3.weight(.medium))
                        .frame(width: Self.keySize, height: Self.keySize)
                        .background(Circle().fill(Color.accentColor.opacity(0.08)))
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(.tint)
            }
        }
    }

    private func key(_ digit: Int) -> some View {
        Button {
            tap(digit)
        } label: {
            Text("\(digit)")
                .font(.system(.title2, design: .rounded).weight(.semibold))
                .frame(width: Self.keySize, height: Self.keySize)
                .background(Circle().fill(Color.accentColor.opacity(0.08)))
                .overlay(Circle().strokeBorder(Color.accentColor.opacity(0.15), lineWidth: 1))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(.tint)
    }

    private func tap(_ digit: Int) {
        guard entry.count < Self.pinLength else { return }
        entry.append(String(digit))
        guard entry.count == Self.pinLength else { return }

        if isCreating {
            if let first = firstEntry {
                if entry == first {
                    selectionStore.setParentPIN(entry)
                    // Show the recovery code before entering settings —
                    // this screen is the parent's one guaranteed look at it.
                    newRecoveryCode = selectionStore.ensureRecoveryCode()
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
