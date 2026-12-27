import Foundation

@MainActor
final class QuizResultsViewModel: ObservableObject {
    /// The leaderboard name is remembered, so it is typed once, not after
    /// every quiz.
    @Published var name = UserDefaults.standard.string(forKey: QuizResultsViewModel.savedNameKey) ?? ""
    @Published var email = ""
    /// True when the score is waiting on the device for a connection.
    @Published var isSavedForLater = false

    private static let savedNameKey = "leaderboardDisplayName"
    @Published var isSubmitting = false
    @Published var hasSubmitted = false
    @Published var submitMessage: String?
    @Published var error: Error?
    @Published var leaderboardRank: Int? = nil
    @Published var showTrophyCelebration = false
    @Published var topLeaderboardEntries: [LeaderboardEntry] = []
    @Published var totalLeaderboardEntries: Int = 0

    private let offlineSyncManager: OfflineSyncManager
    private let interstitialAdManager: InterstitialAdManager
    private let apiClient: APIClientProtocol

    init(
        offlineSyncManager: OfflineSyncManager = OfflineSyncManager.shared,
        interstitialAdManager: InterstitialAdManager = InterstitialAdManager.shared,
        apiClient: APIClientProtocol = APIClient.shared
    ) {
        self.offlineSyncManager = offlineSyncManager
        self.interstitialAdManager = interstitialAdManager
        self.apiClient = apiClient
    }

    var isOnline: Bool {
        offlineSyncManager.isOnline
    }

    var hasPendingSubmissions: Bool {
        !offlineSyncManager.pendingSubmissions.isEmpty
    }

    var isTopTen: Bool {
        if let rank = leaderboardRank {
            return rank <= 10
        }
        return false
    }

    func submitScore(quizId: String, score: Int, percentage: Double) async {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty, !isSubmitting, !hasSubmitted else { return }
        name = trimmedName
        UserDefaults.standard.set(trimmedName, forKey: Self.savedNameKey)

        isSubmitting = true
        error = nil
        submitMessage = nil
        leaderboardRank = nil
        isSavedForLater = false

        let submission = LeaderboardSubmission(
            quizId: quizId,
            name: name,
            email: email.isEmpty ? nil : email,
            points: score,
            percentage: percentage
        )

        switch await offlineSyncManager.queueSubmission(submission) {
        case .sent:
            hasSubmitted = true
            submitMessage = "Score submitted."

            // Check leaderboard ranking
            await checkLeaderboardRanking(quizId: quizId, percentage: percentage)
            isSubmitting = false

            // Let the trophy play before the interstitial covers the screen.
            if showTrophyCelebration {
                try? await Task.sleep(nanoseconds: 3_500_000_000)
            }
            interstitialAdManager.showAdAfterScore()

        case .savedForLater:
            hasSubmitted = true
            isSavedForLater = true
            submitMessage = "Score saved on this device. It will be sent the next time you are online."
            isSubmitting = false

        case .rejected:
            // Leave the form up so the user can change the name and try again.
            submitMessage = "The leaderboard did not accept this score. Check the name and try again."
            isSubmitting = false
        }
    }

    /// True for the leaderboard row that is this attempt: same name and the
    /// same score. Another player with the same name and a different score is
    /// not labelled as "You".
    func isOwnEntry(_ entry: LeaderboardEntry, percentage: Double) -> Bool {
        let ownName = name.lowercased().trimmingCharacters(in: .whitespaces)
        let entryName = entry.name.lowercased().trimmingCharacters(in: .whitespaces)
        return ownName == entryName && abs(entry.percentage - percentage) < 1
    }

    private func checkLeaderboardRanking(quizId: String, percentage: Double) async {
        do {
            let result = try await apiClient.getLeaderboard(quizId: quizId)

            // Store top 5 entries for display
            topLeaderboardEntries = Array(result.entries.prefix(5))
            totalLeaderboardEntries = result.entries.count

            // Rank this attempt by its score: one more than the number of
            // players who scored higher. Matching by name alone would hand a
            // namesake's rank (and trophy) to this user.
            let ownName = name.lowercased().trimmingCharacters(in: .whitespaces)
            let higher = result.entries.filter { entry in
                let entryName = entry.name.lowercased().trimmingCharacters(in: .whitespaces)
                return entryName != ownName && entry.percentage > percentage
            }
            leaderboardRank = higher.count + 1

            // Trigger trophy celebration if in top 10
            if isTopTen {
                // Small delay to let the UI update first
                try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
                showTrophyCelebration = true
            }
        } catch {
            // Silently fail - ranking check is not critical
            print("Failed to check leaderboard ranking: \(error)")
        }
    }
}
