import Foundation
import Combine

// MARK: - Question Status for Grid

enum QuestionStatus {
    case unanswered
    /// Answered in an exam, where right or wrong stays hidden.
    case answered
    case current
    case correct
    case incorrect

    var backgroundColor: String {
        switch self {
        case .unanswered: return "FEE2E2" // Light red/pink
        case .answered: return "13203B"   // Navy
        case .current: return "EE3918"     // Orange (solid)
        case .correct: return "22C55E"     // Green
        case .incorrect: return "EF4444"   // Red
        }
    }

    var textColor: String {
        switch self {
        case .unanswered: return "EE3918"  // Orange text
        case .answered: return "FFFFFF"   // White text
        case .current: return "FFFFFF"     // White text
        case .correct: return "FFFFFF"     // White text
        case .incorrect: return "FFFFFF"   // White text
        }
    }
}

@MainActor
final class QuizDetailViewModel: ObservableObject {
    @Published var questions: [Question] = []
    @Published var currentQuestionIndex = 0
    @Published var selectedAnswer: Int?
    @Published var isAnswerLocked = false  // True after "Check Answer" is pressed
    @Published var userAnswers: [Int?] = []
    @Published var answeredCorrectly: [Bool?] = []  // Track if each answer was correct
    /// "quiz id#question id", because a mixed set can repeat question ids.
    @Published var bookmarkedQuestions: Set<String> = []
    @Published var isLoading = false
    @Published var error: Error?
    @Published var nativeAdRefreshKey = 0

    // Leaderboard
    @Published var leaderboardEntries: [LeaderboardEntry] = []
    @Published var leaderboardTotalAttempts: Int = 0
    @Published var leaderboardAverageScore: Double = 0
    @Published var isLoadingLeaderboard = false

    // Quiz metadata
    @Published var timeLimit: Double?
    @Published var passingScore: Int?
    /// Where each question comes from, in the same order as `questions`.
    private var sources: [SourcedQuestion] = []

    // Timer
    @Published var remainingSeconds: Int = 0
    @Published var isTimerRunning = false
    @Published var isTimeExpired = false
    @Published var isTimerPaused = false
    @Published var isShowingAd = false
    /// True from Finish (or time running out) until the quiz is reset.
    @Published private(set) var isFinished = false
    @Published private(set) var hasLoaded = false
    private var timerTask: Task<Void, Never>?
    private var quizStartTime: Date?
    private var wasRestored = false
    private var totalTimeLimitSeconds: Int?
    private var pausedTimeRemaining: Int = 0
    private var adNotificationObservers: [Any] = []

    let quizId: String
    let quizTitle: String
    let kind: SessionKind
    /// The mistakes in this session, to count the ones that get cleared.
    private var mistakesAtStart: [Question] = []
    /// Every question of the topic being practiced, not only this session's.
    private var topicQuestions: [SourcedQuestion] = []
    private var bestRunAtStart = 0

    private let quizDataService: QuizDataServiceProtocol
    private let storageService: StorageServiceProtocol
    private let apiClient: APIClientProtocol
    private let interstitialAdManager: InterstitialAdManager

    init(
        quizId: String,
        quizTitle: String,
        quizDataService: QuizDataServiceProtocol = QuizDataService.shared,
        storageService: StorageServiceProtocol = StorageService.shared,
        apiClient: APIClientProtocol = APIClient.shared,
        interstitialAdManager: InterstitialAdManager = InterstitialAdManager.shared
    ) {
        self.quizId = quizId
        self.quizTitle = quizTitle
        self.kind = SessionKind(quizId: quizId)
        self.quizDataService = quizDataService
        self.storageService = storageService
        self.apiClient = apiClient
        self.interstitialAdManager = interstitialAdManager

        setupAdNotificationObservers()
    }

    private func setupAdNotificationObservers() {
        // Pause timer when interstitial ad appears
        let pauseObserver = NotificationCenter.default.addObserver(
            forName: .interstitialAdWillPresent,
            object: nil,
            queue: nil
        ) { [weak self] _ in
            Task { @MainActor in
                self?.pauseTimer()
            }
        }
        adNotificationObservers.append(pauseObserver)

        // Resume timer when interstitial ad dismisses
        let resumeObserver = NotificationCenter.default.addObserver(
            forName: .interstitialAdDidDismiss,
            object: nil,
            queue: nil
        ) { [weak self] _ in
            Task { @MainActor in
                self?.resumeTimer()
            }
        }
        adNotificationObservers.append(resumeObserver)

        // Reset quiz when retry is requested
        let resetObserver = NotificationCenter.default.addObserver(
            forName: .quizShouldReset,
            object: nil,
            queue: nil
        ) { [weak self] note in
            // The notification names the quiz to reset, so another quiz left
            // open on a different tab keeps its answers.
            let targetQuizId = note.object as? String
            Task { @MainActor in
                guard let self = self else { return }
                if let targetQuizId = targetQuizId, targetQuizId != self.quizId { return }
                self.resetQuiz()
            }
        }
        adNotificationObservers.append(resetObserver)
    }

    deinit {
        // Remove notification observers
        for observer in adNotificationObservers {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    // MARK: - Computed Properties

    var currentQuestion: Question? {
        guard currentQuestionIndex < questions.count else { return nil }
        return questions[currentQuestionIndex]
    }

    /// The quiz the question on screen comes from.
    private var currentQuizId: String {
        sources.indices.contains(currentQuestionIndex) ? sources[currentQuestionIndex].quizId : quizId
    }

    /// Right-to-left for Arabic and Farsi questions.
    var isRTL: Bool {
        sources.indices.contains(currentQuestionIndex) && sources[currentQuestionIndex].isRTL
    }

    var unansweredCount: Int {
        userAnswers.filter { $0 == nil }.count
    }

    var totalQuestions: Int {
        questions.count
    }

    var progress: Double {
        guard totalQuestions > 0 else { return 0 }
        // Progress based on answered questions
        let answered = userAnswers.compactMap { $0 }.count
        return Double(answered) / Double(totalQuestions)
    }

    var progressPercentage: Int {
        Int(progress * 100)
    }

    var isLastQuestion: Bool {
        currentQuestionIndex == questions.count - 1
    }

    var isCorrect: Bool {
        guard let selected = selectedAnswer,
              let question = currentQuestion else { return false }
        return selected == question.correctAnswer
    }

    var isCurrentQuestionBookmarked: Bool {
        guard let question = currentQuestion else { return false }
        return bookmarkedQuestions.contains("\(currentQuizId)#\(question.id)")
    }

    var canCheckAnswer: Bool {
        selectedAnswer != nil && !isAnswerLocked
    }

    var allQuestionsAnswered: Bool {
        userAnswers.allSatisfy { $0 != nil }
    }

    // Leaderboard stats
    var leaderboardHighestScore: Double {
        leaderboardEntries.map { $0.percentage }.max() ?? 0
    }

    // Timer computed properties
    var formattedTime: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var timerColor: String {
        if remainingSeconds <= 60 {
            return "EF4444" // Red - less than 1 minute
        } else if remainingSeconds <= 300 {
            return "F59E0B" // Orange/Yellow - less than 5 minutes
        }
        return "22C55E" // Green - plenty of time
    }

    var hasTimeLimit: Bool {
        guard let limit = timeLimit else { return false }
        return limit > 0
    }

    /// Right answers so far. In survival mode that is the length of the run.
    var correctCount: Int {
        answeredCorrectly.filter { $0 == true }.count
    }

    /// The question on screen ends the session: it is the last one, or the
    /// mistake that ends a survival run.
    var endsHere: Bool {
        isLastQuestion || (kind == .survival && isAnswerLocked && !isCorrect)
    }

    // MARK: - Question Status

    func questionStatus(at index: Int) -> QuestionStatus {
        if index == currentQuestionIndex {
            return .current
        }

        guard let wasCorrect = answeredCorrectly[index] else {
            return userAnswers[index] == nil ? .unanswered : .answered
        }

        return wasCorrect ? .correct : .incorrect
    }

    // MARK: - Actions

    /// Loads the quiz. Pass the saved snapshot to continue an unfinished
    /// attempt: it is applied before the first question is shown, so the user
    /// never sees (or answers) a fresh question 1 that is about to be replaced.
    func loadQuestions(restoring saved: QuizProgress? = nil) async {
        guard !isLoading else { return }
        isLoading = true
        error = nil

        do {
            var loadedSources: [SourcedQuestion]
            var loadedTimeLimit: Double?
            var loadedPassingScore: Int?

            switch kind {
            case .quiz:
                guard let quiz = try await quizDataService.getQuizById(quizId) else {
                    throw DataError.invalidData
                }
                loadedTimeLimit = quiz.timeLimit
                loadedPassingScore = quiz.passingScore
                loadedSources = SourcedQuestion.all(in: [quiz])
            case .exam(let license):
                let profile = StudyProfile.shared
                let rules = ExamRules.rules(for: license, isUnder18: profile.isUnder18 ?? false)
                let language = ExamBuilder.language(for: license, preferred: profile.language?.code)
                let quizzes = try await quizDataService.getAllQuizzes()
                loadedPassingScore = rules.passingScore
                loadedSources = Self.sameExam(saved, in: quizzes)
                    ?? ExamBuilder.build(quizzes: quizzes, license: license, language: language, rules: rules)
            case .mistakes:
                loadedSources = await MistakeBank.shared.session()
            case .topic(let topic):
                topicQuestions = try await StudyLibrary.load(quizData: quizDataService).questions(in: topic)
                loadedSources = PracticeLog.shared.session(from: topicQuestions)
            case .hardest:
                loadedSources = SourcedQuestion.all(in: [try await quizDataService.getHardestQuiz()])
            case .survival:
                bestRunAtStart = PracticeLog.shared.bestRun
                loadedSources = try await StudyLibrary.load(quizData: quizDataService).all.shuffled()
            }

            let bookmarks = await storageService.getBookmarks()

            // Everything below runs without a suspension point, so the screen
            // goes from "loading" straight to the final state.
            timeLimit = loadedTimeLimit
            passingScore = loadedPassingScore
            sources = loadedSources
            questions = loadedSources.map { $0.question }
            mistakesAtStart = kind == .mistakes ? questions : []
            currentQuestionIndex = 0
            selectedAnswer = nil
            isAnswerLocked = false
            userAnswers = Array(repeating: nil, count: questions.count)
            answeredCorrectly = Array(repeating: nil, count: questions.count)
            bookmarkedQuestions = Set(bookmarks.map { "\($0.quizId)#\($0.questionId)" })
            isFinished = false

            // Record quiz start time and start timer only if not already running
            if quizStartTime == nil {
                quizStartTime = Date()

                // Start timer if quiz has time limit
                if let limit = timeLimit, limit > 0 {
                    startTimer(minutes: limit)
                }
            }

            if let saved = saved {
                restoreProgress(saved)
            }
        } catch {
            self.error = error
        }

        isLoading = false
        hasLoaded = true

        // The leaderboard is optional and needs the network: never make the
        // quiz wait for it. A set put together for one user has none.
        if kind == .quiz {
            Task { await loadLeaderboard() }
        }
    }

    /// The questions of an unfinished exam, in their old order. Nil when there
    /// is none, or when an app update removed one of them.
    private static func sameExam(_ saved: QuizProgress?, in quizzes: [Quiz]) -> [SourcedQuestion]? {
        guard let references = saved?.questionReferences, !references.isEmpty else { return nil }
        let byReference = Dictionary(
            SourcedQuestion.all(in: quizzes).map { ($0.reference, $0) },
            uniquingKeysWith: { first, _ in first }
        )
        let found = references.compactMap { byReference[$0] }
        return found.count == references.count ? found : nil
    }

    // MARK: - Timer Methods

    func startTimer(minutes: Double) {
        totalTimeLimitSeconds = Int(minutes * 60)
        remainingSeconds = totalTimeLimitSeconds!
        isTimerRunning = true
        isTimeExpired = false
        isTimerPaused = false

        runTimer()
    }

    private func runTimer() {
        timerTask?.cancel()
        timerTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
                // A cancelled sleep returns at once: do not count that as a second.
                guard !Task.isCancelled, let self = self else { return }

                if !self.isTimerPaused && self.remainingSeconds > 0 {
                    self.remainingSeconds -= 1
                }
                if self.remainingSeconds == 0 {
                    self.isTimeExpired = true
                    self.isTimerRunning = false
                    self.timerTask = nil
                    return
                }
            }
        }
    }

    /// Restarts the countdown when the quiz screen comes back (another tab,
    /// a pushed screen). The clock stops while the quiz is not on screen.
    func resumeTimerIfNeeded() {
        guard hasTimeLimit,
              !questions.isEmpty,
              !isFinished,
              !isTimeExpired,
              timerTask == nil,
              remainingSeconds > 0 else { return }
        isTimerRunning = true
        isTimerPaused = false
        runTimer()
    }

    func pauseTimer() {
        guard isTimerRunning && !isTimerPaused else { return }
        isTimerPaused = true
        isShowingAd = true
        pausedTimeRemaining = remainingSeconds
        print("[Timer] Paused at \(remainingSeconds) seconds")
    }

    func resumeTimer() {
        guard isTimerPaused else { return }
        isTimerPaused = false
        isShowingAd = false
        print("[Timer] Resumed with \(remainingSeconds) seconds")
    }

    func stopTimer() {
        timerTask?.cancel()
        timerTask = nil
        isTimerRunning = false
        isTimerPaused = false
    }

    func cleanUp() {
        // Don't clean up if we're just showing an ad
        guard !isShowingAd else {
            print("[Timer] Skipping cleanup - ad is showing")
            return
        }
        stopTimer()
    }

    // MARK: - Save Progress (for resume)

    func saveProgress() async {
        // Only save a quiz that has been started and not yet submitted.
        // Leaving the results screen must not bring a finished quiz back as
        // "unfinished".
        guard kind.canResume,
              !questions.isEmpty,
              !isFinished,
              userAnswers.contains(where: { $0 != nil }) else {
            return
        }

        let progress = QuizProgress(
            quizId: quizId,
            quizTitle: quizTitle,
            currentQuestionIndex: currentQuestionIndex,
            userAnswers: userAnswers,
            answeredCorrectly: answeredCorrectly,
            bookmarkedQuestions: [],
            startTime: quizStartTime ?? Date(),
            remainingSeconds: hasTimeLimit ? remainingSeconds : nil,
            questionReferences: kind.isExam ? sources.map { $0.reference } : nil
        )

        try? await storageService.saveQuizProgress(progress)
    }

    func restoreProgress(_ progress: QuizProgress) {
        // A snapshot from before an app update can describe a different
        // question list. Using it would index past the end of the arrays.
        guard progress.userAnswers.count == questions.count,
              progress.answeredCorrectly.count == questions.count,
              progress.currentQuestionIndex >= 0,
              progress.currentQuestionIndex < questions.count else {
            Task { await clearSavedProgress() }
            return
        }

        currentQuestionIndex = progress.currentQuestionIndex
        userAnswers = progress.userAnswers
        answeredCorrectly = progress.answeredCorrectly
        quizStartTime = progress.startTime
        wasRestored = true

        // Restore timer if applicable
        if let remaining = progress.remainingSeconds, remaining > 0 {
            remainingSeconds = remaining
            isTimerRunning = true
            runTimer()
        }

        // Load current question state
        loadQuestionState()
    }

    func clearSavedProgress() async {
        await storageService.clearQuizProgress()
    }

    // MARK: - Reset Quiz (for retry)

    func resetQuiz() {
        // Stop and reset timer
        stopTimer()

        // Reset quiz state
        currentQuestionIndex = 0
        selectedAnswer = nil
        isAnswerLocked = false
        userAnswers = Array(repeating: nil, count: questions.count)
        answeredCorrectly = Array(repeating: nil, count: questions.count)
        isTimeExpired = false
        isFinished = false
        nativeAdRefreshKey = 0

        // Short sessions keep counting toward the next ad, or a row of short
        // survival runs would never reach one.
        if kind.canResume || kind == .mistakes { interstitialAdManager.resetQuestionCount() }
        wasRestored = false

        // A new exam or mistakes session draws new questions.
        guard kind == .quiz else {
            questions = []
            hasLoaded = false
            quizStartTime = nil
            Task { await loadQuestions() }
            return
        }

        // Reset quiz start time
        quizStartTime = Date()

        // Restart timer if there's a time limit
        if let limit = timeLimit, limit > 0 {
            startTimer(minutes: limit)
        }
    }

    func loadLeaderboard() async {
        isLoadingLeaderboard = true

        do {
            let result = try await apiClient.getLeaderboard(quizId: quizId)
            leaderboardEntries = result.entries
            leaderboardTotalAttempts = result.totalAttempts
            leaderboardAverageScore = result.averageScore
        } catch {
            print("[Leaderboard] Failed to load: \(error.localizedDescription)")
            // Don't set error - leaderboard is optional
        }

        isLoadingLeaderboard = false
    }

    func selectAnswer(_ index: Int) {
        // Allow changing selection only if answer isn't locked
        guard !isAnswerLocked else { return }
        selectedAnswer = index

        // An exam keeps the answer without saying if it is right. It can be
        // changed until the exam is finished.
        if kind.isExam {
            let isFirstAnswer = userAnswers[currentQuestionIndex] == nil
            userAnswers[currentQuestionIndex] = index
            if isFirstAnswer { interstitialAdManager.trackQuestionAnswered() }
            Task { await saveProgress() }
        }
    }

    func checkAnswer() {
        guard let selected = selectedAnswer, !isAnswerLocked else { return }

        // Lock in the answer
        isAnswerLocked = true
        userAnswers[currentQuestionIndex] = selected

        // Track if correct
        if let question = currentQuestion {
            let isRight = selected == question.correctAnswer
            answeredCorrectly[currentQuestionIndex] = isRight
            MistakeBank.shared.record(question, quizId: currentQuizId, correct: isRight)

            switch kind {
            case .topic: PracticeLog.shared.recordPracticed(sources[currentQuestionIndex].reference)
            case .survival: PracticeLog.shared.recordRun(correctCount)
            case .quiz, .exam, .mistakes, .hardest: break
            }
        }

        // Count the answer toward the next interstitial. The ad itself waits
        // for "Next", so the result and explanation can be read first.
        interstitialAdManager.trackQuestionAnswered()

        // Save after every answer: if the app is closed or killed, the quiz
        // can be continued from here.
        Task { await saveProgress() }
    }

    func nextQuestion() {
        guard !isLastQuestion else { return }
        currentQuestionIndex += 1
        loadQuestionState()
        interstitialAdManager.showAdIfDue()

        // Refresh native ad
        nativeAdRefreshKey += 1
    }

    func previousQuestion() {
        guard currentQuestionIndex > 0 else { return }
        currentQuestionIndex -= 1
        loadQuestionState()

        // Refresh native ad
        nativeAdRefreshKey += 1
    }

    func goToQuestion(_ index: Int) {
        guard index >= 0 && index < questions.count else { return }
        currentQuestionIndex = index
        loadQuestionState()

        // Refresh native ad
        nativeAdRefreshKey += 1
    }

    private func loadQuestionState() {
        selectedAnswer = userAnswers[currentQuestionIndex]
        isAnswerLocked = selectedAnswer != nil && !kind.isExam
    }

    func toggleBookmark() async {
        guard let question = currentQuestion else { return }

        let sourceId = currentQuizId
        let reference = "\(sourceId)#\(question.id)"
        if bookmarkedQuestions.contains(reference) {
            try? await storageService.removeBookmark(questionId: question.id, quizId: sourceId)
            bookmarkedQuestions.remove(reference)
        } else {
            let bookmark = BookmarkedQuestion(from: question, quizId: sourceId)
            try? await storageService.saveBookmark(bookmark)
            bookmarkedQuestions.insert(reference)
        }
    }

    /// Ends a mistakes session. It counts as a study day, but not as a test:
    /// a set of only hard questions would pull the average down.
    func finishMistakes() -> MistakesSummary {
        stopTimer()
        isFinished = true
        Task { _ = try? await storageService.updateStreak() }
        let list = MistakeBank.shared.list
        return MistakesSummary(
            correct: correctCount,
            answered: answeredCorrectly.compactMap { $0 }.count,
            cleared: mistakesAtStart.filter { !list.contains($0) }.count,
            remaining: list.items.count
        )
    }

    /// Ends any session that is not a test. Like a mistakes session, it is
    /// a study day but not a test.
    func finishPractice() -> PracticeSummary {
        stopTimer()
        isFinished = true
        Task { _ = try? await storageService.updateStreak() }
        let log = PracticeLog.shared
        let summaryKind: PracticeSummary.Kind
        if case .topic(let topic) = kind {
            summaryKind = .topic(topic, practiced: log.practicedCount(in: topicQuestions), total: topicQuestions.count)
        } else if kind == .hardest {
            Task { await clearSavedProgress() }
            summaryKind = .hardest
        } else {
            summaryKind = .survival(best: log.bestRun, isNewBest: log.bestRun > bestRunAtStart)
        }
        return PracticeSummary(
            kind: summaryKind,
            correct: correctCount,
            answered: answeredCorrectly.compactMap { $0 }.count
        )
    }

    func finishQuiz() -> QuizResult {
        // Stop timer
        stopTimer()
        isFinished = true

        // Clear saved progress since quiz is completed
        Task {
            await clearSavedProgress()
        }

        // Time spent on the quiz. With a time limit this is the part of the
        // clock that was used, so a quiz continued the next morning does not
        // report the hours in between.
        var elapsedSeconds: Int? = nil
        if hasTimeLimit, let total = totalTimeLimitSeconds {
            elapsedSeconds = max(0, total - remainingSeconds)
        } else if let startTime = quizStartTime, !wasRestored {
            elapsedSeconds = Int(Date().timeIntervalSince(startTime))
        }

        var correctCount = 0
        var wrongAnswers: [WrongAnswer] = []

        for (index, question) in questions.enumerated() {
            let selected = userAnswers[index]

            if selected == question.correctAnswer {
                correctCount += 1
            } else if selected != nil || kind.isExam {
                // In an exam a question left empty is a wrong answer too.
                let selected = selected ?? -1
                wrongAnswers.append(WrongAnswer(
                    questionId: question.id,
                    question: question.question,
                    selectedAnswer: selected,
                    correctAnswer: question.correctAnswer,
                    category: question.category,
                    selectedText: question.options.indices.contains(selected) ? question.options[selected] : nil,
                    correctText: question.options.indices.contains(question.correctAnswer) ? question.options[question.correctAnswer] : nil,
                    explanation: question.explanation
                ))
            }
        }

        // Checked answers were recorded one by one; an exam's all at once.
        if kind.isExam {
            for (index, source) in sources.enumerated() {
                MistakeBank.shared.record(
                    source.question,
                    quizId: source.quizId,
                    correct: userAnswers[index] == source.question.correctAnswer
                )
            }
        }

        // Whole percent, rounded, the same way the website scores a quiz
        // (38 of 46 is 83%, which is the real DMV pass mark).
        let percentage = questions.isEmpty
            ? 0
            : (Double(correctCount) / Double(questions.count) * 100).rounded()

        // Save result
        let attempt = QuizAttempt(
            quizId: quizId,
            quizTitle: quizTitle,
            score: correctCount,
            totalQuestions: questions.count,
            percentage: percentage,
            wrongAnswers: wrongAnswers.map { $0.forHistory },
            passingScore: passingScore ?? Constants.Quiz.passingScore
        )

        Task {
            try? await storageService.saveQuizResult(attempt)
        }

        return QuizResult(
            score: correctCount,
            totalQuestions: questions.count,
            percentage: percentage,
            passingScore: passingScore ?? Constants.Quiz.passingScore,
            wrongAnswers: wrongAnswers,
            elapsedSeconds: elapsedSeconds,
            timeLimitSeconds: totalTimeLimitSeconds
        )
    }
}
