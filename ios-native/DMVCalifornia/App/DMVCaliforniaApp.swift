import SwiftUI

@main
struct DMVCaliforniaApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var coordinator = AppCoordinator()
    @StateObject private var onboardingManager = OnboardingManager()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ZStack {
                ContentView()
                    .environmentObject(coordinator)

                // Onboarding overlay
                if onboardingManager.shouldShowOnboarding {
                    OnboardingView(onboardingManager: onboardingManager)
                        .transition(.opacity)
                        .zIndex(1)
                }
            }
            .animation(.easeInOut(duration: 0.3), value: onboardingManager.shouldShowOnboarding)
            .task {
                AdConsent.shared.start()
                await MistakeBank.shared.prepare()
                await AdSettingsStore.shared.refresh()
            }
            .onChange(of: scenePhase) { phase in
                // On opening: start the two weeks of reminders over. On
                // leaving: skip today's if the user has just studied.
                if phase != .inactive { StudyPlan.shared.refreshReminders() }
                if phase == .active { Task { await AdSettingsStore.shared.refresh() } }
            }
        }
    }
}
