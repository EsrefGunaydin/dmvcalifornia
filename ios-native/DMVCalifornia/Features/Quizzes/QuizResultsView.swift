import SwiftUI
import StoreKit

struct QuizResultsView: View {
    let result: QuizResult
    let quizId: String
    let quizTitle: String

    @EnvironmentObject private var coordinator: AppCoordinator
    @StateObject private var viewModel = QuizResultsViewModel()
    @ObservedObject private var bank = MistakeBank.shared
    @State private var showConfetti = false
    @State private var showAllMistakes = false
    @State private var showRateCard = ReviewPrompt.shouldShowRateCard

    /// How many mistakes are listed before "Show all".
    private let mistakesPreviewCount = 3

    private var kind: SessionKind { SessionKind(quizId: quizId) }

    var body: some View {
        ScrollView {
            VStack(spacing: DMVTheme.Spacing.xl) {
                // Result Card
                resultCard

                // Leaderboard Submission
                if kind != .quiz {
                    // A mixed exam is different for everyone, so it has no
                    // leaderboard.
                    EmptyView()
                } else if !viewModel.hasSubmitted {
                    leaderboardForm
                } else if viewModel.isSavedForLater {
                    savedForLaterCard
                } else {
                    // Show leaderboard after submission
                    if !viewModel.topLeaderboardEntries.isEmpty {
                        leaderboardSection
                    } else if let rank = viewModel.leaderboardRank {
                        rankCard(rank: rank)
                    }
                }

                // A standing way to rate the app, for people who passed
                if result.passed && showRateCard {
                    rateCard
                }

                // What went wrong, with the right answers
                if !result.wrongAnswers.isEmpty {
                    mistakesSection
                }

                // Actions
                actionsSection
            }
            .padding()
            .readableWidth()
        }
        .background(Color.dmvBackground)
        .navigationTitle("Results")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .confetti(isShowing: $showConfetti, intensity: .high)
        .trophyCelebration(isShowing: $viewModel.showTrophyCelebration, rank: viewModel.leaderboardRank ?? 1)
        .onAppear {
            // Show confetti if user passed
            if result.passed {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    showConfetti = true
                }
            }
        }
        .task {
            // Apple's tracking question comes once, after the first finished
            // test. The rating prompt then waits for the next passed one, so
            // two system messages never follow each other.
            if AdConsent.shared.shouldAskToTrack {
                try? await Task.sleep(nanoseconds: 1_500_000_000)
                guard !Task.isCancelled else { return }
                await AdConsent.shared.askToTrack()
                return
            }

            // Ask for an App Store rating at the best moment there is: right
            // after a passed quiz, once the confetti has played. iOS decides
            // whether the sheet really appears (at most three times a year,
            // and not again once the user has rated).
            guard result.passed, ReviewPrompt.shouldAsk else { return }
            try? await Task.sleep(nanoseconds: 2_500_000_000)
            guard !Task.isCancelled else { return }
            ReviewPrompt.ask()
        }
    }

    // MARK: - Rate Card

    private var rateCard: some View {
        DMVCard {
            VStack(alignment: .leading, spacing: DMVTheme.Spacing.md) {
                HStack(spacing: DMVTheme.Spacing.sm) {
                    HStack(spacing: 2) {
                        ForEach(0..<5, id: \.self) { _ in
                            Image(systemName: "star.fill")
                                .font(.system(size: 16))
                                .foregroundColor(Color(hex: "F5B301"))
                        }
                    }
                    .accessibilityHidden(true)

                    Text("Enjoying the app?")
                        .font(DMVTheme.Typography.headline)
                        .foregroundColor(.dmvText)
                }

                Text("A quick rating helps other California drivers find it.")
                    .font(DMVTheme.Typography.subheadline)
                    .foregroundColor(.dmvTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                DMVButton("Rate on the App Store", style: .outline, icon: "star") {
                    ReviewPrompt.openWriteReview()
                    showRateCard = false
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
    }

    // MARK: - Mistakes Section

    private var shownMistakes: [WrongAnswer] {
        showAllMistakes ? result.wrongAnswers : Array(result.wrongAnswers.prefix(mistakesPreviewCount))
    }

    private var mistakesSection: some View {
        DMVCard {
            VStack(alignment: .leading, spacing: DMVTheme.Spacing.md) {
                HStack {
                    Image(systemName: "arrow.uturn.backward.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.dmvOrange)

                    Text("Review your mistakes")
                        .font(DMVTheme.Typography.headline)
                        .foregroundColor(.dmvText)

                    Spacer()

                    Text("\(result.wrongAnswers.count)")
                        .font(DMVTheme.Typography.caption)
                        .foregroundColor(.dmvTextSecondary)
                }

                ForEach(Array(shownMistakes.enumerated()), id: \.offset) { _, mistake in
                    Divider()
                    mistakeRow(mistake)
                }

                if result.wrongAnswers.count > mistakesPreviewCount {
                    Button {
                        withAnimation { showAllMistakes.toggle() }
                    } label: {
                        Text(showAllMistakes ? "Show fewer" : "Show all \(result.wrongAnswers.count)")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(.dmvOrange)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 4)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
    }

    private func mistakeRow(_ mistake: WrongAnswer) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(mistake.question)
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundColor(.dmvText)
                .fixedSize(horizontal: false, vertical: true)

            if let selected = mistake.selectedText {
                Label(selected, systemImage: "xmark.circle.fill")
                    .font(DMVTheme.Typography.subheadline)
                    .foregroundColor(.dmvError)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if let correct = mistake.correctText {
                Label(correct, systemImage: "checkmark.circle.fill")
                    .font(DMVTheme.Typography.subheadline)
                    .foregroundColor(.dmvSuccess)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if let explanation = mistake.explanation, !explanation.isEmpty {
                Text(explanation)
                    .font(DMVTheme.Typography.caption)
                    .foregroundColor(.dmvTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Rank Card

    private func rankCard(rank: Int) -> some View {
        DMVCard {
            HStack(spacing: DMVTheme.Spacing.md) {
                Image(systemName: rank <= 10 ? "trophy.fill" : "number.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(rank <= 3 ? .yellow : (rank <= 10 ? .orange : .dmvBlue))

                VStack(alignment: .leading, spacing: 4) {
                    Text("Your Ranking")
                        .font(DMVTheme.Typography.caption)
                        .foregroundColor(.dmvTextSecondary)

                    Text("#\(rank)")
                        .font(DMVTheme.Typography.title)
                        .foregroundColor(.dmvText)
                }

                Spacer()

                if rank <= 10 {
                    Text("Top 10!")
                        .font(DMVTheme.Typography.caption)
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.dmvOrange)
                        .cornerRadius(DMVTheme.CornerRadius.full)
                }
            }
            .padding()
        }
    }

    // MARK: - Leaderboard Section

    private var leaderboardSection: some View {
        DMVCard {
            VStack(alignment: .leading, spacing: DMVTheme.Spacing.md) {
                // Header
                HStack {
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.yellow)

                    Text("Leaderboard")
                        .font(DMVTheme.Typography.headline)
                        .foregroundColor(.dmvText)

                    Spacer()

                    Text("\(viewModel.totalLeaderboardEntries) players")
                        .font(DMVTheme.Typography.caption)
                        .foregroundColor(.dmvTextSecondary)
                }

                Divider()

                // Top 5 entries
                ForEach(Array(viewModel.topLeaderboardEntries.enumerated()), id: \.element.id) { index, entry in
                    leaderboardRow(rank: index + 1, entry: entry, isCurrentUser: isCurrentUser(entry))
                }

                // User's position if this attempt is not one of the rows above
                if let rank = viewModel.leaderboardRank,
                   !viewModel.topLeaderboardEntries.contains(where: { isCurrentUser($0) }) {
                    HStack {
                        Text("...")
                            .font(DMVTheme.Typography.body)
                            .foregroundColor(.dmvTextSecondary)
                            .frame(maxWidth: .infinity)
                    }
                    .padding(.vertical, 4)

                    // Show user's rank
                    userRankRow(rank: rank)
                }
            }
            .padding()
        }
    }

    private func leaderboardRow(rank: Int, entry: LeaderboardEntry, isCurrentUser: Bool) -> some View {
        HStack(spacing: DMVTheme.Spacing.md) {
            // Rank badge
            ZStack {
                Circle()
                    .fill(rankColor(for: rank))
                    .frame(width: 32, height: 32)

                Text("\(rank)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(rank <= 3 ? .white : .dmvText)
            }

            // Name
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.name)
                    .font(DMVTheme.Typography.body)
                    .foregroundColor(isCurrentUser ? .dmvOrange : .dmvText)
                    .fontWeight(isCurrentUser ? .bold : .regular)

                if isCurrentUser {
                    Text("You")
                        .font(DMVTheme.Typography.caption)
                        .foregroundColor(.dmvOrange)
                }
            }

            Spacer()

            // Score
            Text("\(Int(entry.percentage))%")
                .font(DMVTheme.Typography.headline)
                .foregroundColor(isCurrentUser ? .dmvOrange : .dmvSuccess)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(isCurrentUser ? Color.dmvOrange.opacity(0.1) : Color.clear)
        .cornerRadius(DMVTheme.CornerRadius.md)
    }

    private func userRankRow(rank: Int) -> some View {
        HStack(spacing: DMVTheme.Spacing.md) {
            // Rank badge
            ZStack {
                Circle()
                    .fill(Color.dmvOrange)
                    .frame(width: 32, height: 32)

                Text("\(rank)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
            }

            // Name
            VStack(alignment: .leading, spacing: 2) {
                Text(viewModel.name)
                    .font(DMVTheme.Typography.body)
                    .foregroundColor(.dmvOrange)
                    .fontWeight(.bold)

                Text("Your Position")
                    .font(DMVTheme.Typography.caption)
                    .foregroundColor(.dmvOrange)
            }

            Spacer()

            // Score
            Text("\(Int(result.percentage))%")
                .font(DMVTheme.Typography.headline)
                .foregroundColor(.dmvOrange)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color.dmvOrange.opacity(0.1))
        .cornerRadius(DMVTheme.CornerRadius.md)
    }

    private func rankColor(for rank: Int) -> Color {
        switch rank {
        case 1: return Color(hex: "FFD700") // Gold
        case 2: return Color(hex: "C0C0C0") // Silver
        case 3: return Color(hex: "CD7F32") // Bronze
        default: return Color.dmvBackground
        }
    }

    private func isCurrentUser(_ entry: LeaderboardEntry) -> Bool {
        viewModel.isOwnEntry(entry, percentage: result.percentage)
    }

    // MARK: - Saved For Later Card

    /// Shown when the score could not be sent (no connection, or the server
    /// was down). It is sent automatically later.
    private var savedForLaterCard: some View {
        DMVCard {
            HStack(alignment: .top, spacing: DMVTheme.Spacing.md) {
                Image(systemName: "icloud.and.arrow.up")
                    .font(.system(size: 24))
                    .foregroundColor(.dmvOrange)

                Text(viewModel.submitMessage ?? "Score saved on this device.")
                    .font(DMVTheme.Typography.subheadline)
                    .foregroundColor(.dmvText)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding()
        }
    }

    // MARK: - Result Card

    private var resultCard: some View {
        DMVCard {
            VStack(spacing: DMVTheme.Spacing.lg) {
                // Circular Progress Ring with Score
                ZStack {
                    CircularProgressRing(
                        progress: result.percentage / 100,
                        lineWidth: 14,
                        size: 160,
                        backgroundColor: Color.dmvBorder,
                        gradientColors: result.passed
                            ? [.dmvSuccess, .dmvTeal]
                            : [.dmvError, .dmvOrange]
                    )

                    VStack(spacing: 4) {
                        AnimatedPercentageCounter(
                            percentage: result.percentage,
                            duration: 1.2,
                            font: .system(size: 36, weight: .bold),
                            textColor: result.passed ? .dmvSuccess : .dmvError
                        )

                        Text(result.passed ? "PASSED" : "FAILED")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(result.passed ? .dmvSuccess : .dmvError)
                    }
                }
                .padding(.top, DMVTheme.Spacing.md)

                // Status Text
                Text(result.passed ? "Congratulations!" : "Keep Practicing!")
                    .font(DMVTheme.Typography.title2)
                    .foregroundColor(.dmvText)

                Text(resultDetail)
                    .font(DMVTheme.Typography.subheadline)
                    .foregroundColor(.dmvTextSecondary)

                // Stats Row
                HStack(spacing: DMVTheme.Spacing.lg) {
                    // Correct answers
                    VStack(spacing: 4) {
                        HStack(spacing: 2) {
                            AnimatedCounter(
                                value: result.score,
                                duration: 1.0,
                                font: .system(size: 24, weight: .bold),
                                textColor: .dmvSuccess
                            )
                            Text("/\(result.totalQuestions)")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.dmvText)
                        }
                        Text("Correct")
                            .font(DMVTheme.Typography.caption)
                            .foregroundColor(.dmvTextSecondary)
                    }
                    .frame(maxWidth: .infinity)

                    // Divider
                    Rectangle()
                        .fill(Color.dmvBorder)
                        .frame(width: 1, height: 40)

                    // Wrong answers
                    VStack(spacing: 4) {
                        AnimatedCounter(
                            value: result.totalQuestions - result.score,
                            duration: 1.0,
                            font: .system(size: 24, weight: .bold),
                            textColor: .dmvError
                        )
                        Text("Wrong")
                            .font(DMVTheme.Typography.caption)
                            .foregroundColor(.dmvTextSecondary)
                    }
                    .frame(maxWidth: .infinity)

                    // Time (if available)
                    if let elapsedTime = result.formattedElapsedTime {
                        Rectangle()
                            .fill(Color.dmvBorder)
                            .frame(width: 1, height: 40)

                        VStack(spacing: 4) {
                            Text(elapsedTime)
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.dmvText)
                            Text("Time")
                                .font(DMVTheme.Typography.caption)
                                .foregroundColor(.dmvTextSecondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.top, DMVTheme.Spacing.sm)
            }
            .frame(maxWidth: .infinity)
            .padding()
        }
        .cardEntrance(index: 0)
    }

    private var resultDetail: String {
        if kind.isExam {
            let needed = ExamRules.answersNeeded(total: result.totalQuestions, passingScore: result.passingScore)
            return result.passed
                ? "You passed the practice exam."
                : "You need \(needed) of \(result.totalQuestions) right to pass"
        }
        return result.passed ? "You passed the quiz!" : "You need \(result.passingScore)% to pass"
    }

    // MARK: - Leaderboard Form

    private var leaderboardForm: some View {
        DMVCard {
            VStack(alignment: .leading, spacing: DMVTheme.Spacing.md) {
                Text("Submit to Leaderboard")
                    .font(DMVTheme.Typography.headline)
                    .foregroundColor(.dmvText)

                TextField("Your Name", text: $viewModel.name)
                    .textFieldStyle(.roundedBorder)

                TextField("Email (optional)", text: $viewModel.email)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)

                DMVButton("Submit Score", style: .primary, isLoading: viewModel.isSubmitting, icon: "paperplane.fill") {
                    Task {
                        await viewModel.submitScore(
                            quizId: quizId,
                            score: result.score,
                            percentage: result.percentage
                        )
                    }
                }
                .disabled(viewModel.name.trimmingCharacters(in: .whitespaces).isEmpty)

                // Only set here when the server refused the score.
                if let message = viewModel.submitMessage {
                    Text(message)
                        .font(DMVTheme.Typography.caption)
                        .foregroundColor(.dmvError)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
    }

    // MARK: - Actions Section

    private var actionsSection: some View {
        VStack(spacing: DMVTheme.Spacing.md) {
            if bank.count > 0 {
                DMVButton("Practice your mistakes", style: .primary, icon: "arrow.uturn.backward") {
                    coordinator.practiceMistakes()
                }
            }

            DMVButton(kind.isExam ? "New exam" : "Try Again", style: .secondary, icon: "arrow.counterclockwise") {
                // Notify to reset the quiz
                NotificationCenter.default.post(name: .quizShouldReset, object: quizId)
                coordinator.pop()
            }

            DMVButton(kind.isExam ? "Done" : "Back to Tests", style: .outline, icon: kind.isExam ? nil : "list.bullet") {
                coordinator.popToRoot()
            }
        }
    }
}

// MARK: - Review Prompt

/// Decides when to ask for an App Store rating: right after a passed quiz,
/// starting with the first one, and then at most once every 60 days.
enum ReviewPrompt {
    private static let lastAskedKey = "reviewPromptLastAskedAt"
    private static let openedStoreKey = "reviewPromptOpenedStore"
    private static let minimumGap: TimeInterval = 60 * 24 * 60 * 60
    private static let writeReviewURL = "https://apps.apple.com/app/id6754900213?action=write-review"

    static var shouldAsk: Bool {
        guard let last = UserDefaults.standard.object(forKey: lastAskedKey) as? Date else { return true }
        return Date().timeIntervalSince(last) >= minimumGap
    }

    /// Asks in the window that is on screen. Nothing is recorded if there is
    /// no active window, so the next passed quiz tries again.
    @MainActor
    static func ask() {
        let scene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }
        guard let scene = scene else { return }
        UserDefaults.standard.set(Date(), forKey: lastAskedKey)
        AppStore.requestReview(in: scene)
    }

    /// The "Rate on the App Store" card stays until the user has used it once.
    static var shouldShowRateCard: Bool {
        !UserDefaults.standard.bool(forKey: openedStoreKey)
    }

    /// Opens the App Store's own "write a review" page for this app.
    @MainActor
    static func openWriteReview() {
        guard let url = URL(string: writeReviewURL) else { return }
        UserDefaults.standard.set(true, forKey: openedStoreKey)
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
    }
}

// MARK: - Notification Names

extension Notification.Name {
    static let quizShouldReset = Notification.Name("quizShouldReset")
}

// MARK: - Preview

#Preview {
    NavigationStack {
        QuizResultsView(
            result: QuizResult(score: 38, totalQuestions: 46, percentage: 82.6),
            quizId: "1",
            quizTitle: "Test Quiz"
        )
        .environmentObject(AppCoordinator())
    }
}
