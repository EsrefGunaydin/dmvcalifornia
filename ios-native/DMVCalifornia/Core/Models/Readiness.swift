import Foundation

// MARK: - Readiness

/// How close the user's recent scores are to the pass mark. It is worked out
/// from their own results only. It is not a prediction of the real test.
struct Readiness: Equatable {
    enum Level: Equatable {
        /// Not enough results yet. Holds how many more tests are needed.
        case collecting(testsNeeded: Int)
        case early
        case close
        case almost
        case ready
    }

    let level: Level
    /// Recent average, 0 to 100. Longer and newer tests count for more.
    let score: Int
    /// The pass mark of the license's tests.
    let passMark: Int

    /// How many recent tests are looked at, and how many are needed first.
    static let window = 5
    static let testsNeeded = 3
    /// A few very short tests are not enough to call someone ready.
    static let questionsNeeded = 60
    /// "Ready" asks for some room above the pass mark, not a bare pass.
    static let readyScore = 88

    /// - Parameter attempts: knowledge-test results, newest first.
    init(attempts: [QuizAttempt], passMark: Int = Constants.Quiz.passingScore) {
        self.passMark = passMark
        let recent = Array(attempts.filter { $0.totalQuestions > 0 }.prefix(Self.window))

        var points = 0.0
        var possible = 0.0
        for (index, attempt) in recent.enumerated() {
            let weight = Double(Self.window - index)
            points += Double(attempt.score) * weight
            possible += Double(attempt.totalQuestions) * weight
        }
        let average = possible > 0 ? points / possible * 100 : 0
        score = Int(average.rounded())

        if recent.count < Self.testsNeeded {
            level = .collecting(testsNeeded: Self.testsNeeded - recent.count)
            return
        }

        let questions = recent.reduce(0) { $0 + $1.totalQuestions }
        let lastThreePassed = recent.prefix(3).allSatisfy { $0.passed }

        if score >= Self.readyScore && lastThreePassed && questions >= Self.questionsNeeded {
            level = .ready
        } else if score >= passMark {
            level = .almost
        } else if score >= 70 {
            level = .close
        } else {
            level = .early
        }
    }

    var hasScore: Bool {
        if case .collecting = level { return false }
        return true
    }

    var title: String {
        switch level {
        case .collecting: return "Are you ready?"
        case .early: return "Keep practicing"
        case .close: return "Getting closer"
        case .almost: return "Almost ready"
        case .ready: return "Ready to pass"
        }
    }

    /// For the narrow tile on Home.
    var shortMessage: String {
        if case .collecting(let needed) = level {
            return "Finish \(needed) more test\(needed == 1 ? "" : "s") to find out"
        }
        return message
    }

    var message: String {
        switch level {
        case .collecting(let needed):
            return "Finish \(needed) more practice test\(needed == 1 ? "" : "s") to see how ready you are."
        case .early:
            return "Your recent scores are well below the \(passMark)% pass mark. Read the explanations as you go."
        case .close:
            return "Your recent scores are just under the \(passMark)% pass mark."
        case .almost:
            return "Your average is high enough to pass. Pass a few more tests in a row to be sure."
        case .ready:
            return "You are passing with room to spare. Keep it fresh until test day."
        }
    }
}

// MARK: - What to practice next

/// The topic missed most in recent tests, and the test with the most
/// questions on it.
struct PracticeSuggestion: Equatable {
    let topic: String
    let missed: Int
    let quizId: String
    let quizTitle: String
    let questionsOnTopic: Int

    /// - Parameters:
    ///   - attempts: knowledge-test results, newest first.
    ///   - quizzes: every knowledge test in the app.
    static func next(attempts: [QuizAttempt], quizzes: [Quiz]) -> PracticeSuggestion? {
        let recent = attempts.prefix(Readiness.window)
        var missed: [String: Int] = [:]
        for attempt in recent {
            for wrong in attempt.wrongAnswers {
                guard let topic = wrong.category, !topic.isEmpty else { continue }
                missed[topic, default: 0] += 1
            }
        }

        // Most missed first; ties in name order so the card does not change
        // between visits. One slip is not a weak topic.
        let topics = missed.filter { $0.value >= 2 }
            .sorted { $0.value != $1.value ? $0.value > $1.value : $0.key < $1.key }

        let lastTaken = attempts.first?.quizId
        for (topic, count) in topics {
            var candidates: [(quiz: Quiz, count: Int)] = []
            for quiz in quizzes {
                let onTopic = (quiz.questions ?? []).filter { $0.category == topic }.count
                if onTopic >= 2 { candidates.append((quiz, onTopic)) }
            }
            candidates.sort { a, b in
                a.count != b.count ? a.count > b.count : a.quiz.id < b.quiz.id
            }
            // Prefer a different test from the one just finished.
            guard let pick = candidates.first(where: { $0.quiz.id != lastTaken }) ?? candidates.first else { continue }
            return PracticeSuggestion(
                topic: topic,
                missed: count,
                quizId: pick.quiz.id,
                quizTitle: pick.quiz.displayTitle,
                questionsOnTopic: pick.count
            )
        }
        return nil
    }
}

// MARK: - Loading

struct ReadinessReport {
    let readiness: Readiness
    let suggestion: PracticeSuggestion?

    static let empty = ReadinessReport(readiness: Readiness(attempts: []), suggestion: nil)

    /// Only results for the license being studied count. A boating or
    /// motorcycle quiz says nothing about the regular driver's test.
    static func load(
        storage: StorageServiceProtocol = StorageService.shared,
        quizData: QuizDataServiceProtocol = QuizDataService.shared,
        license: LicenseKind? = nil
    ) async -> ReadinessReport {
        let chosen = await MainActor.run { StudyProfile.shared.license }
        let license = license ?? chosen
        guard let all = try? await quizData.getAllQuizzes() else { return .empty }
        let quizzes = all.filter(license.includes)
        let ids = Set(quizzes.map { $0.id }).union([SessionKind.examId(license)])
        let attempts = await storage.getQuizHistory().filter { ids.contains($0.quizId) }
        return ReadinessReport(
            readiness: Readiness(attempts: attempts, passMark: ExamRules.rules(for: license, isUnder18: false).passingScore),
            suggestion: PracticeSuggestion.next(attempts: attempts, quizzes: quizzes)
        )
    }
}
