import Foundation
import Network
import Combine

// MARK: - Offline Sync Manager

/// Manages offline data sync, particularly for leaderboard submissions
@MainActor
final class OfflineSyncManager: ObservableObject {
    static let shared = OfflineSyncManager()

    @Published private(set) var isOnline = true
    @Published private(set) var pendingSubmissions: [PendingLeaderboardSubmission] = []
    @Published private(set) var isSyncing = false

    private let networkMonitor = NWPathMonitor()
    private let monitorQueue = DispatchQueue(label: "OfflineSyncMonitor")
    private let defaults = UserDefaults.standard
    private let pendingSubmissionsKey = "pendingLeaderboardSubmissions"

    private let apiClient: APIClientProtocol
    private var cancellables = Set<AnyCancellable>()

    init(apiClient: APIClientProtocol = APIClient.shared) {
        self.apiClient = apiClient
        loadPendingSubmissions()
        startNetworkMonitoring()
    }

    deinit {
        networkMonitor.cancel()
    }

    // MARK: - Network Monitoring

    private func startNetworkMonitoring() {
        networkMonitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                self.isOnline = path.status == .satisfied

                // Send whatever is waiting whenever there is a connection.
                // The first update arrives right after launch, so scores
                // saved in an earlier session go out then, not only when the
                // connection drops and returns inside one session.
                if self.isOnline {
                    await self.syncPendingSubmissions()
                }
            }
        }
        networkMonitor.start(queue: monitorQueue)
    }

    // MARK: - Queue Submission

    /// Sends a leaderboard submission now, or keeps it for later when there is
    /// no connection or the server could not take it. The result says which,
    /// so the screen never reports a score as sent when it was not.
    @discardableResult
    func queueSubmission(_ submission: LeaderboardSubmission) async -> SubmissionOutcome {
        let pending = PendingLeaderboardSubmission(
            id: UUID().uuidString,
            submission: submission,
            createdAt: Date(),
            retryCount: 0
        )

        guard isOnline else {
            addToPendingQueue(pending)
            print("[OfflineSyncManager] Queued submission for later (offline)")
            return .savedForLater
        }

        switch await submitToLeaderboard(pending) {
        case .sent:
            return .sent
        case .rejected:
            return .rejected
        case .noConnection, .serverBusy:
            addToPendingQueue(pending)
            return .savedForLater
        }
    }

    private func addToPendingQueue(_ pending: PendingLeaderboardSubmission) {
        pendingSubmissions.append(pending)
        savePendingSubmissions()
    }

    // MARK: - Sync Pending Submissions

    /// Attempts to sync all pending submissions
    func syncPendingSubmissions() async {
        guard isOnline, !pendingSubmissions.isEmpty, !isSyncing else { return }

        isSyncing = true
        print("[OfflineSyncManager] Syncing \(pendingSubmissions.count) pending submissions...")

        var successfulIds: [String] = []
        var failedSubmissions: [PendingLeaderboardSubmission] = []

        let batch = pendingSubmissions

        for submission in batch {
            switch await submitToLeaderboard(submission) {
            case .sent:
                successfulIds.append(submission.id)
            case .rejected:
                print("[OfflineSyncManager] Dropping a submission the server rejected")
            case .noConnection:
                // Not the submission's fault: keep it without counting a try.
                failedSubmissions.append(submission)
            case .serverBusy:
                var updatedSubmission = submission
                updatedSubmission.retryCount += 1

                // Only keep if retry count is under limit
                if updatedSubmission.retryCount < 3 {
                    failedSubmissions.append(updatedSubmission)
                } else {
                    print("[OfflineSyncManager] Dropping submission after 3 failed attempts")
                }
            }
        }

        // Keep anything that was queued while this batch was being sent.
        let batchIds = Set(batch.map { $0.id })
        let queuedMeanwhile = pendingSubmissions.filter { !batchIds.contains($0.id) }
        pendingSubmissions = failedSubmissions + queuedMeanwhile
        savePendingSubmissions()

        isSyncing = false
        print("[OfflineSyncManager] Sync complete. \(successfulIds.count) succeeded, \(failedSubmissions.count) pending")
    }

    private enum SendResult {
        case sent          // the server stored the score
        case rejected      // the server refused it; retrying cannot help
        case noConnection  // the request never reached the server
        case serverBusy    // the server failed; worth another try later
    }

    private func submitToLeaderboard(_ pending: PendingLeaderboardSubmission) async -> SendResult {
        do {
            _ = try await apiClient.submitScore(pending.submission)
            print("[OfflineSyncManager] Successfully submitted score for quiz \(pending.submission.quizId)")
            return .sent
        } catch APIError.decodingError {
            // The server answered 2xx, so the score is stored; only the reply
            // could not be read. Sending again would store it twice.
            return .sent
        } catch APIError.serverError(let statusCode, _) {
            print("[OfflineSyncManager] Server answered \(statusCode)")
            let retryable = statusCode >= 500 || statusCode == 408 || statusCode == 429
            return retryable ? .serverBusy : .rejected
        } catch is URLError {
            return .noConnection
        } catch {
            print("[OfflineSyncManager] Failed to submit: \(error.localizedDescription)")
            return .serverBusy
        }
    }

    // MARK: - Persistence

    private func loadPendingSubmissions() {
        guard let data = defaults.data(forKey: pendingSubmissionsKey),
              let submissions = try? JSONDecoder().decode([PendingLeaderboardSubmission].self, from: data) else {
            pendingSubmissions = []
            return
        }
        pendingSubmissions = submissions
    }

    private func savePendingSubmissions() {
        guard let data = try? JSONEncoder().encode(pendingSubmissions) else { return }
        defaults.set(data, forKey: pendingSubmissionsKey)
    }

    // MARK: - Clear Queue

    func clearPendingSubmissions() {
        pendingSubmissions = []
        defaults.removeObject(forKey: pendingSubmissionsKey)
    }
}

// MARK: - Submission Outcome

enum SubmissionOutcome {
    /// The server has the score.
    case sent
    /// Kept on the device; it is sent the next time there is a connection.
    case savedForLater
    /// The server refused the score.
    case rejected
}

// MARK: - Pending Submission Model

struct PendingLeaderboardSubmission: Codable, Identifiable {
    let id: String
    let submission: LeaderboardSubmission
    let createdAt: Date
    var retryCount: Int
}
