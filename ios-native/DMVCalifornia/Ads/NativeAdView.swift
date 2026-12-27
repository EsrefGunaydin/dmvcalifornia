import SwiftUI
import UIKit
import GoogleMobileAds

// MARK: - Native Ad View

/// The ad card under a quiz question or a flashcard, and a small one on Home.
///
/// The ad is drawn inside Google's own `GADNativeAdView`, with every piece
/// (headline, icon, media, button) registered on it. That registration is how
/// the SDK counts an impression and turns a tap into a click; pieces drawn
/// with plain SwiftUI views are invisible to it.
struct NativeAdView: View {
    enum Style {
        /// With the picture or video and the text.
        case full
        /// One row: icon, name and button.
        case compact
    }

    @StateObject private var viewModel = NativeAdViewModel()
    @ObservedObject private var consent = AdConsent.shared
    @ObservedObject private var settings = AdSettingsStore.shared
    let refreshKey: Int
    let style: Style

    init(refreshKey: Int = 0, style: Style = .full) {
        self.refreshKey = refreshKey
        self.style = style
    }

    var body: some View {
        // A real container, not a Group: when there is no ad yet it is empty,
        // and onAppear on an empty Group never runs, so nothing would load.
        VStack(spacing: 0) {
            if !settings.current.showsNative {
                // Switched off: take no space.
                EmptyView()
            } else if let nativeAd = viewModel.nativeAd {
                NativeAdCard(nativeAd: nativeAd, style: style)
                    .background(Color.dmvCard)
                    .cornerRadius(DMVTheme.CornerRadius.lg)
                    .dmvShadow(DMVTheme.Shadow.sm)
            } else if viewModel.isLoading && style == .full {
                loadingView
            }
            // No ad and nothing loading: take no space.
        }
        .onChange(of: refreshKey) { _ in
            // Moving to another question or card asks for a fresh ad, but only
            // once the current one has been on screen for a while. The current
            // ad stays up until its replacement arrives, so the content below
            // does not jump.
            viewModel.refreshIfDue()
        }
        .onAppear {
            viewModel.loadIfNeeded()
        }
        .onChange(of: consent.canLoadAds) { _ in
            viewModel.loadIfNeeded()
        }
        .onChange(of: settings.current.showsNative) { _ in
            viewModel.loadIfNeeded()
        }
    }

    private var loadingView: some View {
        HStack {
            ProgressView()
                .scaleEffect(0.8)
            Text("Loading ad...")
                .font(DMVTheme.Typography.caption)
                .foregroundColor(.dmvTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.dmvCard)
        .cornerRadius(DMVTheme.CornerRadius.md)
    }
}

// MARK: - SwiftUI wrapper for the registered ad view

struct NativeAdCard: UIViewRepresentable {
    let nativeAd: GADNativeAd
    let style: NativeAdView.Style

    func makeUIView(context: Context) -> RegisteredNativeAdView {
        RegisteredNativeAdView(style: style)
    }

    func updateUIView(_ uiView: RegisteredNativeAdView, context: Context) {
        uiView.show(nativeAd)
    }

    /// The card is as wide as SwiftUI offers and as tall as its content needs.
    func sizeThatFits(_ proposal: ProposedViewSize, uiView: RegisteredNativeAdView, context: Context) -> CGSize? {
        guard let width = proposal.width, width.isFinite, width > 0 else { return nil }
        let fitting = uiView.systemLayoutSizeFitting(
            CGSize(width: width, height: UIView.layoutFittingCompressedSize.height),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )
        return CGSize(width: width, height: fitting.height)
    }
}

// MARK: - Registered ad view

/// A `GADNativeAdView` laid out in code. Each asset view is assigned to the
/// matching outlet (`headlineView`, `mediaView`, `callToActionView` and so on)
/// and the ad object is set last, as the SDK requires.
final class RegisteredNativeAdView: GADNativeAdView {
    private let adBadge = PaddedLabel()
    private let iconImageView = UIImageView()
    private let headlineLabel = UILabel()
    private let advertiserLabel = UILabel()
    private let ratingLabel = UILabel()
    private let bodyLabel = UILabel()
    private let adMediaView = GADMediaView()
    private let actionButton = UIButton(type: .system)
    private var mediaHeightConstraint: NSLayoutConstraint?
    private let style: NativeAdView.Style

    init(style: NativeAdView.Style) {
        self.style = style
        super.init(frame: .zero)
        buildLayout()
        registerAssetViews()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    // MARK: Layout

    private func buildLayout() {
        backgroundColor = UIColor(Color.dmvCard)

        // "Ad" label: required so the card is never mistaken for app content.
        // It sits on the left; the SDK puts its AdChoices mark top right.
        adBadge.text = "Ad"
        adBadge.font = .systemFont(ofSize: 11, weight: .semibold)
        adBadge.textColor = .white
        adBadge.backgroundColor = .systemOrange
        adBadge.layer.cornerRadius = 4
        adBadge.layer.masksToBounds = true
        adBadge.isAccessibilityElement = true
        adBadge.accessibilityLabel = "Advertisement"

        let badgeRow = UIStackView(arrangedSubviews: [adBadge, UIView()])
        badgeRow.axis = .horizontal

        iconImageView.contentMode = .scaleAspectFill
        iconImageView.layer.cornerRadius = 8
        iconImageView.layer.masksToBounds = true
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            iconImageView.widthAnchor.constraint(equalToConstant: 48),
            iconImageView.heightAnchor.constraint(equalToConstant: 48)
        ])

        headlineLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        headlineLabel.textColor = UIColor(Color.dmvText)
        headlineLabel.numberOfLines = 2

        advertiserLabel.font = .systemFont(ofSize: 12)
        advertiserLabel.textColor = UIColor(Color.dmvTextSecondary)

        ratingLabel.font = .systemFont(ofSize: 12, weight: .medium)
        ratingLabel.textColor = UIColor(Color.dmvTextSecondary)

        let titleColumn = UIStackView(arrangedSubviews: [headlineLabel, advertiserLabel, ratingLabel])
        titleColumn.axis = .vertical
        titleColumn.spacing = 3
        titleColumn.alignment = .leading

        let headerRow = UIStackView(arrangedSubviews: [iconImageView, titleColumn])
        headerRow.axis = .horizontal
        headerRow.spacing = 12
        headerRow.alignment = .top

        bodyLabel.font = .systemFont(ofSize: 15)
        bodyLabel.textColor = UIColor(Color.dmvTextSecondary)
        bodyLabel.numberOfLines = 3

        adMediaView.contentMode = .scaleAspectFit
        adMediaView.clipsToBounds = true
        adMediaView.layer.cornerRadius = 8

        var buttonConfiguration = UIButton.Configuration.filled()
        buttonConfiguration.baseBackgroundColor = UIColor(Color.dmvOrange)
        buttonConfiguration.baseForegroundColor = .white
        buttonConfiguration.cornerStyle = .fixed
        buttonConfiguration.background.cornerRadius = 12
        buttonConfiguration.contentInsets = style == .full
            ? NSDirectionalEdgeInsets(top: 13, leading: 16, bottom: 13, trailing: 16)
            : NSDirectionalEdgeInsets(top: 9, leading: 14, bottom: 9, trailing: 14)
        actionButton.configuration = buttonConfiguration
        // The SDK handles the tap on a registered call-to-action view; the
        // button itself must not swallow the touch.
        actionButton.isUserInteractionEnabled = false

        let content: UIStackView
        switch style {
        case .full:
            content = UIStackView(arrangedSubviews: [badgeRow, headerRow, bodyLabel, adMediaView, actionButton])
            content.axis = .vertical
            content.spacing = 10
        case .compact:
            // The same pieces as Google's small template. The button keeps
            // clear of the top right corner, where the SDK puts its mark.
            headlineLabel.font = .systemFont(ofSize: 15, weight: .semibold)
            titleColumn.insertArrangedSubview(adBadge, at: 0)
            headerRow.alignment = .center
            headerRow.addArrangedSubview(actionButton)
            actionButton.setContentHuggingPriority(.required, for: .horizontal)
            actionButton.setContentCompressionResistancePriority(.required, for: .horizontal)
            content = headerRow
        }
        content.translatesAutoresizingMaskIntoConstraints = false
        addSubview(content)

        let bottom = content.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -16)
        bottom.priority = .defaultHigh
        NSLayoutConstraint.activate([
            content.topAnchor.constraint(equalTo: topAnchor, constant: 16),
            content.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            content.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            bottom
        ])
    }

    private func registerAssetViews() {
        iconView = iconImageView
        headlineView = headlineLabel
        advertiserView = advertiserLabel
        starRatingView = ratingLabel
        if style == .full {
            bodyView = bodyLabel
            mediaView = adMediaView
        }
        callToActionView = actionButton
    }

    // MARK: Content

    func show(_ ad: GADNativeAd) {
        // SwiftUI calls this on every update; only a new ad needs work.
        guard nativeAd !== ad else { return }

        headlineLabel.text = ad.headline

        iconImageView.image = ad.icon?.image
        iconImageView.isHidden = ad.icon?.image == nil

        advertiserLabel.text = ad.advertiser
        advertiserLabel.isHidden = (ad.advertiser ?? "").isEmpty

        if let rating = ad.starRating?.doubleValue, rating > 0 {
            ratingLabel.text = String(format: "\u{2605} %.1f", rating)
            ratingLabel.isHidden = false
        } else {
            ratingLabel.isHidden = true
        }

        bodyLabel.text = ad.body
        bodyLabel.isHidden = (ad.body ?? "").isEmpty

        if style == .full { showMedia(of: ad) }

        actionButton.configuration?.attributedTitle = ad.callToAction.map {
            let size: CGFloat = style == .full ? 17 : 14
            return AttributedString($0, attributes: AttributeContainer([.font: UIFont.systemFont(ofSize: size, weight: .semibold)]))
        }
        actionButton.isHidden = (ad.callToAction ?? "").isEmpty

        // Last: hands the ad to the SDK, which starts tracking the views above.
        nativeAd = ad

        setNeedsLayout()
        invalidateIntrinsicContentSize()
    }

    private func showMedia(of ad: GADNativeAd) {
        // Media keeps the ad's own shape, within limits so a square or tall
        // image cannot push the rest of the quiz off the screen.
        let mediaContent = ad.mediaContent
        let hasMedia = mediaContent.hasVideoContent || mediaContent.aspectRatio > 0.1
        adMediaView.mediaContent = mediaContent
        adMediaView.isHidden = !hasMedia
        mediaHeightConstraint?.isActive = false
        if hasMedia {
            let aspectRatio = min(max(mediaContent.aspectRatio, 1.91), 2.2)
            let constraint = adMediaView.heightAnchor.constraint(equalTo: adMediaView.widthAnchor, multiplier: 1 / aspectRatio)
            constraint.priority = .defaultHigh
            constraint.isActive = true
            mediaHeightConstraint = constraint
        }
    }
}

/// A label with a little padding, for the "Ad" badge.
private final class PaddedLabel: UILabel {
    private let insets = UIEdgeInsets(top: 2, left: 6, bottom: 2, right: 6)

    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: insets))
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + insets.left + insets.right, height: size.height + insets.top + insets.bottom)
    }
}

// MARK: - Native Ad View Model

@MainActor
final class NativeAdViewModel: NSObject, ObservableObject {
    @Published var nativeAd: GADNativeAd?
    @Published var isLoading = false

    private var adLoader: GADAdLoader?
    private var lastAdReceivedAt: Date?

    func loadIfNeeded() {
        if nativeAd == nil && !isLoading {
            loadAd()
        }
    }

    /// Requests a replacement once the current ad has been shown for the
    /// minimum time. Before that the request is skipped: an ad swapped out
    /// after a second or two was barely seen.
    func refreshIfDue() {
        guard !isLoading else { return }
        if nativeAd != nil,
           let received = lastAdReceivedAt,
           Date().timeIntervalSince(received) < Constants.AdMob.nativeAdRefreshInterval {
            return
        }
        loadAd()
    }

    private func loadAd() {
        guard AdConsent.shared.canLoadAds,
              AdSettingsStore.shared.current.showsNative,
              let rootViewController = getRootViewController() else { return }

        // The ad on screen stays until the new one arrives.
        isLoading = true

        let options = GADMultipleAdsAdLoaderOptions()
        options.numberOfAds = 1

        adLoader = GADAdLoader(
            adUnitID: Constants.AdMob.nativeAdUnitID,
            rootViewController: rootViewController,
            adTypes: [.native],
            options: [options]
        )
        adLoader?.delegate = self
        adLoader?.load(AdConsent.shared.makeRequest())
    }

    private func getRootViewController() -> UIViewController? {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController else {
            return nil
        }
        return rootViewController
    }
}

// MARK: - GADAdLoaderDelegate

extension NativeAdViewModel: GADAdLoaderDelegate {
    nonisolated func adLoader(_ adLoader: GADAdLoader, didFailToReceiveAdWithError error: Error) {
        print("[NativeAd] Failed to load: \(error.localizedDescription)")
        Task { @MainActor in
            self.isLoading = false
        }
    }
}

// MARK: - GADNativeAdLoaderDelegate

extension NativeAdViewModel: GADNativeAdLoaderDelegate {
    nonisolated func adLoader(_ adLoader: GADAdLoader, didReceive nativeAd: GADNativeAd) {
        print("[NativeAd] Ad received successfully")
        Task { @MainActor in
            nativeAd.delegate = self
            self.nativeAd = nativeAd
            self.lastAdReceivedAt = Date()
            self.isLoading = false
        }
    }
}

// MARK: - GADNativeAdDelegate

extension NativeAdViewModel: GADNativeAdDelegate {
    nonisolated func nativeAdDidRecordImpression(_ nativeAd: GADNativeAd) {
        print("[NativeAd] Impression recorded")
    }

    nonisolated func nativeAdDidRecordClick(_ nativeAd: GADNativeAd) {
        print("[NativeAd] Click recorded")
    }
}

// MARK: - Preview

#Preview {
    NativeAdView(refreshKey: 0)
        .padding()
}
