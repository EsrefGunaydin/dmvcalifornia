import SwiftUI

// MARK: - Tab Definition

enum Tab: Int, CaseIterable, Identifiable {
    case home
    case quizzes
    case flashcards
    case progress

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .home: return "Home"
        case .quizzes: return "Tests"
        case .flashcards: return "Flashcards"
        case .progress: return "Progress"
        }
    }

    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .quizzes: return "doc.text.fill"
        case .flashcards: return "rectangle.on.rectangle.fill"
        case .progress: return "chart.line.uptrend.xyaxis"
        }
    }
}

// MARK: - App Route

enum AppRoute: Hashable {
    case quizDetail(quizId: String, quizTitle: String)
    case quizResults(result: QuizResult, quizId: String, quizTitle: String)
    case flashcardDeck(flashcardSet: FlashcardSet)
    case bookmarks
    case about
    case intersectionLanding
    case intersectionLevel(levelId: String)
    case blog
}

// MARK: - App Coordinator

@MainActor
final class AppCoordinator: ObservableObject {
    @Published var selectedTab: Tab = .home
    @Published var shouldStartRandomQuiz = false

    /// One navigation stack per tab. A screen pushed on one tab stays on that
    /// tab, so switching tabs mid-quiz shows the other tab's own screen and the
    /// quiz is still there when the user comes back.
    @Published private var paths: [Tab: NavigationPath] = [:]

    /// The stack of the tab that is showing.
    var navigationPath: NavigationPath {
        get { paths[selectedTab] ?? NavigationPath() }
        set { paths[selectedTab] = newValue }
    }

    func pathBinding(for tab: Tab) -> Binding<NavigationPath> {
        Binding(
            get: { self.paths[tab] ?? NavigationPath() },
            set: { self.paths[tab] = $0 }
        )
    }

    private let quizDataService: QuizDataServiceProtocol

    init(quizDataService: QuizDataServiceProtocol = QuizDataService.shared) {
        self.quizDataService = quizDataService
        checkForSiriShortcutLaunch()
    }

    // MARK: - Siri Shortcut Handling

    private func checkForSiriShortcutLaunch() {
        if UserDefaults.standard.bool(forKey: "startRandomQuiz") {
            UserDefaults.standard.set(false, forKey: "startRandomQuiz")
            shouldStartRandomQuiz = true
        }
    }

    func startRandomQuiz() async {
        do {
            // Knowledge-test quizzes only: skip the special-interest ones.
            let quizzes = try await quizDataService.getQuizzes().filter {
                !QuizDataService.specialInterestCategories.contains($0.category ?? "")
            }
            guard let randomQuiz = quizzes.randomElement() else { return }

            switchTab(to: .quizzes)
            try? await Task.sleep(nanoseconds: 100_000_000)
            navigate(to: .quizDetail(quizId: randomQuiz.id, quizTitle: randomQuiz.title))
            shouldStartRandomQuiz = false
        } catch {
            print("[AppCoordinator] Failed to start random quiz: \(error)")
            shouldStartRandomQuiz = false
        }
    }

    // MARK: - Continue an unfinished quiz

    /// Set by "Continue" on Home. The quiz screen reads it once and restores
    /// the saved answers without showing its own "Continue Quiz?" question.
    private var resumeQuizId: String?

    func continueQuiz(_ progress: QuizProgress) {
        resumeQuizId = progress.quizId
        navigate(to: .quizDetail(quizId: progress.quizId, quizTitle: progress.quizTitle))
    }

    func consumeResumeRequest(for quizId: String) -> Bool {
        guard resumeQuizId == quizId else { return false }
        resumeQuizId = nil
        return true
    }

    // MARK: - Navigation Methods

    func navigate(to route: AppRoute) {
        var path = navigationPath
        path.append(route)
        navigationPath = path
    }

    func popToRoot() {
        navigationPath = NavigationPath()
    }

    func pop() {
        var path = navigationPath
        if !path.isEmpty {
            path.removeLast()
            navigationPath = path
        }
    }

    /// Moves to a tab from code (a button on another screen) and shows that
    /// tab's first screen. Taps on the tab bar itself keep each tab's stack.
    func switchTab(to tab: Tab) {
        selectedTab = tab
        paths[tab] = NavigationPath()
    }

    // MARK: - Deep Link Handling

    func handleDeepLink(_ url: URL) {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: true),
              let host = components.host else {
            return
        }

        switch host {
        case "quiz":
            if let quizId = components.queryItems?.first(where: { $0.name == "id" })?.value {
                switchTab(to: .quizzes)
                // Navigate to quiz after a brief delay to allow tab switch
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 100_000_000)
                    navigate(to: .quizDetail(quizId: quizId, quizTitle: ""))
                }
            }
        case "flashcards":
            switchTab(to: .flashcards)
        case "progress":
            switchTab(to: .progress)
        default:
            break
        }
    }
}
