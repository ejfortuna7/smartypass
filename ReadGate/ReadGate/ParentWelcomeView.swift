//
//  ParentWelcomeView.swift
//  ReadGate — App target
//
//  First-launch onboarding: the whole setup in 3 steps, ~2 minutes.
//  Shown once; "Set up now" jumps straight to the parent settings.
//

import SwiftUI

struct ParentWelcomeView: View {
    let onStart: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "lock.shield.fill")
                .font(.system(size: 52))
                .foregroundStyle(.tint)

            Text("Welcome to SmartyPass")
                .font(.largeTitle.bold())

            Text("Set up in 3 steps — about 2 minutes.")
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 20) {
                step(1, "Choose apps to block",
                     "Create your parent PIN, then pick apps with Apple's private picker.")
                step(2, "Set the challenge",
                     "Word lists by grade, difficulty, and how long apps stay unlocked.")
                step(3, "Turn on the shield",
                     "Done. Your child reads sight words to earn screen time — the lock returns automatically.")
            }
            .padding(.top, 8)
            .padding(.horizontal)

            Spacer()

            Button(action: onStart) {
                Text("Set up now")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
            }
            .buttonStyle(.borderedProminent)
            .padding(.horizontal)

            Text("Tip: install SmartyPass on your child's device.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding()
    }

    private func step(_ number: Int, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Text("\(number)")
                .font(.headline)
                .foregroundStyle(.tint)
                .frame(width: 32, height: 32)
                .background(Circle().fill(Color.accentColor.opacity(0.15)))

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.headline)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
