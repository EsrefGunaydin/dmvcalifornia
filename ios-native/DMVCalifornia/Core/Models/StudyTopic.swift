import SwiftUI

// MARK: - Study Topic

/// The subjects of the knowledge test, for "Study by topic" and the study
/// guide. The quiz files label questions in 13 languages; topics.json says
/// which topic each label belongs to.
enum StudyTopic: String, CaseIterable, Codable, Hashable {
    case signs
    case rightOfWay
    case lanes
    case parking
    case speed
    case alcohol
    case safeDriving
    case rules
    /// Only offered to people studying for those licenses.
    case motorcycle
    case commercial

    var title: String {
        switch self {
        case .signs: return "Signs, signals and markings"
        case .rightOfWay: return "Right-of-way and sharing the road"
        case .lanes: return "Lanes, turns and passing"
        case .parking: return "Parking"
        case .speed: return "Speed limits"
        case .alcohol: return "Alcohol and drugs"
        case .safeDriving: return "Safe driving"
        case .rules: return "Laws, licenses and accidents"
        case .motorcycle: return "Motorcycle"
        case .commercial: return "Commercial driving"
        }
    }

    var icon: QuizIconSpec {
        switch self {
        case .signs: return QuizIconSpec(symbol: "octagon.fill", tint: Color(hex: "E02424"), art: .stopSign)
        case .rightOfWay: return QuizIconSpec(symbol: "arrow.triangle.branch", tint: .dmvBlue)
        case .lanes: return QuizIconSpec(symbol: "arrow.turn.up.right", tint: .dmvTealDeep)
        case .parking: return QuizIconSpec(symbol: "parkingsign.circle.fill", tint: .dmvBlue)
        case .speed: return QuizIconSpec(symbol: "speedometer", tint: Color(hex: "F4511E"))
        case .alcohol: return QuizIconSpec(symbol: "wineglass.fill", tint: Color(hex: "7C5CD6"))
        case .safeDriving: return QuizIconSpec(symbol: "checkmark.shield.fill", tint: Color(hex: "2E9E5B"))
        case .rules: return QuizIconSpec(symbol: "doc.text.fill", tint: .dmvNavy)
        case .motorcycle: return QuizIconSpec(symbol: "scooter", tint: Color(hex: "F4511E"))
        case .commercial: return QuizIconSpec(symbol: "box.truck.fill", tint: .dmvBlue)
        }
    }

    // MARK: Sorting questions

    /// Label in the quiz files, to topic.
    private static let byLabel: [String: StudyTopic] = {
        guard let url = Bundle.main.url(forResource: "topics", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let labels = try? JSONDecoder().decode([String: [String]].self, from: data) else { return [:] }
        var result: [String: StudyTopic] = [:]
        for (name, list) in labels {
            guard let topic = StudyTopic(rawValue: name) else { continue }
            list.forEach { result[$0] = topic }
        }
        return result
    }()

    /// A question about a picture is about a sign or a marking.
    static func of(_ question: Question) -> StudyTopic {
        question.hasImage ? .signs : byLabel[question.category ?? ""] ?? .rules
    }
}

// MARK: - Study Library

/// The questions behind the topics, the study guide and survival mode: the car
/// questions in the study language, plus the ones for the chosen license.
struct StudyLibrary {
    /// Topics that have questions, in the order they are listed.
    let topics: [StudyTopic]
    private let byTopic: [StudyTopic: [SourcedQuestion]]

    /// A topic with fewer questions than this is not worth its own row. Its
    /// questions go under laws. This only happens in the smaller languages.
    static let smallestTopic = 3

    init(quizzes: [Quiz], license: LicenseKind, language: String) {
        var sorted = Dictionary(grouping: ExamBuilder.pool(quizzes: quizzes, license: .car, language: language)) {
            StudyTopic.of($0.question)
        }
        for (topic, questions) in sorted where topic != .rules && questions.count < Self.smallestTopic {
            sorted[.rules, default: []] += questions
            sorted[topic] = nil
        }
        // Motorcycle and commercial questions exist in English only.
        switch license {
        case .car: break
        case .motorcycle: sorted[.motorcycle] = ExamBuilder.pool(quizzes: quizzes, license: license, language: "en")
        case .commercial: sorted[.commercial] = ExamBuilder.pool(quizzes: quizzes, license: license, language: "en")
        }
        byTopic = sorted

        let own: [StudyTopic] = [.motorcycle, .commercial]
        topics = (own + StudyTopic.allCases.filter { !own.contains($0) }).filter { sorted[$0]?.isEmpty == false }
    }

    func questions(in topic: StudyTopic) -> [SourcedQuestion] {
        byTopic[topic] ?? []
    }

    var all: [SourcedQuestion] {
        topics.flatMap { questions(in: $0) }
    }

    @MainActor
    static func load(quizData: QuizDataServiceProtocol = QuizDataService.shared) async throws -> StudyLibrary {
        let profile = StudyProfile.shared
        return StudyLibrary(
            quizzes: try await quizData.getAllQuizzes(),
            license: profile.license,
            language: (profile.language ?? .english).code
        )
    }
}
