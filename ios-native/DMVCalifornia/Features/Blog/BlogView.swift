import SwiftUI
import WebKit
import GoogleMobileAds

// MARK: - Blog View

/// The website's blog, shown as a screen of the app: the app's own header,
/// back button and tab bar stay in place and the site loads between them.
struct BlogView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @StateObject private var browser = BlogBrowser()

    var body: some View {
        ZStack {
            BlogWebView(browser: browser)
                .opacity(browser.showsError ? 0 : 1)

            if browser.showsError {
                offlineView
            }
        }
        .overlay(alignment: .top) {
            if browser.isLoading {
                loadingBar
            }
        }
        .background(Color.dmvCanvas)
        .sunsetNavigationBar(title: "DMV Blog")
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    // Back goes to the previous article or list first, and
                    // leaves the blog only from its first page.
                    if !browser.goBack() {
                        coordinator.pop()
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                }
                .accessibilityLabel("Back")
            }

            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    browser.openCurrentPageInSafari()
                } label: {
                    Image(systemName: "safari")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                }
                .accessibilityLabel("Open in Safari")
            }
        }
        .onAppear {
            browser.loadIfNeeded()
        }
    }

    private var loadingBar: some View {
        GeometryReader { geo in
            Capsule()
                .fill(LinearGradient.dmvLagoon)
                .frame(width: max(geo.size.width * browser.progress, 24), height: 3)
                .animation(.easeOut(duration: 0.2), value: browser.progress)
        }
        .frame(height: 3)
        .accessibilityHidden(true)
    }

    private var offlineView: some View {
        VStack(spacing: DMVTheme.Spacing.lg) {
            Image(systemName: "wifi.slash")
                .font(.system(size: 40, weight: .semibold))
                .foregroundColor(.dmvNavy)

            VStack(spacing: DMVTheme.Spacing.sm) {
                Text("The blog needs a connection")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.dmvNavy)

                Text("Practice tests and flashcards work offline. Blog articles load from dmvcalifornia.us.")
                    .font(DMVTheme.Typography.subheadline)
                    .foregroundColor(.dmvTextSecondary)
                    .multilineTextAlignment(.center)
            }

            DMVButton("Try again", style: .primary, isFullWidth: false, icon: "arrow.clockwise") {
                browser.retry()
            }
        }
        .padding(DMVTheme.Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.dmvCanvas)
    }
}

// MARK: - Web view wrapper

private struct BlogWebView: UIViewRepresentable {
    let browser: BlogBrowser

    func makeUIView(context: Context) -> WKWebView {
        browser.webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

// MARK: - Browser

/// Owns the web view, so the page survives SwiftUI redrawing the screen.
@MainActor
final class BlogBrowser: NSObject, ObservableObject {
    /// The blog's front page. The utm tags let the site's analytics tell
    /// visits that came from the app apart from everything else.
    static let homeURL = URL(string: "https://dmvcalifornia.us/blog?utm_source=ios_app&utm_medium=app&utm_campaign=home_blog_card")!

    /// Pages on these hosts stay inside the app. Anything else (a link to
    /// dmv.ca.gov, an ad, the App Store) opens in Safari.
    private static let siteHosts: Set<String> = ["dmvcalifornia.us", "www.dmvcalifornia.us"]

    @Published private(set) var isLoading = false
    @Published private(set) var progress: Double = 0
    @Published private(set) var showsError = false

    let webView: WKWebView
    private var observations: [NSKeyValueObservation] = []
    private var hasStarted = false

    override init() {
        let configuration = WKWebViewConfiguration()
        // Settings Google asks for when a web view shows AdSense ads.
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        // Lets the website recognise the app's own browser if it ever needs to.
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1"
        configuration.applicationNameForUserAgent = "Mobile/15E148 DMVCaliforniaApp/\(version)"

        webView = WKWebView(frame: .zero, configuration: configuration)
        super.init()

        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        webView.isOpaque = false
        webView.backgroundColor = UIColor(Color.dmvCanvas)
        webView.scrollView.contentInsetAdjustmentBehavior = .automatic

        // Tells the ads SDK about this web view, so the site's own ads are
        // measured and paid as in-app ads.
        GADMobileAds.sharedInstance().register(webView)

        observations = [
            webView.observe(\.estimatedProgress, options: [.new]) { [weak self] webView, _ in
                let value = webView.estimatedProgress
                Task { @MainActor in self?.progress = value }
            },
            webView.observe(\.isLoading, options: [.new]) { [weak self] webView, _ in
                let value = webView.isLoading
                Task { @MainActor in self?.isLoading = value }
            }
        ]
    }

    func loadIfNeeded() {
        guard !hasStarted else { return }
        hasStarted = true
        webView.load(URLRequest(url: Self.homeURL))
    }

    /// Goes back one page. Returns false when there is no page to go back to.
    func goBack() -> Bool {
        guard !showsError, webView.canGoBack else { return false }
        webView.goBack()
        return true
    }

    func retry() {
        showsError = false
        if webView.url != nil {
            webView.reload()
        } else {
            webView.load(URLRequest(url: Self.homeURL))
        }
    }

    func openCurrentPageInSafari() {
        UIApplication.shared.open(webView.url ?? Self.homeURL)
    }

    private func staysInApp(_ url: URL) -> Bool {
        guard let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https",
              let host = url.host?.lowercased() else { return false }
        return Self.siteHosts.contains(host)
    }

    private func handleFailure(_ error: Error) {
        // A cancelled load (the user tapped another link) is not a failure.
        if (error as NSError).code == NSURLErrorCancelled { return }
        showsError = true
    }
}

// MARK: - WKNavigationDelegate

extension BlogBrowser: WKNavigationDelegate {
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let url = navigationAction.request.url else {
            decisionHandler(.allow)
            return
        }

        // Frames inside the page (ads, video embeds) load as usual.
        if let frame = navigationAction.targetFrame, !frame.isMainFrame {
            decisionHandler(.allow)
            return
        }

        let scheme = url.scheme?.lowercased() ?? ""
        if scheme != "http" && scheme != "https" && scheme != "about" {
            // mailto:, tel:, App Store links
            UIApplication.shared.open(url)
            decisionHandler(.cancel)
            return
        }

        if navigationAction.navigationType == .linkActivated && !staysInApp(url) {
            UIApplication.shared.open(url)
            decisionHandler(.cancel)
            return
        }

        decisionHandler(.allow)
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        showsError = false
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        handleFailure(error)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        handleFailure(error)
    }
}

// MARK: - WKUIDelegate

extension BlogBrowser: WKUIDelegate {
    /// Links that ask for a new tab: the site's own pages open in place,
    /// everything else goes to Safari.
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        guard let url = navigationAction.request.url else { return nil }
        if staysInApp(url) {
            webView.load(navigationAction.request)
        } else {
            UIApplication.shared.open(url)
        }
        return nil
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        BlogView()
            .environmentObject(AppCoordinator())
    }
}
