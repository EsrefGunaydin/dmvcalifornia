import AppTrackingTransparency
import GoogleMobileAds
import SwiftUI
import UserMessagingPlatform

// MARK: - Ad Consent

/// Decides when ads may load, and asks the two privacy questions:
///
/// 1. Google's consent message, for places whose law requires one (Europe, the
///    UK, Switzerland). It is written and switched on in AdMob, under "Privacy
///    & messaging", and appears when the app opens. Nobody else sees it.
/// 2. Apple's "Allow this app to track your activity?", once, after the user's
///    first finished test. Do not also publish AdMob's "IDFA explainer"
///    message: it would bring this question forward to the first launch.
@MainActor
final class AdConsent: ObservableObject {
    static let shared = AdConsent()

    /// No ad is requested until this is true.
    @Published private(set) var canLoadAds = false
    /// True where the law gives users a way to change their answer later.
    @Published private(set) var hasPrivacyOptions = false

    private var hasStarted = false
    /// Set when Google's answer never arrived and the phone is set to a region
    /// that needs consent. Ads then load without personalization.
    private var limitToGeneralAds = false

    private init() {}

    // MARK: Google's consent message

    /// Call once the first screen is up: the message needs a window to show in.
    func start() {
        guard !hasStarted else { return }
        hasStarted = true

        let parameters = UMPRequestParameters()
        #if DEBUG
        // "-consentGeography 1" makes a test device behave as if in Europe.
        let geography = UserDefaults.standard.integer(forKey: "consentGeography")
        if geography != 0 {
            let debug = UMPDebugSettings()
            debug.geography = UMPDebugGeography(rawValue: geography) ?? .disabled
            parameters.debugSettings = debug
        }
        #endif

        UMPConsentInformation.sharedInstance.requestConsentInfoUpdate(with: parameters) { error in
            Task { @MainActor in
                if let error = error {
                    print("[AdConsent] Update failed: \(error.localizedDescription)")
                    self.allowAdsWithoutAnswer()
                    return
                }
                UMPConsentForm.loadAndPresentIfRequired(from: nil) { formError in
                    Task { @MainActor in
                        if let formError = formError {
                            print("[AdConsent] Form failed: \(formError.localizedDescription)")
                        }
                        if UMPConsentInformation.sharedInstance.canRequestAds {
                            self.allowAds()
                        } else {
                            self.allowAdsWithoutAnswer()
                        }
                    }
                }
            }
        }

        // An answer from an earlier launch counts at once, so returning users
        // do not wait for the network.
        if UMPConsentInformation.sharedInstance.canRequestAds {
            allowAds()
        }
    }

    /// Reopens Google's message so the user can change their answer.
    func showPrivacyOptions() {
        UMPConsentForm.presentPrivacyOptionsForm(from: nil) { error in
            if let error = error {
                print("[AdConsent] Privacy options failed: \(error.localizedDescription)")
            }
        }
    }

    private func allowAds() {
        limitToGeneralAds = false
        hasPrivacyOptions = UMPConsentInformation.sharedInstance.privacyOptionsRequirementStatus == .required
        guard !canLoadAds else { return }
        GADMobileAds.sharedInstance().start(completionHandler: nil)
        canLoadAds = true
        InterstitialAdManager.shared.loadAd()
    }

    /// Offline, or the messages are not set up in AdMob. Ads must not stop for
    /// everyone because of that, but they stay general where consent is needed.
    private func allowAdsWithoutAnswer() {
        guard !canLoadAds else { return }
        allowAds()
        limitToGeneralAds = Self.regionNeedsConsent
    }

    /// Every ad in the app is requested with this.
    func makeRequest() -> GADRequest {
        let request = GADRequest()
        // Also for anyone who said in the setup that they are under 18.
        if limitToGeneralAds || StudyProfile.shared.isUnder18 == true {
            let extras = GADExtras()
            extras.additionalParameters = ["npa": "1"]
            request.register(extras)
        }
        return request
    }

    // MARK: Apple's tracking question

    /// True until the user has answered, unless they said they are under 18
    /// or already refused personalized ads in Google's message. iOS itself refuses, without
    /// showing anything, for accounts under 18 and for users who switched off
    /// tracking requests.
    var shouldAskToTrack: Bool {
        guard ATTrackingManager.trackingAuthorizationStatus == .notDetermined,
              StudyProfile.shared.isUnder18 != true else { return false }
        let defaults = UserDefaults.standard
        if defaults.integer(forKey: "IABTCF_gdprApplies") == 1 {
            // Purpose 1 is "store and access information on a device".
            return defaults.string(forKey: "IABTCF_PurposeConsents")?.first == "1"
        }
        return !limitToGeneralAds
    }

    func askToTrack() async {
        guard shouldAskToTrack else { return }
        _ = await ATTrackingManager.requestTrackingAuthorization()
    }

    // MARK: Regions

    /// The European Economic Area, the UK and Switzerland.
    private static let consentRegions: Set<String> = [
        "AT", "BE", "BG", "HR", "CY", "CZ", "DK", "EE", "FI", "FR", "DE", "GR",
        "HU", "IE", "IT", "LV", "LT", "LU", "MT", "NL", "PL", "PT", "RO", "SK",
        "SI", "ES", "SE", "IS", "LI", "NO", "GB", "CH"
    ]

    private static var regionNeedsConsent: Bool {
        consentRegions.contains(Locale.current.region?.identifier ?? "")
    }
}
