//
//  FeedbackPromptView.swift
//  ReadGate — App target (growth-plan branch)
//
//  Parent-facing "Enjoying SmartyPass?" gate, launched from Parent Settings.
//  Happy parents → App Store review prompt. Unhappy parents → email to the
//  developer — negative feedback comes to us, not the store.
//

import SwiftUI
import UIKit

struct FeedbackPromptView: View {
    @Environment(\.dismiss) private var dismiss

    /// Matches the support address on the App Store listing.
    private let feedbackEmail = "ejfortuna7@gmail.com"

    @State private var showingUnhappyForm = false
    @State private var feedbackText = ""

    var body: some View {
        NavigationStack {
            Group {
                if showingUnhappyForm {
                    unhappyForm
                } else {
                    gateQuestion
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
    }

    private var gateQuestion: some View {
        VStack(spacing: 24) {
            Text("Enjoying SmartyPass?")
                .font(.title2.bold())
            Text("Is it turning screen-time battles into reading practice?")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            HStack(spacing: 16) {
                Button {
                    showingUnhappyForm = true
                    GrowthAnalytics.shared.track(.feedbackNegative)
                    ReviewRequestManager.shared.recordFrustration()
                } label: {
                    Label("Not really", systemImage: "hand.thumbsdown")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)

                Button {
                    dismiss()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                        Task { @MainActor in
                            ReviewRequestManager.shared.requestReviewIfAppropriate()
                        }
                    }
                } label: {
                    Label("Love it!", systemImage: "hand.thumbsup")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(.horizontal)
        }
        .padding()
    }

    private var unhappyForm: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("What could be better?")
                .font(.title3.bold())
            Text("This goes straight to the developer — every message is read.")
                .font(.footnote)
                .foregroundStyle(.secondary)

            TextEditor(text: $feedbackText)
                .frame(minHeight: 100)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(.quaternary, lineWidth: 1))

            Button {
                sendFeedback()
                dismiss()
            } label: {
                Text("Send Feedback").frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(feedbackText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

            Spacer()
        }
        .padding()
    }

    private func sendFeedback() {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
        let subject = "SmartyPass Feedback (v\(version))"
        let allowed = CharacterSet.urlQueryAllowed
        let urlString = "mailto:\(feedbackEmail)?subject=\(subject.addingPercentEncoding(withAllowedCharacters: allowed) ?? "")&body=\(feedbackText.addingPercentEncoding(withAllowedCharacters: allowed) ?? "")"
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        }
    }
}

#Preview {
    FeedbackPromptView()
}
