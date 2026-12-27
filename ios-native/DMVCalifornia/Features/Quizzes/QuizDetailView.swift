import SwiftUI

struct QuizDetailView: View {
    let quizId: String
    let quizTitle: String

    @EnvironmentObject private var coordinator: AppCoordinator
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var viewModel: QuizDetailViewModel
    @State private var barIsAtSide = false
    @State private var isLeaderboardExpanded = false
    @State private var showTimeExpiredAlert = false
    @State private var showResumeAlert = false
    @State private var savedProgress: QuizProgress?
    @State private var showUnansweredAlert = false

    init(quizId: String, quizTitle: String) {
        self.quizId = quizId
        self.quizTitle = quizTitle
        self._viewModel = StateObject(wrappedValue: QuizDetailViewModel(quizId: quizId, quizTitle: quizTitle))
    }

    var body: some View {
        VStack(spacing: 0) {
            if let question = viewModel.currentQuestion {
                ScrollView {
                    VStack(spacing: DMVTheme.Spacing.lg) {
                        // Countdown Timer
                        if viewModel.hasTimeLimit {
                            timerCard
                        }

                        // Progress Header
                        progressHeader

                        // Question Card — flips to RTL for Arabic/Farsi quizzes
                        questionCard(question)
                            .environment(\.layoutDirection, viewModel.isRTL ? .rightToLeft : .leftToRight)

                        // Native Ad
                        NativeAdView(refreshKey: viewModel.nativeAdRefreshKey)

                        // Questions Grid
                        if viewModel.kind != .survival {
                            questionsGrid
                        }

                        // Banner Ad
                        BannerAdView()

                        // Leaderboard Section
                        if viewModel.kind == .quiz {
                            leaderboardSection
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical)
                    .readableWidth()
                }
            } else if viewModel.kind == .mistakes && viewModel.hasLoaded && !viewModel.isLoading {
                noMistakesView
            } else if viewModel.isLoading || viewModel.questions.isEmpty && viewModel.error == nil {
                // Show loading when: actively loading OR questions not yet loaded (no error)
                LoadingView("Loading questions...")
            } else {
                EmptyStateView(
                    icon: "exclamationmark.triangle",
                    title: "Error Loading Quiz",
                    message: "Unable to load quiz questions.",
                    actionTitle: "Go Back"
                ) {
                    coordinator.pop()
                }
            }
        }
        .background(Color.dmvCanvas)
        .navigationTitle(quizTitle)
        .sunsetNavigationBar(title: quizTitle, barIsAtSide: $barIsAtSide)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    Task { await viewModel.toggleBookmark() }
                } label: {
                    Image(systemName: viewModel.isCurrentQuestionBookmarked ? "bookmark.fill" : "bookmark")
                        .foregroundColor(barIsAtSide ? .dmvNavy : .white)
                }
                .accessibilityLabel(viewModel.isCurrentQuestionBookmarked ? "Remove bookmark" : "Bookmark this question")
            }
        }
        .task {
            // Skip if already loaded (e.g., returning from ad)
            guard viewModel.questions.isEmpty else { return }

            // Check for saved progress first
            if let progress = await StorageService.shared.getQuizProgress(),
               progress.quizId == quizId {
                if coordinator.consumeResumeRequest(for: quizId) {
                    // Opened from "Continue" on Home: the user already chose.
                    await viewModel.loadQuestions(restoring: progress)
                } else {
                    savedProgress = progress
                    showResumeAlert = true
                }
            } else {
                await viewModel.loadQuestions()
            }
        }
        .onAppear {
            // Reset alert state when view appears (e.g., after retry)
            if !viewModel.isTimeExpired {
                showTimeExpiredAlert = false
            }
            // Coming back from another tab or screen: start the clock again.
            viewModel.resumeTimerIfNeeded()
        }
        .onChange(of: scenePhase) { phase in
            // Leaving the app: save now, because iOS may end the app while it
            // is in the background.
            if phase != .active {
                Task { await viewModel.saveProgress() }
            }
        }
        .onDisappear {
            // Only save progress if NOT showing an ad (ad triggers onDisappear)
            if !viewModel.isShowingAd {
                Task {
                    await viewModel.saveProgress()
                }
                viewModel.cleanUp()
            }
        }
        .alert("Continue Quiz?", isPresented: $showResumeAlert) {
            Button("Continue") {
                Task {
                    await viewModel.loadQuestions(restoring: savedProgress)
                }
            }
            Button("Start Over", role: .destructive) {
                Task {
                    await viewModel.clearSavedProgress()
                    await viewModel.loadQuestions()
                }
            }
        } message: {
            if let progress = savedProgress {
                Text("You have an unfinished quiz (\(progress.answeredCount)/\(progress.totalQuestions) questions answered). Would you like to continue?")
            } else {
                Text("Would you like to continue your previous progress?")
            }
        }
        .alert("Finish the exam?", isPresented: $showUnansweredAlert) {
            Button("Finish") { finish() }
            Button("Keep going", role: .cancel) {}
        } message: {
            Text(viewModel.unansweredCount == 1
                 ? "1 question has no answer. It counts as wrong."
                 : "\(viewModel.unansweredCount) questions have no answer. They count as wrong.")
        }
        .alert("Time's Up!", isPresented: $showTimeExpiredAlert) {
            Button("View Results") {
                finish()
            }
        } message: {
            Text("Your time has expired. Your quiz will be submitted automatically.")
        }
        .onChange(of: viewModel.isTimeExpired) { expired in
            if expired {
                showTimeExpiredAlert = true
            }
        }
    }

    // MARK: - Finish

    private func finish() {
        switch viewModel.kind {
        case .mistakes:
            coordinator.navigate(to: .mistakesDone(summary: viewModel.finishMistakes()))
        case .topic, .survival, .hardest:
            coordinator.navigate(to: .practiceDone(summary: viewModel.finishPractice()))
        case .quiz, .exam:
            let result = viewModel.finishQuiz()
            coordinator.navigate(to: .quizResults(result: result, quizId: quizId, quizTitle: quizTitle))
        }
    }

    private var noMistakesView: some View {
        EmptyStateView(
            icon: "checkmark.seal",
            title: "No mistakes to practice",
            message: "Questions you get wrong in a test are saved here, so you can practice just those.",
            actionTitle: "Take a practice test"
        ) {
            coordinator.switchTab(to: .quizzes)
        }
    }

    // MARK: - Timer Card

    /// Teal while there is plenty of time, amber under five minutes, red in
    /// the last minute.
    private var timerGradient: LinearGradient {
        if viewModel.remainingSeconds <= 60 {
            return LinearGradient(colors: [Color(hex: "EF4444"), Color(hex: "DC2626")], startPoint: .leading, endPoint: .trailing)
        } else if viewModel.remainingSeconds <= 300 {
            return LinearGradient(colors: [Color(hex: "F59E0B"), Color(hex: "D97706")], startPoint: .leading, endPoint: .trailing)
        }
        return LinearGradient.dmvLagoon
    }

    private var timerCard: some View {
        HStack(spacing: DMVTheme.Spacing.sm) {
            Image(systemName: viewModel.remainingSeconds <= 60 ? "clock.badge.exclamationmark" : "clock.fill")
                .foregroundColor(.white)
                .font(.system(size: 18, weight: .semibold))

            Text(viewModel.formattedTime)
                .font(.system(size: 22, weight: .bold, design: .monospaced))
                .foregroundColor(.white)

            Spacer()

            Text("remaining")
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(.white.opacity(0.95))
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, DMVTheme.Spacing.lg)
        .padding(.vertical, DMVTheme.Spacing.md)
        .background(timerGradient)
        .cornerRadius(DMVTheme.CornerRadius.xl)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Progress Header

    @ViewBuilder
    private var progressHeader: some View {
        if viewModel.kind == .survival {
            survivalHeader
        } else {
            questionHeader
        }
    }

    private var survivalHeader: some View {
        HStack {
            Label("\(viewModel.correctCount) in a row", systemImage: "flame.fill")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(.dmvSunsetEnd)
            Spacer()
            Text("Best: \(PracticeLog.shared.bestRun)")
                .font(DMVTheme.Typography.subheadline)
                .foregroundColor(.dmvTextSecondary)
        }
    }

    private var questionTitle: String {
        guard viewModel.kind == .hardest else {
            return "Question \(viewModel.currentQuestionIndex + 1) of \(viewModel.totalQuestions)"
        }
        let rank = rank(at: viewModel.currentQuestionIndex)
        return rank == 1 ? "#1, the hardest of all" : "#\(rank) hardest"
    }

    /// The hardest questions count down: the first one shown is number 20.
    private func rank(at index: Int) -> Int {
        viewModel.kind == .hardest ? viewModel.totalQuestions - index : index + 1
    }

    private var questionHeader: some View {
        VStack(spacing: DMVTheme.Spacing.sm) {
            HStack {
                Text(questionTitle)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.dmvNavy)

                Spacer()

                Text(viewModel.kind.isExam ? "\(viewModel.unansweredCount) left" : "\(viewModel.progressPercentage)% Complete")
                    .font(DMVTheme.Typography.subheadline)
                    .foregroundColor(.dmvTextSecondary)
            }

            // Animated Progress Bar
            AnimatedProgressBar(
                progress: viewModel.progress,
                height: 8,
                backgroundColor: Color(hex: "DDE3EC"),
                foregroundColor: .dmvTealDeep
            )
        }
    }

    // MARK: - Question Card

    private func questionCard(_ question: Question) -> some View {
        VStack(spacing: DMVTheme.Spacing.md) {
            // Question Image (if available)
            if question.hasImage, let imageName = question.bundleImageName {
                QuestionImageView(imageName: imageName)
            }

            // Question Text Card
            HStack(alignment: .top, spacing: DMVTheme.Spacing.md) {
                QuizIconBadge(spec: QuizIcon.spec(title: question.category ?? quizTitle), size: 42)

                Text(question.question)
                    .font(.system(size: 19, weight: .semibold, design: .rounded))
                    .foregroundColor(.dmvNavy)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding()
            .background(Color.dmvCard)
            .cornerRadius(DMVTheme.CornerRadius.xl)
            .dmvShadow(DMVTheme.Shadow.sm)

            // Answer Options (separate cards)
            ForEach(Array(question.options.enumerated()), id: \.offset) { index, option in
                AnswerOptionButton(
                    option: option,
                    index: index,
                    isSelected: viewModel.selectedAnswer == index,
                    isCorrect: index == question.correctAnswer,
                    showResult: viewModel.isAnswerLocked
                ) {
                    viewModel.selectAnswer(index)
                }
            }

            // Explanation (if answer is checked)
            if viewModel.isAnswerLocked, let explanation = question.explanation {
                explanationView(explanation)
            }

            // Navigation Buttons - Side by Side
            HStack(spacing: DMVTheme.Spacing.md) {
                // Previous Button
                if viewModel.kind != .survival {
                    Button {
                        viewModel.previousQuestion()
                    } label: {
                        Text("Previous")
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundColor(.dmvNavy)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.dmvCard)
                            .cornerRadius(DMVTheme.CornerRadius.xl)
                            .overlay(
                                RoundedRectangle(cornerRadius: DMVTheme.CornerRadius.xl)
                                    .stroke(Color(hex: "C9D1DC"), lineWidth: 1.5)
                            )
                    }
                    .buttonStyle(.press)
                    .opacity(viewModel.currentQuestionIndex > 0 ? 1 : 0.5)
                    .disabled(viewModel.currentQuestionIndex == 0)
                }

                // Check Answer / Next / Finish Button
                if viewModel.kind.isExam {
                    Button {
                        if !viewModel.isLastQuestion {
                            viewModel.nextQuestion()
                        } else if viewModel.unansweredCount > 0 {
                            showUnansweredAlert = true
                        } else {
                            finish()
                        }
                    } label: {
                        primaryButtonLabel(viewModel.isLastQuestion ? "Finish" : (viewModel.selectedAnswer == nil ? "Skip" : "Next"))
                    }
                    .buttonStyle(.press)
                } else if !viewModel.isAnswerLocked {
                    Button {
                        viewModel.checkAnswer()
                    } label: {
                        primaryButtonLabel(viewModel.canCheckAnswer ? "Check Answer" : "Select an answer")
                            .opacity(viewModel.canCheckAnswer ? 1 : 0.55)
                    }
                    .buttonStyle(.press)
                    .disabled(!viewModel.canCheckAnswer)
                } else if viewModel.endsHere {
                    Button {
                        finish()
                    } label: {
                        primaryButtonLabel(viewModel.kind == .survival ? "See your run" : "Finish")
                    }
                    .buttonStyle(.press)
                } else {
                    Button {
                        viewModel.nextQuestion()
                    } label: {
                        primaryButtonLabel("Next")
                    }
                    .buttonStyle(.press)
                }
            }
        }
    }

    private func primaryButtonLabel(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 17, weight: .bold, design: .rounded))
            .foregroundColor(.white)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .frame(maxWidth: .infinity)
            .padding()
            .background(LinearGradient.dmvLagoon)
            .cornerRadius(DMVTheme.CornerRadius.xl)
    }

    // MARK: - Explanation View

    private func explanationView(_ explanation: String) -> some View {
        HStack(spacing: 0) {
            // Left accent border
            Rectangle()
                .fill(viewModel.isCorrect ? Color.dmvSuccess : Color.dmvOrange)
                .frame(width: 4)

            VStack(alignment: .leading, spacing: DMVTheme.Spacing.xs) {
                Text(viewModel.isCorrect ? "Correct" : "Incorrect")
                    .font(DMVTheme.Typography.headline)
                    .foregroundColor(viewModel.isCorrect ? .dmvSuccess : .dmvError)

                Text(explanation)
                    .font(DMVTheme.Typography.body)
                    .foregroundColor(.dmvText)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(viewModel.isCorrect ? Color.dmvSuccess.opacity(0.1) : Color(hex: "FEF3C7"))
        .cornerRadius(DMVTheme.CornerRadius.md)
    }

    // MARK: - Questions Grid

    private var questionsGrid: some View {
        DMVCard {
            VStack(alignment: .leading, spacing: DMVTheme.Spacing.md) {
                Text("Questions")
                    .font(DMVTheme.Typography.headline)
                    .foregroundColor(.dmvText)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 9), spacing: 8) {
                    ForEach(0..<viewModel.totalQuestions, id: \.self) { index in
                        QuestionGridCell(
                            number: rank(at: index),
                            status: viewModel.questionStatus(at: index)
                        ) {
                            viewModel.goToQuestion(index)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Leaderboard Section

    private var leaderboardSection: some View {
        DMVCard {
            VStack(alignment: .leading, spacing: DMVTheme.Spacing.md) {
                // Header
                HStack {
                    Image(systemName: "trophy.fill")
                        .foregroundColor(.yellow)
                    Text("Leaderboard")
                        .font(DMVTheme.Typography.headline)
                        .foregroundColor(.dmvText)

                    Spacer()

                    Text("\(viewModel.leaderboardTotalAttempts) entries")
                        .font(DMVTheme.Typography.caption)
                        .foregroundColor(.dmvTextSecondary)
                }

                if viewModel.isLoadingLeaderboard {
                    HStack {
                        Spacer()
                        ProgressView()
                        Spacer()
                    }
                    .padding()
                } else if viewModel.leaderboardEntries.isEmpty {
                    Text("No entries yet. Be the first!")
                        .font(DMVTheme.Typography.subheadline)
                        .foregroundColor(.dmvTextSecondary)
                        .frame(maxWidth: .infinity)
                        .padding()
                } else {
                    // Table Header
                    HStack {
                        Text("RANK")
                            .font(DMVTheme.Typography.caption)
                            .foregroundColor(.dmvTextSecondary)
                            .frame(width: 50, alignment: .leading)

                        Text("NAME")
                            .font(DMVTheme.Typography.caption)
                            .foregroundColor(.dmvTextSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        Text("SCORE")
                            .font(DMVTheme.Typography.caption)
                            .foregroundColor(.dmvTextSecondary)
                            .frame(width: 60, alignment: .center)

                        Text("DATE")
                            .font(DMVTheme.Typography.caption)
                            .foregroundColor(.dmvTextSecondary)
                            .frame(width: 80, alignment: .trailing)
                    }
                    .padding(.horizontal, DMVTheme.Spacing.sm)

                    // Entries (top 5 or all)
                    let entriesToShow = isLeaderboardExpanded ? viewModel.leaderboardEntries : Array(viewModel.leaderboardEntries.prefix(5))
                    ForEach(Array(entriesToShow.enumerated()), id: \.element.id) { index, entry in
                        LeaderboardRow(rank: index + 1, entry: entry)
                    }

                    // Show All / Show Less Button
                    if viewModel.leaderboardEntries.count > 5 {
                        Button {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                isLeaderboardExpanded.toggle()
                            }
                        } label: {
                            Text(isLeaderboardExpanded ? "Show Less" : "Show All \(viewModel.leaderboardEntries.count) Entries")
                                .font(DMVTheme.Typography.subheadline)
                                .foregroundColor(.dmvOrange)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, DMVTheme.Spacing.sm)
                    }

                    // Stats
                    Divider()
                        .padding(.vertical, DMVTheme.Spacing.sm)

                    HStack {
                        StatColumn(value: String(format: "%.1f%%", viewModel.leaderboardHighestScore), label: "Highest\nScore")
                        Spacer()
                        StatColumn(value: String(format: "%.1f%%", viewModel.leaderboardAverageScore), label: "Average\nScore")
                        Spacer()
                        StatColumn(value: "\(viewModel.leaderboardTotalAttempts)", label: "Total\nAttempts")
                    }
                    .padding(.horizontal)
                }
            }
        }
    }

    // MARK: - Helpers

    private func difficultyColor(_ difficulty: String) -> Color {
        switch difficulty.lowercased() {
        case "easy": return .dmvEasy
        case "medium": return .dmvMedium
        case "hard": return .dmvHard
        default: return .dmvTextSecondary
        }
    }
}

// MARK: - Question Grid Cell

struct QuestionGridCell: View {
    let number: Int
    let status: QuestionStatus
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("\(number)")
                .font(DMVTheme.Typography.caption)
                .fontWeight(.medium)
                .foregroundColor(Color(hex: status.textColor))
                .frame(width: 32, height: 32)
                .background(Color(hex: status.backgroundColor))
                .cornerRadius(6)
        }
    }
}

// MARK: - Leaderboard Row

struct LeaderboardRow: View {
    let rank: Int
    let entry: LeaderboardEntry

    var body: some View {
        HStack {
            // Rank with medal for top 3
            Group {
                if rank == 1 {
                    Text("🥇")
                } else if rank == 2 {
                    Text("🥈")
                } else if rank == 3 {
                    Text("🥉")
                } else {
                    Text("#\(rank)")
                        .foregroundColor(.dmvTextSecondary)
                }
            }
            .font(DMVTheme.Typography.subheadline)
            .frame(width: 50, alignment: .leading)

            // Name
            Text(entry.name)
                .font(DMVTheme.Typography.subheadline)
                .foregroundColor(.dmvText)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)

            // Score
            Text(String(format: "%.1f%%", entry.percentage))
                .font(DMVTheme.Typography.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(entry.percentage >= 83 ? .dmvSuccess : .dmvError)
                .frame(width: 60, alignment: .center)

            // Date
            Text(entry.date)
                .font(DMVTheme.Typography.caption)
                .foregroundColor(.dmvTextSecondary)
                .frame(width: 80, alignment: .trailing)
        }
        .padding(.horizontal, DMVTheme.Spacing.sm)
        .padding(.vertical, DMVTheme.Spacing.xs)
        .background(rank <= 3 ? Color.yellow.opacity(0.1) : Color.clear)
        .cornerRadius(DMVTheme.CornerRadius.sm)
    }
}

// MARK: - Stat Column

struct StatColumn: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(DMVTheme.Typography.title3)
                .fontWeight(.bold)
                .foregroundColor(.dmvText)

            Text(label)
                .font(DMVTheme.Typography.caption)
                .foregroundColor(.dmvTextSecondary)
                .multilineTextAlignment(.center)
        }
    }
}

// MARK: - Answer Option Button

struct AnswerOptionButton: View {
    let option: String
    let index: Int
    let isSelected: Bool
    let isCorrect: Bool
    let showResult: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .center, spacing: DMVTheme.Spacing.md) {
                radio

                Text(option)
                    .font(DMVTheme.Typography.body)
                    .foregroundColor(textColor)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding()
            .background(cardBackground)
            .cornerRadius(DMVTheme.CornerRadius.xl)
            .overlay(
                RoundedRectangle(cornerRadius: DMVTheme.CornerRadius.xl)
                    .stroke(borderColor, lineWidth: isHighlighted ? 2 : 1.5)
            )
        }
        .buttonStyle(.press)
        .bounceOnSelection(isSelected)
        .disabled(showResult)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// Radio mark: empty ring, teal dot when picked, then a check or a cross
    /// once the answer has been checked.
    @ViewBuilder
    private var radio: some View {
        if showResult && isCorrect {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 24))
                .foregroundColor(.dmvTealDeep)
        } else if showResult && isSelected {
            Image(systemName: "xmark.circle.fill")
                .font(.system(size: 24))
                .foregroundColor(.dmvError)
        } else {
            ZStack {
                Circle()
                    .stroke(isSelected ? Color.dmvTealDeep : Color(hex: "B8C2CF"), lineWidth: 2)
                    .frame(width: 22, height: 22)
                if isSelected {
                    Circle()
                        .fill(Color.dmvTealDeep)
                        .frame(width: 12, height: 12)
                }
            }
            .frame(width: 24, height: 24)
        }
    }

    private var isHighlighted: Bool {
        isSelected || (showResult && isCorrect)
    }

    private var textColor: Color {
        // Always keep text black/readable
        return .dmvText
    }

    private var cardBackground: Color {
        if showResult && isCorrect {
            return Color(hex: "D1FAE5")  // Light teal/green for correct
        } else if showResult && isSelected && !isCorrect {
            return Color(hex: "FEE2E2")  // Light pink/red for wrong
        } else if isSelected && !showResult {
            return .dmvTealSoft  // Light teal when picked (before check)
        } else if showResult && !isSelected && !isCorrect {
            return Color(hex: "F3F4F6")  // Gray background for non-relevant options after submission
        }
        return .dmvCard
    }

    private var borderColor: Color {
        if showResult && isCorrect {
            return .dmvTeal  // Teal border for correct
        } else if showResult && isSelected && !isCorrect {
            return .dmvError  // Red border for wrong
        } else if isSelected {
            return .dmvTealDeep  // Teal border when picked (before check)
        } else if showResult && !isSelected && !isCorrect {
            return Color(hex: "D1D5DB")  // Gray border for non-relevant options after submission
        }
        return .dmvBorder
    }
}

// MARK: - Question Image View

struct QuestionImageView: View {
    let imageName: String

    var body: some View {
        if let uiImage = Self.image(named: imageName) {
            Image(uiImage: uiImage)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxWidth: .infinity)
                .frame(maxHeight: 200)
                .cornerRadius(DMVTheme.CornerRadius.lg)
                .padding()
                .background(Color.dmvCard)
                .cornerRadius(DMVTheme.CornerRadius.lg)
        }
    }

    /// Loads a picture from the bundled Images folder.
    static func image(named imageName: String) -> UIImage? {
        // Try to load from bundle with various extensions
        let extensions = ["jpeg", "jpg", "png", "webp"]

        // Split imageName into directory and filename
        // e.g., "traffic-signs-2/stop" -> directory: "Images/traffic-signs-2", file: "stop"
        let components = imageName.components(separatedBy: "/")
        let fileName: String
        let directory: String

        if components.count > 1 {
            fileName = components.last ?? imageName
            let subDir = components.dropLast().joined(separator: "/")
            directory = "Images/\(subDir)"
        } else {
            fileName = imageName
            directory = "Images"
        }

        for ext in extensions {
            if let path = Bundle.main.path(forResource: fileName, ofType: ext, inDirectory: directory) {
                return UIImage(contentsOfFile: path)
            }
        }

        // Also try directly in Images folder
        for ext in extensions {
            if let path = Bundle.main.path(forResource: fileName, ofType: ext, inDirectory: "Images") {
                return UIImage(contentsOfFile: path)
            }
        }

        return nil
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        QuizDetailView(quizId: "dmv-simulation-test-1", quizTitle: "Test Quiz")
            .environmentObject(AppCoordinator())
    }
}
