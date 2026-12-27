import Foundation

// MARK: - Ad Settings

/// Which ads show and how often. Changed at dmvcalifornia.us/admin, without an
/// app update. The website keeps the same limits and defaults in
/// src/lib/adSettings.ts: change both together.
struct AdSettings: Codable, Equatable {
    var adsEnabled = true
    var fullScreenEnabled = true
    var bannersEnabled = true
    var nativeEnabled = true
    var answersBetweenAds = 10
    var fullScreenAfterScore = true
    var minSecondsBetweenAds = 60
    var peakEnabled = false
    /// Hours in California time, 0 to 23. The end hour is not included.
    var peakStartHour = 17
    var peakEndHour = 21
    var peakAnswersBetweenAds = 10

    init() {}

    /// A missing field keeps its default, and numbers stay in a safe range
    /// whatever the server says: never an ad after every question.
    init(from decoder: Decoder) throws {
        self.init()
        let values = try decoder.container(keyedBy: CodingKeys.self)
        func flag(_ key: CodingKeys, _ fallback: Bool) -> Bool {
            (try? values.decodeIfPresent(Bool.self, forKey: key)) ?? fallback
        }
        func number(_ key: CodingKeys, _ fallback: Int, _ range: ClosedRange<Int>) -> Int {
            let value = (try? values.decodeIfPresent(Int.self, forKey: key)) ?? fallback
            return min(max(value, range.lowerBound), range.upperBound)
        }
        adsEnabled = flag(.adsEnabled, adsEnabled)
        fullScreenEnabled = flag(.fullScreenEnabled, fullScreenEnabled)
        bannersEnabled = flag(.bannersEnabled, bannersEnabled)
        nativeEnabled = flag(.nativeEnabled, nativeEnabled)
        answersBetweenAds = number(.answersBetweenAds, answersBetweenAds, 3...50)
        fullScreenAfterScore = flag(.fullScreenAfterScore, fullScreenAfterScore)
        minSecondsBetweenAds = number(.minSecondsBetweenAds, minSecondsBetweenAds, 60...900)
        peakEnabled = flag(.peakEnabled, peakEnabled)
        peakStartHour = number(.peakStartHour, peakStartHour, 0...23)
        peakEndHour = number(.peakEndHour, peakEndHour, 0...23)
        peakAnswersBetweenAds = number(.peakAnswersBetweenAds, peakAnswersBetweenAds, 3...50)
    }

    var showsFullScreen: Bool { adsEnabled && fullScreenEnabled }
    var showsBanners: Bool { adsEnabled && bannersEnabled }
    var showsNative: Bool { adsEnabled && nativeEnabled }

    /// Answers between two full-screen ads at the given moment.
    func answersBetweenAds(at date: Date) -> Int {
        guard peakEnabled, isPeak(at: date) else { return answersBetweenAds }
        return peakAnswersBetweenAds
    }

    private func isPeak(at date: Date) -> Bool {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Los_Angeles") ?? .current
        let hour = calendar.component(.hour, from: date)
        if peakStartHour <= peakEndHour {
            return hour >= peakStartHour && hour < peakEndHour
        }
        // Over midnight, for example 10 pm to 2 am
        return hour >= peakStartHour || hour < peakEndHour
    }
}

// MARK: - Store

/// Holds the settings the app uses now. They are saved on the device, so the
/// last ones received still count when the app opens offline.
@MainActor
final class AdSettingsStore: ObservableObject {
    static let shared = AdSettingsStore()

    @Published private(set) var current: AdSettings

    private static let savedKey = "@dmv_ad_settings"
    private static let refreshInterval: TimeInterval = 10 * 60
    private var lastRefresh: Date?
    private var isRefreshing = false

    private struct Response: Decodable {
        let ads: AdSettings
    }

    private init() {
        let saved = UserDefaults.standard.data(forKey: Self.savedKey)
        current = saved.flatMap { try? JSONDecoder().decode(AdSettings.self, from: $0) } ?? AdSettings()
    }

    /// Call when the app opens or comes back. Asks the website at most once
    /// every ten minutes, and on any problem keeps the settings it has.
    func refresh() async {
        if let lastRefresh, Date().timeIntervalSince(lastRefresh) < Self.refreshInterval { return }
        guard !isRefreshing, let url = Self.url else { return }
        isRefreshing = true
        defer { isRefreshing = false }

        let request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 10)
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { return }
            let settings = try JSONDecoder().decode(Response.self, from: data).ads
            lastRefresh = Date()
            guard settings != current else { return }
            current = settings
            UserDefaults.standard.set(try? JSONEncoder().encode(settings), forKey: Self.savedKey)
            // Full-screen ads may have just been switched on.
            InterstitialAdManager.shared.loadAdIfNeeded()
        } catch {
            print("[AdSettings] Kept the saved settings: \(error.localizedDescription)")
        }
    }

    private static var url: URL? {
        #if DEBUG
        if let test = UserDefaults.standard.string(forKey: "adSettingsURL") { return URL(string: test) }
        #endif
        return URL(string: Constants.API.baseURL + "/app-config")
    }
}
