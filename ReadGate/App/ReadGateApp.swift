//
//  MathGateApp.swift
//  MathGate — App target
//
//  Entitlements required on this target:
//    • Family Controls (com.apple.developer.family-controls)
//    • App Group: group.com.yourteam.mathgate
//

import SwiftUI
import FamilyControls

@main
struct MathGateApp: App {
    @StateObject private var authModel = AuthorizationModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(authModel)
                .task { await authModel.requestAuthorization() }
        }
    }
}

@MainActor
final class AuthorizationModel: ObservableObject {
    @Published var status: AuthorizationStatus = .notDetermined
    @Published var errorMessage: String?

    func requestAuthorization() async {
        do {
            // MVP runs on the child's device under the parent's supervision.
            // Use `.child` when the device is signed into a child Apple ID
            // within Family Sharing.
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            status = AuthorizationCenter.shared.authorizationStatus
        } catch {
            status = AuthorizationCenter.shared.authorizationStatus
            errorMessage = "Screen Time authorization failed: \(error.localizedDescription)"
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var authModel: AuthorizationModel
    @AppStorage("mathgate.hasSeenWelcome") private var hasSeenWelcome = false
    @State private var selectedTab = 0

    var body: some View {
        NavigationStack {
            switch authModel.status {
            case .approved:
                if !hasSeenWelcome {
                    ParentWelcomeView {
                        hasSeenWelcome = true
                        selectedTab = 1   // straight to parent setup
                    }
                } else {
                    TabView(selection: $selectedTab) {
                        MathChallengeView()
                            .tabItem { Label("Unlock", systemImage: "lock.open") }
                            .tag(0)
                        ParentGateView { ParentSettingsView() }
                            .tabItem { Label("Parent", systemImage: "gearshape") }
                            .tag(1)
                    }
                }
            case .denied:
                ContentUnavailableView(
                    "Screen Time Access Denied",
                    systemImage: "hourglass.badge.exclamationmark",
                    description: Text("Enable MathGate in Settings → Screen Time to continue.")
                )
            case .notDetermined:
                ProgressView("Requesting Screen Time access…")
            @unknown default:
                ProgressView()
            }
        }
    }
}
