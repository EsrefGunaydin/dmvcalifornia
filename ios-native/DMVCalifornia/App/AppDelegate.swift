import UIKit

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        // Slate instead of black for the tabs that are not selected.
        UITabBar.appearance().unselectedItemTintColor = UIColor(red: 0.24, green: 0.29, blue: 0.39, alpha: 1)

        // The ads SDK is started by AdConsent, once ads may load.
        return true
    }
}
