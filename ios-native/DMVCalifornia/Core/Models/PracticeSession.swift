import Foundation

// MARK: - License

/// The test the user is studying for.
enum LicenseKind: String, CaseIterable, Codable {
    case car
    case motorcycle
    case commercial

    var title: String {
        switch self {
        case .car: return "Car"
        case .motorcycle: return "Motorcycle"
        case .commercial: return "Commercial"
        }
    }

    /// The category of this license's own quizzes. Car tests have several.
    var quizCategory: String? {
        switch self {
        case .car: return nil
        case .motorcycle: return "Motorcycle (Class M)"
        case .commercial: return "Commercial (Class A/B)"
        }
    }

    /// True for the quizzes that prepare for this license's written test.
    /// Boating, veterans and the other special-interest quizzes prepare for none.
    func includes(_ quiz: Quiz) -> Bool {
        let category = quiz.category ?? ""
        if let own = quizCategory { return category == own }
        return !QuizDataService.specialInterestCategories.contains(category)
            && category != LicenseKind.motorcycle.quizCategory
            && category != LicenseKind.commercial.quizCategory
    }
}

// MARK: - Session Kind

/// What the quiz screen is showing: one of the app's quizzes, or a set put
/// together for the user. The built sets use ids of their own, so they open
/// like any quiz.
enum SessionKind: Equatable {
    case quiz
    case exam(LicenseKind)
    case mistakes
    case topic(StudyTopic)
    /// Until the first mistake.
    case survival
    /// The 20 hardest, counting down to number 1.
    case hardest

    static let mistakesId = "my-mistakes"
    static let survivalId = "survival"
    static let hardestId = "hardest-20"

    static func topicId(_ topic: StudyTopic) -> String { "topic-\(topic.rawValue)" }

    static func examId(_ license: LicenseKind) -> String {
        license == .car ? "practice-exam" : "practice-exam-\(license.rawValue)"
    }

    init(quizId: String) {
        if quizId == Self.mistakesId {
            self = .mistakes
        } else if quizId == Self.survivalId {
            self = .survival
        } else if quizId == Self.hardestId {
            self = .hardest
        } else if let topic = StudyTopic.allCases.first(where: { Self.topicId($0) == quizId }) {
            self = .topic(topic)
        } else if let license = LicenseKind.allCases.first(where: { Self.examId($0) == quizId }) {
            self = .exam(license)
        } else {
            self = .quiz
        }
    }

    var isExam: Bool {
        if case .exam = self { return true }
        return false
    }

    /// These can be continued later. The rest are short sessions that keep
    /// their own record after every answer.
    var canResume: Bool { self == .quiz || self == .hardest || isExam }
}

// MARK: - Sourced Question

/// A question with the quiz it comes from. Question ids repeat between
/// quizzes, so a mixed set needs both.
struct SourcedQuestion {
    let quizId: String
    let question: Question
    let isRTL: Bool

    var reference: String { "\(quizId)#\(question.id)" }

    static func all(in quizzes: [Quiz]) -> [SourcedQuestion] {
        quizzes.flatMap { quiz in
            (quiz.questions ?? []).map { SourcedQuestion(quizId: quiz.id, question: $0, isRTL: quiz.isRTL) }
        }
    }
}

extension Question {
    /// The same for the same question in two quizzes. The answer and picture
    /// are part of it: "What does this sign mean?" is asked about many signs.
    var contentKey: String {
        let answer = options.indices.contains(correctAnswer) ? options[correctAnswer] : ""
        return [question, answer, image ?? ""]
            .map { $0.lowercased().split(whereSeparator: { $0.isWhitespace }).joined(separator: " ") }
            .joined(separator: "|")
    }
}

// MARK: - Exam

struct ExamRules: Equatable {
    let questionCount: Int
    /// Percent needed, compared with a rounded score like every quiz here.
    let passingScore: Int

    static func rules(for license: LicenseKind, isUnder18: Bool) -> ExamRules {
        switch license {
        case .car: return ExamRules(questionCount: isUnder18 ? 46 : 36, passingScore: 83)
        case .motorcycle: return ExamRules(questionCount: 20, passingScore: 80)
        case .commercial: return ExamRules(questionCount: 50, passingScore: 80)
        }
    }

    /// The fewest right answers that pass a test of this length.
    static func answersNeeded(total: Int, passingScore: Int) -> Int {
        (0...max(total, 0)).first {
            total > 0 && (Double($0) / Double(total) * 100).rounded() >= Double(passingScore)
        } ?? total
    }
}

enum ExamBuilder {
    /// Motorcycle and commercial questions exist in English only.
    static func language(for license: LicenseKind, preferred: String?) -> String {
        license == .car ? (preferred ?? "en") : "en"
    }

    /// Every question an exam can draw from, each one once.
    static func pool(quizzes: [Quiz], license: LicenseKind, language: String) -> [SourcedQuestion] {
        let matching = quizzes.filter { license.includes($0) && ($0.language ?? "en") == language }
        var seen = Set<String>()
        return SourcedQuestion.all(in: matching).filter { seen.insert($0.question.contentKey).inserted }
    }

    /// A new random exam. A language with fewer questions than a full exam
    /// gives a shorter one.
    static func build(quizzes: [Quiz], license: LicenseKind, language: String, rules: ExamRules) -> [SourcedQuestion] {
        Array(pool(quizzes: quizzes, license: license, language: language).shuffled().prefix(rules.questionCount))
    }
}

// MARK: - Mistakes

/// One question the user got wrong and has not yet mastered.
struct Mistake: Codable, Equatable {
    let key: String
    let quizId: String
    let questionId: Int
    /// Right answers in a row since it was last missed.
    var timesRight = 0
}

/// The list of missed questions. A question joins when it is answered wrong
/// and leaves after two right answers in a row.
struct MistakeList: Codable, Equatable {
    static let rightAnswersToClear = 2
    static let sessionSize = 20
    private static let limit = 500

    /// Newest first.
    private(set) var items: [Mistake] = []

    mutating func record(_ question: Question, quizId: String, correct: Bool) {
        let key = question.contentKey
        let index = items.firstIndex { $0.key == key }
        if correct {
            guard let index else { return }
            items[index].timesRight += 1
            if items[index].timesRight >= Self.rightAnswersToClear { items.remove(at: index) }
        } else {
            if let index { items.remove(at: index) }
            items.insert(Mistake(key: key, quizId: quizId, questionId: question.id), at: 0)
            items = Array(items.prefix(Self.limit))
        }
    }

    func contains(_ question: Question) -> Bool {
        let key = question.contentKey
        return items.contains { $0.key == key }
    }

    /// Matches the list to the questions now in the app. After an update a
    /// question may have moved to another quiz, or be gone.
    func resolve(in questions: [SourcedQuestion]) -> [SourcedQuestion] {
        var byKey: [String: SourcedQuestion] = [:]
        for item in questions where byKey[item.question.contentKey] == nil {
            byKey[item.question.contentKey] = item
        }
        return items.compactMap { byKey[$0.key] }
    }

    mutating func removeMissing(from questions: [SourcedQuestion]) {
        let keys = Set(questions.map { $0.question.contentKey })
        items.removeAll { !keys.contains($0.key) }
    }

    /// Rebuilds the list from tests finished before the list existed.
    /// - Parameter attempts: newest first, the way the history is stored.
    static func from(attempts: [QuizAttempt], quizzes: [Quiz]) -> MistakeList {
        var list = MistakeList()
        let byId = Dictionary(quizzes.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        for attempt in attempts.reversed() {
            guard let quiz = byId[attempt.quizId] else { continue }
            let wrong = Set(attempt.wrongAnswers.map { $0.questionId })
            for question in quiz.questions ?? [] {
                list.record(question, quizId: quiz.id, correct: !wrong.contains(question.id))
            }
        }
        return list
    }
}
