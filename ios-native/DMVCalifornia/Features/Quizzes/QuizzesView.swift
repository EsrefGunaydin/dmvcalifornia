import SwiftUI

// MARK: - Language Filter

enum LanguageFilter: String, CaseIterable {
    case all
    case english
    case spanish
    case turkish
    case chinese
    case arabic
    case armenian
    case farsi
    case hindi
    case korean
    case punjabi
    case russian
    case tagalog
    case vietnamese

    var displayName: String {
        switch self {
        case .all:        return "All languages"
        case .english:    return "English"
        case .spanish:    return "Spanish"
        case .turkish:    return "Turkish"
        case .chinese:    return "Chinese"
        case .arabic:     return "Arabic"
        case .armenian:   return "Armenian"
        case .farsi:      return "Farsi"
        case .hindi:      return "Hindi"
        case .korean:     return "Korean"
        case .punjabi:    return "Punjabi"
        case .russian:    return "Russian"
        case .tagalog:    return "Tagalog"
        case .vietnamese: return "Vietnamese"
        }
    }

    var flag: String {
        switch self {
        case .all:        return "🌐"
        case .english:    return "🇺🇸"
        case .spanish:    return "🇪🇸"
        case .turkish:    return "🇹🇷"
        case .chinese:    return "🇨🇳"
        case .arabic:     return "🇸🇦"
        case .armenian:   return "🇦🇲"
        case .farsi:      return "🇮🇷"
        case .hindi:      return "🇮🇳"
        case .korean:     return "🇰🇷"
        case .punjabi:    return "🇵🇰"
        case .russian:    return "🇷🇺"
        case .tagalog:    return "🇵🇭"
        case .vietnamese: return "🇻🇳"
        }
    }
}

// MARK: - Quizzes View

struct QuizzesView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @StateObject private var viewModel = QuizzesViewModel()

    /// Two across on iPhone, more on iPad.
    @Environment(\.horizontalSizeClass) private var widthClass
    private var gridColumns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: DMVTheme.Spacing.md), count: widthClass == .regular ? 4 : 2)
    }

    /// How many cards sit above the featured-test banner.
    private let cardsBeforePromo = 4

    /// The full practice test ("DMV Practice Test 2026") that the banner
    /// opens. It is an English quiz, so the banner only shows on the
    /// unfiltered English lists, and not at all if the quiz is missing.
    private var featuredQuiz: Quiz? {
        guard viewModel.searchQuery.isEmpty,
              viewModel.languageFilter == .all || viewModel.languageFilter == .english,
              viewModel.filteredQuizzes.count > cardsBeforePromo else { return nil }
        return viewModel.filteredQuizzes.first { $0.displayTitle.hasPrefix("DMV Practice Test") }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: DMVTheme.Spacing.lg) {
                    filterSection

                    // Quiz list
                    if viewModel.isLoading {
                        SkeletonGrid(columns: 2, rows: 4)
                    } else if viewModel.filteredQuizzes.isEmpty {
                        EmptyStateView(
                            icon: "doc.text",
                            title: "No Quizzes Found",
                            message: "Try adjusting your search or filter."
                        )
                        .padding(.top, DMVTheme.Spacing.xl)
                    } else if let featured = featuredQuiz {
                        quizGrid(Array(viewModel.filteredQuizzes.prefix(cardsBeforePromo)), indexOffset: 0)
                        featuredBanner(featured)
                        let rest = Array(viewModel.filteredQuizzes.dropFirst(cardsBeforePromo))
                        quizGrid(Array(rest.prefix(cardsBeforePromo)), indexOffset: cardsBeforePromo)
                        examBanner
                        quizGrid(Array(rest.dropFirst(cardsBeforePromo)), indexOffset: cardsBeforePromo * 2)
                    } else {
                        if viewModel.searchQuery.isEmpty {
                            examBanner
                        }
                        quizGrid(viewModel.filteredQuizzes, indexOffset: 0)
                    }
                }
                .padding(.horizontal)
                .padding(.top, DMVTheme.Spacing.sm)
                .padding(.bottom)
            }
            .safeAreaInset(edge: .top, spacing: 0) {
                header
            }

            // Banner ad
            AdaptiveBannerAdView()
                .padding(.horizontal)
        }
        .background(Color.dmvCanvas)
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await viewModel.loadQuizzes()
        }
        .refreshable {
            await viewModel.loadQuizzes()
        }
    }

    // MARK: - Header

    private var header: some View {
        SkylineHeader(title: "Tests", subtitle: "Prepare. Practice. Pass.")
    }

    // MARK: - Search and filters

    private var filterSection: some View {
        VStack(spacing: DMVTheme.Spacing.sm) {

            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.dmvTealDeep)
                TextField("Search quizzes...", text: $viewModel.searchQuery)
                if !viewModel.searchQuery.isEmpty {
                    Button {
                        viewModel.searchQuery = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.dmvTextTertiary)
                    }
                    .accessibilityLabel("Clear search")
                }
            }
            .padding()
            .background(Color.dmvCard)
            .cornerRadius(DMVTheme.CornerRadius.xl)
            .dmvShadow(DMVTheme.Shadow.sm)

            // Primary: language name dropdown
            Menu {
                ForEach(LanguageFilter.allCases, id: \.self) { filter in
                    Button {
                        viewModel.languageFilter = filter
                    } label: {
                        if viewModel.languageFilter == filter {
                            Label(
                                "\(filter.flag)  \(filter.displayName)  (\(viewModel.getCount(for: filter)))",
                                systemImage: "checkmark"
                            )
                        } else {
                            Text("\(filter.flag)  \(filter.displayName)  (\(viewModel.getCount(for: filter)))")
                        }
                    }
                }
            } label: {
                HStack(spacing: 8) {
                    Text(viewModel.languageFilter.flag)
                        .font(.system(size: 18))
                    Text(viewModel.languageFilter.displayName)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.dmvNavy)
                    Spacer()
                    Text("\(viewModel.getCount(for: viewModel.languageFilter))")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.dmvTealDeep)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(Color.dmvTealSoft))
                    Image(systemName: "chevron.down")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.dmvTextSecondary)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(Color.dmvCard)
                .cornerRadius(DMVTheme.CornerRadius.xl)
                .overlay(
                    RoundedRectangle(cornerRadius: DMVTheme.CornerRadius.xl)
                        .stroke(Color.dmvBorder, lineWidth: 1)
                )
            }

            // Secondary: flag chips for quick switching
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(LanguageFilter.allCases, id: \.self) { filter in
                        let isActive = viewModel.languageFilter == filter
                        Button {
                            viewModel.languageFilter = filter
                        } label: {
                            Text(filter.flag)
                                .font(.system(size: 18))
                                .frame(width: 40, height: 36)
                                .background(isActive ? Color.dmvTealSoft : Color.dmvCard)
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(isActive ? Color.dmvTealDeep : Color.dmvBorder, lineWidth: isActive ? 2 : 1)
                                )
                        }
                        .buttonStyle(.press)
                        .accessibilityLabel(filter.displayName)
                        .accessibilityAddTraits(isActive ? .isSelected : [])
                    }
                }
                .padding(.horizontal, 1)
                .padding(.vertical, 1)
            }
        }
    }

    // MARK: - Grid

    private func quizGrid(_ quizzes: [Quiz], indexOffset: Int) -> some View {
        LazyVGrid(columns: gridColumns, spacing: DMVTheme.Spacing.md) {
            ForEach(Array(quizzes.enumerated()), id: \.element.id) { index, quiz in
                QuizCard(
                    title: quiz.displayTitle,
                    questionsCount: quiz.questionsCount,
                    category: quiz.category,
                    slug: quiz.slug,
                    index: index + indexOffset
                ) {
                    coordinator.navigate(to: .quizDetail(quizId: quiz.id, quizTitle: quiz.displayTitle))
                }
                .cardEntrance(index: index + indexOffset)
            }
        }
    }

    // MARK: - Banners

    private func featuredBanner(_ quiz: Quiz) -> some View {
        PromoBanner(
            title: quiz.displayTitle,
            detail: "Not sure where to start? Take the full \(quiz.questionsCount)-question test.",
            button: "Start Now"
        ) {
            coordinator.navigate(to: .quizDetail(quizId: quiz.id, quizTitle: quiz.displayTitle))
        }
    }

    private var examBanner: some View {
        PromoBanner(
            title: "Practice exam",
            detail: "A new mix every time. Answers stay hidden until the end.",
            button: "Try it"
        ) {
            // The exam follows the language being looked at.
            if viewModel.languageFilter != .all {
                StudyProfile.shared.language = viewModel.languageFilter
            }
            coordinator.navigate(to: .examIntro)
        }
    }
}

// MARK: - Filter Chip (kept for potential reuse)

struct FilterChip: View {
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
                        .background(isSelected ? Color.white.opacity(0.2) : Color.dmvOrange.opacity(0.1))
                        .cornerRadius(10)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color.dmvOrange : Color.dmvCard)
            .foregroundColor(isSelected ? .white : .dmvText)
            .cornerRadius(DMVTheme.CornerRadius.full)
            .overlay(
                RoundedRectangle(cornerRadius: DMVTheme.CornerRadius.full)
                    .stroke(isSelected ? Color.clear : Color.dmvBorder, lineWidth: 1)
            )
        }
        .buttonStyle(.press)
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        QuizzesView()
            .environmentObject(AppCoordinator())
    }
}
