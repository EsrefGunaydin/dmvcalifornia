import SwiftUI
import Combine

// MARK: - Flashcards List

struct FlashcardsListView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @StateObject private var viewModel = FlashcardsListViewModel()

    /// Two across on iPhone, more on iPad.
    @Environment(\.horizontalSizeClass) private var widthClass
    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible()), count: widthClass == .regular ? 4 : 2)
    }

    var body: some View {
        VStack(spacing: 0) {
            // Language Filter
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: DMVTheme.Spacing.sm) {
                        ForEach(LanguageFilter.allCases, id: \.self) { filter in
                            FlashcardFilterChip(
                                title: filter == .all ? "All" : filter.flag,
                                isSelected: viewModel.languageFilter == filter,
                                count: viewModel.getCount(for: filter)
                            ) {
                                viewModel.languageFilter = filter
                            }
                            .accessibilityLabel("\(filter.displayName), \(viewModel.getCount(for: filter)) sets")
                            .accessibilityAddTraits(viewModel.languageFilter == filter ? .isSelected : [])
                            .id(filter)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 1)
                }
                // The study language can be far down the row.
                .onChange(of: viewModel.isLoading) { isLoading in
                    if !isLoading { proxy.scrollTo(viewModel.languageFilter, anchor: .center) }
                }
                .onChange(of: viewModel.languageFilter) { filter in
                    withAnimation { proxy.scrollTo(filter, anchor: .center) }
                }
            }
            .padding(.vertical, DMVTheme.Spacing.sm)

            // Flashcard List
            if viewModel.isLoading {
                ScrollView {
                    SkeletonGrid(columns: 2, rows: 3)
                }
            } else if viewModel.filteredFlashcardSets.isEmpty {
                EmptyStateView(
                    icon: "rectangle.on.rectangle",
                    title: "No Flashcards",
                    message: "Flashcard sets will appear here."
                )
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: DMVTheme.Spacing.md) {
                        ForEach(Array(viewModel.filteredFlashcardSets.enumerated()), id: \.element.id) { index, set in
                            FlashcardSetCard(
                                title: set.displayTitle,
                                cardsCount: set.cardsCount,
                                category: set.category,
                                index: index
                            ) {
                                coordinator.navigate(to: .flashcardDeck(flashcardSet: set))
                            }
                        }
                    }
                    .padding()
                }
            }

            // Banner Ad at bottom
            AdaptiveBannerAdView()
                .padding(.horizontal)
        }
        .background(Color.dmvCanvas)
        .safeAreaInset(edge: .top, spacing: 0) {
            SkylineHeader(title: "Flashcards", subtitle: "Flip, remember, repeat.")
        }
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await viewModel.loadFlashcards()
        }
    }
}

// MARK: - Flashcard Filter Chip

struct FlashcardFilterChip: View {
    let title: String
    let isSelected: Bool
    let count: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))

                if count > 0 {
                    Text("\(count)")
                        .font(.system(size: 12))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(isSelected ? Color.white.opacity(0.2) : Color.dmvTealSoft)
                        .cornerRadius(10)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color.dmvTealDeep : Color.dmvCard)
            .foregroundColor(isSelected ? .white : .dmvText)
            .cornerRadius(DMVTheme.CornerRadius.full)
            .overlay(
                RoundedRectangle(cornerRadius: DMVTheme.CornerRadius.full)
                    .stroke(isSelected ? Color.clear : Color.dmvBorder, lineWidth: 1)
            )
        }
    }
}

// MARK: - ViewModel

@MainActor
final class FlashcardsListViewModel: ObservableObject {
    @Published var filteredFlashcardSets: [FlashcardSet] = []
    @Published var isLoading = false
    @Published var error: Error?
    /// Starts on the study language.
    @Published var languageFilter: LanguageFilter = StudyProfile.shared.language ?? .all {
        didSet {
            applyFilter()
        }
    }

    private let quizDataService: QuizDataServiceProtocol
    private var setsByLanguage: [LanguageFilter: [FlashcardSet]] = [:]
    private var languageWatch: AnyCancellable?

    init(quizDataService: QuizDataServiceProtocol = QuizDataService.shared) {
        self.quizDataService = quizDataService

        // The language was changed in Settings while this list was built.
        languageWatch = StudyProfile.shared.$language
            .dropFirst()
            .sink { [weak self] in self?.languageFilter = $0 ?? .all }
    }

    func loadFlashcards() async {
        isLoading = true
        do {
            for language in LanguageFilter.allCases {
                setsByLanguage[language] = try await quizDataService.getFlashcardSets(for: language)
            }
            applyFilter()
        } catch {
            self.error = error
        }
        isLoading = false
    }

    func getCount(for filter: LanguageFilter) -> Int {
        setsByLanguage[filter]?.count ?? 0
    }

    private func applyFilter() {
        filteredFlashcardSets = setsByLanguage[languageFilter] ?? []
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        FlashcardsListView()
            .environmentObject(AppCoordinator())
    }
}
