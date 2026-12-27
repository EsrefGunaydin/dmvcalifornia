import Foundation

// MARK: - Practice Log

/// Which questions were already practiced by topic, and the best results in
/// survival mode and road sign match.
/// It stays on the device.
@MainActor
final class PracticeLog: ObservableObject {
    static let shared = PracticeLog()

    static let sessionSize = 20
    /// A rest smaller than this joins the session before it.
    private static let smallestRest = 5

    /// "quiz id#question id" of each question answered in topic practice.
    @Published private(set) var practiced: Set<String>
    @Published private(set) var bestRun: Int
    /// Fewest tries to solve a board. 0 before the first one.
    @Published private(set) var bestMatchTries: Int

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        practiced = Set(defaults.stringArray(forKey: Constants.Storage.practicedQuestions) ?? [])
        bestRun = defaults.integer(forKey: Constants.Storage.survivalBest)
        bestMatchTries = defaults.integer(forKey: Constants.Storage.signMatchBest)
    }

    func practicedCount(in questions: [SourcedQuestion]) -> Int {
        questions.filter { practiced.contains($0.reference) }.count
    }

    /// The next questions of a topic, mixed, not yet practiced ones only. Once
    /// all of them were practiced the topic starts over.
    func session(from questions: [SourcedQuestion]) -> [SourcedQuestion] {
        var left = questions.filter { !practiced.contains($0.reference) }
        if left.isEmpty {
            practiced.subtract(questions.map { $0.reference })
            savePracticed()
            left = questions
        }
        let takesAll = left.count < Self.sessionSize + Self.smallestRest
        return Array(left.shuffled().prefix(takesAll ? left.count : Self.sessionSize))
    }

    func recordPracticed(_ reference: String) {
        guard practiced.insert(reference).inserted else { return }
        savePracticed()
    }

    func recordRun(_ length: Int) {
        guard length > bestRun else { return }
        bestRun = length
        defaults.set(length, forKey: Constants.Storage.survivalBest)
    }

    /// - Returns: true when it is a new best.
    func recordMatch(tries: Int) -> Bool {
        guard bestMatchTries == 0 || tries < bestMatchTries else { return false }
        bestMatchTries = tries
        defaults.set(tries, forKey: Constants.Storage.signMatchBest)
        return true
    }

    private func savePracticed() {
        defaults.set(practiced.sorted(), forKey: Constants.Storage.practicedQuestions)
    }
}
