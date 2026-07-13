//
//  ReadGateApp.swift
//  ReadGate — App target (Simulator-demoable copy)
//
//  Screen Time APIs do not function in Simulator; a
//  targetEnvironment(simulator) bypass lets the full UI render there.
//

import SwiftUI
import FamilyControls
import UserNotifications

@main
struct ReadGateApp: App {
    @StateObject private var authModel = AuthorizationModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView()
                .tint(SPTheme.purple)   // brand accent app-wide (PIN pad, toggles, links)
                .environmentObject(authModel)
                .task { await authModel.requestAuthorization() }
                .onChange(of: scenePhase) { _, phase in
                    guard phase == .active else { return }
                    // Failsafe layer: every time ReadGate comes to the
                    // foreground, if the reward window has expired but the
                    // system extension didn't re-lock, do it here.
                    let store = SelectionStore()
                    if let expiry = store.rewardExpiry, expiry <= Date() {
                        store.rewardExpiry = nil
                        ShieldController().applyStoredShield()
                        UnlockLiveActivity.endAll()
                    }
                }
        }
    }
}

@MainActor
final class AuthorizationModel: ObservableObject {
    @Published var status: AuthorizationStatus = .notDetermined
    @Published var errorMessage: String?

    func requestAuthorization() async {
        #if targetEnvironment(simulator)
        status = .approved // Simulator demo: Screen Time auth unavailable
        #else
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            status = AuthorizationCenter.shared.authorizationStatus
            // Notification permission: the system extension announces
            // re-locks ("Time's up!") so kids and parents both know.
            _ = try? await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound])
        } catch {
            status = AuthorizationCenter.shared.authorizationStatus
            errorMessage = "Screen Time authorization failed: \(error.localizedDescription)"
        }
        #endif
    }
}

struct RootView: View {
    @EnvironmentObject private var authModel: AuthorizationModel
    @AppStorage("readgate.hasSeenWelcome") private var hasSeenWelcome = false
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
                        ReadChallengeView()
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
                    description: Text("Enable SmartyPass in Settings → Screen Time to continue.")
                )
            case .notDetermined:
                ProgressView("Requesting Screen Time access…")
            @unknown default:
                ProgressView()
            }
        }
    }
}
