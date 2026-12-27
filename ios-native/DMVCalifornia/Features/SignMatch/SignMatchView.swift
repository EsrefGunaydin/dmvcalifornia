import SwiftUI

// MARK: - Road Sign Match

/// A memory game: find each road sign and the card that says what it means.
struct SignMatchView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @ObservedObject private var profile = StudyProfile.shared
    @ObservedObject private var log = PracticeLog.shared
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var signs: [MatchSign] = []
    @State private var board = MatchBoard(signs: [])
    @State private var isNewBest = false
    @State private var failed = false

    /// Four across on iPad, so the whole board fits on the screen.
    @Environment(\.horizontalSizeClass) private var widthClass
    private var isWide: Bool { widthClass == .regular }
    private var columns: [GridItem] { Array(repeating: GridItem(.flexible(), spacing: 8), count: isWide ? 4 : 3) }
    private var language: String { (profile.language ?? .english).code }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: DMVTheme.Spacing.lg) {
                    if failed {
                        EmptyStateView(
                            icon: "exclamationmark.triangle",
                            title: "The game could not be loaded",
                            message: "Please go back and try again."
                        )
                    } else {
                        status
                        if board.isSolved { solvedCard }
                        LazyVGrid(columns: columns, spacing: 8) {
                            ForEach(board.cards) { card in
                                cardView(card)
                            }
                        }
                        if board.isSolved { review }
                    }
                }
                .padding()
                .readableWidth(680)
            }

            AdaptiveBannerAdView()
                .padding(.horizontal)
        }
        .background(Color.dmvCanvas)
        .sunsetNavigationBar(title: "Road sign match")
        .task {
            guard signs.isEmpty else { return }
            do {
                signs = try await QuizDataService.shared.getMatchSigns()
                board = MatchBoard(signs: signs)
            } catch {
                failed = true
            }
        }
    }

    // MARK: Pieces

    private var status: some View {
        HStack {
            Text(board.isSolved ? "All pairs found" : "Match each sign with its meaning")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(.dmvNavy)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
            Text(board.tries == 1 ? "1 try" : "\(board.tries) tries")
                .font(DMVTheme.Typography.subheadline)
                .foregroundColor(.dmvTextSecondary)
                .fixedSize()
        }
    }

    private func cardView(_ card: MatchCard) -> some View {
        let isUp = board.isFaceUp(card)
        let isMatched = board.matched.contains(card.sign.id)

        return Button { flip(card) } label: {
            // The square comes first and the content goes over it, so a short
            // meaning can't make its card smaller.
            Color.clear
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    if isUp {
                        face(of: card)
                    } else {
                        ZStack {
                            LinearGradient.dmvLagoon
                            Image(systemName: "questionmark")
                                .font(.system(size: 26, weight: .heavy, design: .rounded))
                                .foregroundColor(.white.opacity(0.85))
                        }
                    }
                }
            .background(isMatched ? Color.dmvTealSoft : Color.dmvCard)
            .cornerRadius(DMVTheme.CornerRadius.lg)
            .contentShape(Rectangle())
            .overlay(
                RoundedRectangle(cornerRadius: DMVTheme.CornerRadius.lg)
                    .stroke(isMatched ? Color.dmvTealDeep : (isUp ? Color.dmvSunsetEnd : .clear), lineWidth: 2)
            )
            .dmvShadow(DMVTheme.Shadow.sm)
        }
        .buttonStyle(.press)
        .disabled(isMatched)
        .accessibilityLabel(label(for: card, isUp: isUp))
    }

    @ViewBuilder
    private func face(of card: MatchCard) -> some View {
        switch card.face {
        case .picture:
            if let image = QuestionImageView.image(named: card.sign.bundleImageName) {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .padding(10)
            }
        case .meaning:
            Text(card.sign.meaning(in: language))
                .font(.system(size: isWide ? 18 : 15, weight: .semibold, design: .rounded))
                .foregroundColor(.dmvNavy)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.6)
                .padding(7)
        }
    }

    private func label(for card: MatchCard, isUp: Bool) -> String {
        guard isUp else {
            let place = (board.cards.firstIndex(of: card) ?? 0) + 1
            return "Card \(place), face down"
        }
        let meaning = card.sign.meaning(in: language)
        return card.face == .picture ? "Sign: \(meaning)" : "Meaning: \(meaning)"
    }

    private var solvedCard: some View {
        VStack(spacing: DMVTheme.Spacing.md) {
            Image(systemName: isNewBest ? "trophy.fill" : "checkmark.seal.fill")
                .font(.system(size: 44))
                .foregroundColor(.dmvTealDeep)
                .accessibilityHidden(true)
            Text("Solved in \(board.tries) tries")
                .font(.system(size: 24, weight: .heavy, design: .rounded))
                .foregroundColor(.dmvNavy)
            Text(isNewBest ? "That's your new best." : "Your best is \(log.bestMatchTries) tries.")
                .font(DMVTheme.Typography.body)
                .foregroundColor(.dmvTextSecondary)
            DMVButton("Play again", style: .primary, icon: "arrow.counterclockwise") { playAgain() }
        }
        .padding(DMVTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(Color.dmvCard)
        .cornerRadius(DMVTheme.CornerRadius.xl)
        .dmvShadow(DMVTheme.Shadow.sm)
    }

    /// The signs of the round with their meanings in a readable size.
    private var review: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Signs in this round")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(.dmvNavy)
                .padding(.bottom, DMVTheme.Spacing.sm)
            ForEach(board.cards.filter { $0.face == .picture }) { card in
                HStack(spacing: DMVTheme.Spacing.md) {
                    if let image = QuestionImageView.image(named: card.sign.bundleImageName) {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 48, height: 48)
                            .accessibilityHidden(true)
                    }
                    Text(card.sign.meaning(in: language))
                        .font(DMVTheme.Typography.body)
                        .foregroundColor(.dmvText)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 6)
            }
        }
        .padding(DMVTheme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.dmvCard)
        .cornerRadius(DMVTheme.CornerRadius.xl)
        .dmvShadow(DMVTheme.Shadow.sm)
    }

    // MARK: Play

    private func flip(_ card: MatchCard) {
        let turn = animated { board.flip(card) }
        switch turn {
        case .ignored, .first:
            break
        case .matched:
            // A pair counts like an answered question. The ad itself waits
            // for "Play again".
            InterstitialAdManager.shared.trackQuestionAnswered()
            if board.isSolved { finishRound() }
        case .missed:
            let missed = board.open
            Task {
                try? await Task.sleep(nanoseconds: 1_300_000_000)
                // Leave the board alone if the player already moved on.
                if board.open == missed { animated { board.hideMissed() } }
            }
        }
    }

    private func finishRound() {
        isNewBest = log.recordMatch(tries: board.tries)
        Task { _ = try? await StorageService.shared.updateStreak() }
    }

    private func playAgain() {
        InterstitialAdManager.shared.showAdIfDue()
        isNewBest = false
        animated { board = MatchBoard(signs: signs) }
    }

    @discardableResult
    private func animated<Result>(_ change: () -> Result) -> Result {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2), change)
    }
}
