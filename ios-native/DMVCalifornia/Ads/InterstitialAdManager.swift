import Foundation
import GoogleMobileAds
import SwiftUI

// MARK: - Interstitial Ad Manager

@MainActor
final class InterstitialAdManager: NSObject, ObservableObject {
    @Published private(set) var isAdReady = false
    @Published private(set) var isLoading = false

    private var interstitialAd: GADInterstitialAd?
    private var questionCount = 0
    /// Set when enough questions were answered; the ad shows on the next
    /// move to another question.
    private var isAdDue = false
    private var lastShownAt: Date?
    private var settings: AdSettings { AdSettingsStore.shared.current }
    private var failedLoadCount = 0
    private var retryTask: Task<Void, Never>?

    static let shared = InterstitialAdManager()
    private static let maxLoadRetries = 6

    // MARK: - Load Ad

    func loadAd() {
        // AdConsent calls this again as soon as ads may load.
        guard AdConsent.shared.canLoadAds, settings.showsFullScreen, !isLoading else { return }

        retryTask?.cancel()
        retryTask = nil
        isLoading = true
        isAdReady = false

        let request = AdConsent.shared.makeRequest()

        GADInterstitialAd.load(
            withAdUnitID: Constants.AdMob.interstitialAdUnitID,
            request: request
        ) { [weak self] ad, error in
            guard let self = self else { return }

            self.isLoading = false

            if let error = error {
                print("[InterstitialAd] Failed to load: \(error.localizedDescription)")
                // Retry with a growing delay (3s, 6s, 12s ... up to 5 minutes),
                // and give up after a few tries. A user who is offline or gets
                // no ad fill must not trigger a request every 3 seconds. The
                // next showAd() call starts loading again.
                self.failedLoadCount += 1
                guard self.failedLoadCount <= Self.maxLoadRetries else { return }
                let delay = min(3.0 * pow(2.0, Double(self.failedLoadCount - 1)), 300.0)
                self.retryTask = Task { @MainActor [weak self] in
                    try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                    guard !Task.isCancelled else { return }
                    self?.loadAd()
                }
                return
            }

            self.failedLoadCount = 0
            self.interstitialAd = ad
            self.interstitialAd?.fullScreenContentDelegate = self
            self.isAdReady = true
            print("[InterstitialAd] Ad loaded successfully")
        }
    }

    func loadAdIfNeeded() {
        if !isAdReady { loadAd() }
    }

    // MARK: - Show Ad

    /// False while the last full-screen ad was too recent.
    private var gapHasPassed: Bool {
        guard let lastShownAt else { return true }
        return Date().timeIntervalSince(lastShownAt) >= TimeInterval(settings.minSecondsBetweenAds)
    }

    /// After a score was sent to the leaderboard.
    func showAdAfterScore() {
        guard settings.fullScreenAfterScore else { return }
        showAd()
    }

    private func showAd() {
        guard settings.showsFullScreen, gapHasPassed else { return }
        guard let ad = interstitialAd, isAdReady else {
            print("[InterstitialAd] Ad not ready, loading new ad")
            failedLoadCount = 0
            loadAd()
            return
        }

        guard let rootViewController = getRootViewController() else {
            print("[InterstitialAd] No root view controller found")
            return
        }

        lastShownAt = Date()
        ad.present(fromRootViewController: rootViewController)
    }

    // MARK: - Track Question Progress

    func trackQuestionAnswered() {
        questionCount += 1

        // An ad is due every N answers. It is shown by showAdIfDue(), when the
        // user moves on, not on top of the answer they just checked.
        if questionCount >= settings.answersBetweenAds(at: Date()) {
            questionCount = 0
            isAdDue = true
        }
    }

    /// Shows the interstitial if one is due. Call when moving to another question.
    func showAdIfDue() {
        // Too soon after the last one: it stays due for the next question.
        guard isAdDue, gapHasPassed else { return }
        isAdDue = false
        showAd()
    }

    func resetQuestionCount() {
        questionCount = 0
        isAdDue = false
    }

    // MARK: - Helpers

    private func getRootViewController() -> UIViewController? {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController else {
            return nil
        }

        // Get the topmost presented view controller
        var topController = rootViewController
        while let presented = topController.presentedViewController {
            topController = presented
        }

        return topController
    }
}

// MARK: - GADFullScreenContentDelegate

extension InterstitialAdManager: GADFullScreenContentDelegate {
    nonisolated func adDidRecordImpression(_ ad: GADFullScreenPresentingAd) {
        print("[InterstitialAd] Impression recorded")
    }

    nonisolated func adDidRecordClick(_ ad: GADFullScreenPresentingAd) {
        print("[InterstitialAd] Click recorded")
    }

    nonisolated func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("[InterstitialAd] Failed to present: \(error.localizedDescription)")
        Task { @MainActor in
            self.loadAd()
        }
    }

    nonisolated func adWillPresentFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        print("[InterstitialAd] Will present full screen")
        // Notify to pause timer
        NotificationCenter.default.post(name: .interstitialAdWillPresent, object: nil)
    }

    nonisolated func adWillDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        print("[InterstitialAd] Will dismiss full screen")
    }

    nonisolated func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        print("[InterstitialAd] Did dismiss full screen")
        // Notify to resume timer
        NotificationCenter.default.post(name: .interstitialAdDidDismiss, object: nil)
        // Preload next ad
        Task { @MainActor in
            self.loadAd()
        }
    }
}

// MARK: - Notification Names

extension Notification.Name {
    static let interstitialAdWillPresent = Notification.Name("interstitialAdWillPresent")
    static let interstitialAdDidDismiss = Notification.Name("interstitialAdDidDismiss")
}

// MARK: - SwiftUI Environment Key

struct InterstitialAdManagerKey: EnvironmentKey {
    static let defaultValue = InterstitialAdManager.shared
}

extension EnvironmentValues {
    var interstitialAdManager: InterstitialAdManager {
        get { self[InterstitialAdManagerKey.self] }
        set { self[InterstitialAdManagerKey.self] = newValue }
    }
}
