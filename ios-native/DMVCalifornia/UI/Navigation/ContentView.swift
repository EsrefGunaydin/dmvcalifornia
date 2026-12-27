import SwiftUI

// MARK: - Content View (Main App Container)

struct ContentView: View {
    @EnvironmentObject private var coordinator: AppCoordinator

    var body: some View {
        TabView(selection: $coordinator.selectedTab) {
            // Home Tab
            NavigationStack(path: coordinator.pathBinding(for: .home)) {
                HomeView()
                    .navigationDestination(for: AppRoute.self) { route in
                        destinationView(for: route)
                    }
            }
            .tabItem {
                Label(Tab.home.title, image: Tab.home.icon)
            }
            .tag(Tab.home)

            // Quizzes Tab
            NavigationStack(path: coordinator.pathBinding(for: .quizzes)) {
                QuizzesView()
                    .navigationDestination(for: AppRoute.self) { route in
                        destinationView(for: route)
                    }
            }
            .tabItem {
                Label(Tab.quizzes.title, image: Tab.quizzes.icon)
            }
            .tag(Tab.quizzes)

            // Flashcards Tab
            NavigationStack(path: coordinator.pathBinding(for: .flashcards)) {
                FlashcardsListView()
                    .navigationDestination(for: AppRoute.self) { route in
                        destinationView(for: route)
                    }
            }
            .tabItem {
                Label(Tab.flashcards.title, image: Tab.flashcards.icon)
            }
            .tag(Tab.flashcards)

            // Progress Tab
            NavigationStack(path: coordinator.pathBinding(for: .progress)) {
                ProgressScreenView()
                    .navigationDestination(for: AppRoute.self) { route in
                        destinationView(for: route)
                    }
            }
            .tabItem {
                Label(Tab.progress.title, image: Tab.progress.icon)
            }
            .tag(Tab.progress)

            // Settings Tab
            NavigationStack(path: coordinator.pathBinding(for: .settings)) {
                SettingsView()
                    .navigationDestination(for: AppRoute.self) { route in
                        destinationView(for: route)
                    }
            }
            .tabItem {
                Label(Tab.settings.title, image: Tab.settings.icon)
            }
            .tag(Tab.settings)
        }
        .tint(.dmvOrange)
        .task {
            // Handle Siri shortcut launch
            if coordinator.shouldStartRandomQuiz {
                await coordinator.startRandomQuiz()
            }
        }
        .onChange(of: coordinator.shouldStartRandomQuiz) { shouldStart in
            if shouldStart {
                Task {
                    await coordinator.startRandomQuiz()
                }
            }
        }
    }

    // MARK: - Destination View Builder

    @ViewBuilder
    private func destinationView(for route: AppRoute) -> some View {
        switch route {
        case .quizDetail(let quizId, let quizTitle):
            QuizDetailView(quizId: quizId, quizTitle: quizTitle)
                // "Practice your mistakes" can replace the quiz at the same
                // place in the stack. Without this the new screen would keep
                // the old quiz and its questions.
                .id(quizId)
        case .quizResults(let result, let quizId, let quizTitle):
            QuizResultsView(result: result, quizId: quizId, quizTitle: quizTitle)
        case .flashcardDeck(let flashcardSet):
            FlashcardDeckView(flashcardSet: flashcardSet)
        case .examIntro:
            ExamIntroView()
        case .mistakesDone(let summary):
            MistakesDoneView(summary: summary)
        case .topics(let mode):
            TopicsView(mode: mode)
        case .studyGuide(let topic):
            StudyGuideView(topic: topic)
        case .signMatch:
            SignMatchView()
        case .practiceDone(let summary):
            PracticeDoneView(summary: summary)
        case .bookmarks:
            BookmarksView()
        case .about:
            AboutView()
        case .intersectionLanding:
            IntersectionLandingView()
        case .intersectionLevel(let levelId):
            IntersectionLevelView(levelId: levelId)
        case .blog:
            BlogView()
        }
    }
}

// MARK: - Preview

#Preview {
    ContentView()
        .environmentObject(AppCoordinator())
}
