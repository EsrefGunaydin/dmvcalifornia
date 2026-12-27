import Foundation

// MARK: - Mistake Bank

/// The saved list behind "Practice your mistakes". It stays on the device.
@MainActor
final class MistakeBank: ObservableObject {
    static let shared = MistakeBank()

    @Published private(set) var list: MistakeList

    private let defaults: UserDefaults
    private let quizData: QuizDataServiceProtocol
    private let storage: StorageServiceProtocol
    private var preparing: Task<Void, Never>?

    init(
        defaults: UserDefaults = .standard,
        quizData: QuizDataServiceProtocol = QuizDataService.shared,
        storage: StorageServiceProtocol = StorageService.shared
    ) {
        self.defaults = defaults
        self.quizData = quizData
        self.storage = storage
        list = Self.saved(in: defaults) ?? MistakeList()
    }

    var count: Int { list.items.count }

    /// Call when the app opens. The first time, it fills the list from the
    /// tests already in the history. Safe to call again.
    func prepare() async {
        if preparing == nil {
            preparing = Task {
                guard let quizzes = await allQuizzes() else { return }
                if Self.saved(in: defaults) == nil && list.items.isEmpty {
                    list = MistakeList.from(attempts: await storage.getQuizHistory(), quizzes: quizzes)
                } else {
                    list.removeMissing(from: SourcedQuestion.all(in: quizzes))
                }
                save()
            }
        }
        await preparing?.value
    }

    func record(_ question: Question, quizId: String, correct: Bool) {
        let before = list
        list.record(question, quizId: quizId, correct: correct)
        if list != before { save() }
    }

    /// The next questions to practice, mixed. Ones not yet answered right
    /// come before ones that need a second right answer.
    func session() async -> [SourcedQuestion] {
        await prepare()
        guard let quizzes = await allQuizzes() else { return [] }
        let waiting = Set(list.items.filter { $0.timesRight > 0 }.map { $0.key })
        let all = list.resolve(in: SourcedQuestion.all(in: quizzes)).shuffled()
        let ordered = all.filter { !waiting.contains($0.question.contentKey) }
            + all.filter { waiting.contains($0.question.contentKey) }
        return Array(ordered.prefix(MistakeList.sessionSize))
    }

    /// Every quiz a missed question can come from.
    private func allQuizzes() async -> [Quiz]? {
        guard let quizzes = try? await quizData.getAllQuizzes() else { return nil }
        guard let hardest = try? await quizData.getHardestQuiz() else { return quizzes }
        return quizzes + [hardest]
    }

    private func save() {
        defaults.set(try? JSONEncoder().encode(list), forKey: Constants.Storage.mistakes)
    }

    private static func saved(in defaults: UserDefaults) -> MistakeList? {
        defaults.data(forKey: Constants.Storage.mistakes)
            .flatMap { try? JSONDecoder().decode(MistakeList.self, from: $0) }
    }
}
