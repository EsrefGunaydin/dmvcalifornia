import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @StateObject private var viewModel = HomeViewModel()
    @ObservedObject private var log = PracticeLog.shared
    @ObservedObject private var ads = AdSettingsStore.shared
    @ObservedObject private var profile = StudyProfile.shared
    @State private var showPlan = false
    @State private var scrolled: CGFloat = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Hero with badge
                headerSection
                    .background(
                        GeometryReader { geo in
                            Color.clear.preference(
                                key: HomeScrollOffset.self,
                                value: -geo.frame(in: .named("home")).minY
                            )
                        }
                    )

                VStack(spacing: DMVTheme.Spacing.xl) {
                    // Unfinished quiz
                    if let progress = viewModel.unfinishedQuiz {
                        continueCard(progress)
                    }

                    // Test date, readiness and mistakes
                    HomeStatusRow(
                        readiness: viewModel.readiness,
                        onEditPlan: { showPlan = true },
                        onShowReadiness: { coordinator.switchTab(to: .progress) },
                        onPracticeMistakes: { coordinator.practiceMistakes() }
                    )

                    // Quick Actions
                    quickActionsSection

                    // Topics, the 20 hardest, sign match, survival mode, study guide
                    moreWaysSection

                    // Below the study options and away from the buttons people
                    // tap most. Lazy, so an ad is only asked for when someone
                    // scrolls down here.
                    if viewModel.hasFinishedTest && ads.current.showsNative {
                        LazyVStack(spacing: 0) {
                            NativeAdView(style: .compact)
                                .frame(minHeight: 1)
                        }
                    }

                    // Blog (the website's articles, shown inside the app)
                    blogSection

                    // Features
                    featuresSection

                    // CTA
                    ctaSection

                    // Rate & Share
                    rateShareSection
                }
                .padding(.horizontal)
                .padding(.top, DMVTheme.Spacing.md)
                .padding(.bottom)
            }
        }
        .coordinateSpace(name: "home")
        .onPreferenceChange(HomeScrollOffset.self) { scrolled = $0 }
        .overlay(alignment: .top) {
            // Keeps the clock readable once the page is scrolled.
            GeometryReader { geo in
                LinearGradient.dmvHeader
                    .frame(height: geo.safeAreaInsets.top)
                    .offset(y: -geo.safeAreaInsets.top)
                    .opacity(min(max((scrolled - 90) / 60, 0), 1))
            }
            .allowsHitTesting(false)
        }
        .background(Color.dmvCanvas)
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await viewModel.loadData()
        }
        .onAppear {
            Task { await viewModel.refreshProgress() }
        }
        .sheet(isPresented: $showPlan) {
            StudyPlanSheet()
        }
    }

    // MARK: - Blog Section

    private var blogSection: some View {
        Button {
            coordinator.navigate(to: .blog)
        } label: {
            HStack(spacing: DMVTheme.Spacing.md) {
                ZStack {
                    Circle()
                        .fill(Color.dmvNavy)
                        .frame(width: 56, height: 56)
                    Image(systemName: "newspaper.fill")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("DMV Blog")
                        .font(.system(size: 19, weight: .bold, design: .rounded))
                        .foregroundColor(.dmvNavy)
                    Text("Guides on REAL ID, appointments and license renewals")
                        .font(DMVTheme.Typography.caption)
                        .foregroundColor(.dmvTextSecondary)
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: 0)

                CircleChevron(fill: .dmvNavy, tint: .white, size: 34)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.dmvCard)
            .cornerRadius(DMVTheme.CornerRadius.xl)
            .overlay(
                RoundedRectangle(cornerRadius: DMVTheme.CornerRadius.xl)
                    .stroke(Color.dmvNavy.opacity(0.18), lineWidth: 1.5)
            )
            .dmvShadow(DMVTheme.Shadow.sm)
        }
        .buttonStyle(.press)
        .accessibilityLabel("DMV Blog. Guides on REAL ID, appointments and license renewals")
    }

    // MARK: - Continue Card

    private func continueCard(_ progress: QuizProgress) -> some View {
        Button {
            coordinator.continueQuiz(progress)
        } label: {
            HStack(spacing: DMVTheme.Spacing.md) {
                ZStack {
                    Circle()
                        .fill(Color.dmvTealSoft)
                        .frame(width: 48, height: 48)
                    Image(systemName: "play.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.dmvTealDeep)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text("Continue where you left off")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(.dmvTealDeep)
                    Text(progress.quizTitle)
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundColor(.dmvNavy)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    Text("\(progress.answeredCount) of \(progress.totalQuestions) answered")
                        .font(DMVTheme.Typography.caption)
                        .foregroundColor(.dmvTextSecondary)
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color(hex: "E3EAF1"))
                            Capsule()
                                .fill(Color.dmvTealDeep)
                                .frame(width: geo.size.width * CGFloat(progress.answeredCount) / CGFloat(max(progress.totalQuestions, 1)))
                        }
                    }
                    .frame(height: 5)
                    .padding(.top, 4)
                    .accessibilityHidden(true)
                }

                Spacer(minLength: DMVTheme.Spacing.sm)

                CircleChevron()
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.dmvCard)
            .cornerRadius(DMVTheme.CornerRadius.xl)
            .overlay(
                RoundedRectangle(cornerRadius: DMVTheme.CornerRadius.xl)
                    .stroke(Color.dmvTealDeep.opacity(0.35), lineWidth: 1.5)
            )
            .dmvShadow(DMVTheme.Shadow.sm)
        }
        .buttonStyle(.press)
        .accessibilityLabel("Continue \(progress.quizTitle), \(progress.answeredCount) of \(progress.totalQuestions) answered")
    }

    // MARK: - Header Section

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: DMVTheme.Spacing.xs) {
            // Map, name and seal on one line
            HStack(spacing: DMVTheme.Spacing.md) {
                CaliforniaShape()
                    .fill(Color.white)
                    .frame(width: 78 * CaliforniaShape.aspectRatio, height: 78)
                    .accessibilityHidden(true)

                Text("DMV\nCalifornia")
                    .font(.system(size: 36, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                    .accessibilityLabel("DMV California")
                    .accessibilityAddTraits(.isHeader)

                Spacer(minLength: 0)

                // Same seal as the website's homepage
                SuccessSeal(size: 96)
            }
            .frame(height: 96)

            HStack(spacing: DMVTheme.Spacing.md) {
                Text("Your DMV Success Partner")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Spacer(minLength: 0)

                // Study streak, once there is one to keep
                if viewModel.streak.currentStreak > 0 {
                    HStack(spacing: 5) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 12, weight: .bold))
                        Text("\(viewModel.streak.currentStreak)-day streak")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(.dmvSunsetEnd)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(Color.white))
                    .fixedSize()
                    .accessibilityElement(children: .combine)
                }
            }
        }
        .padding(.horizontal)
        .padding(.top, DMVTheme.Spacing.xs)
        .padding(.bottom, 34)
        .frame(maxWidth: .infinity)
        .background(
            // Runs up behind the status bar.
            SkylineBackdrop(waveDepth: 20).padding(.top, -120).ignoresSafeArea(edges: .horizontal)
        )
    }

    // MARK: - Quick Actions Section

    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: DMVTheme.Spacing.md) {
            HStack {
                Text("Quick Start")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.dmvNavy)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Button {
                    coordinator.switchTab(to: .quizzes)
                } label: {
                    HStack(spacing: 5) {
                        Text("View all")
                        Image(systemName: "chevron.right").font(.system(size: 12, weight: .heavy))
                    }
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(.dmvTealDeep)
                    .frame(minHeight: 44)
                }
                .accessibilityLabel("View all tests")
            }

            HStack(spacing: DMVTheme.Spacing.md) {
                HomeQuickActionCard(
                    title: "Practice Tests",
                    subtitle: "\(viewModel.totalQuizzes) available",
                    icon: "checklist",
                    tint: Color(hex: "E5482D"),
                    fill: .dmvSunsetCard
                ) {
                    coordinator.switchTab(to: .quizzes)
                }

                HomeQuickActionCard(
                    title: "Practice Exam",
                    subtitle: "Pass or fail",
                    icon: "timer",
                    tint: Color(hex: "4F5BD5")
                ) {
                    coordinator.navigate(to: .examIntro)
                }
            }

            HStack(spacing: DMVTheme.Spacing.md) {
                HomeQuickActionCard(
                    title: "Flashcards",
                    subtitle: "\(viewModel.totalFlashcards) sets",
                    icon: "rectangle.on.rectangle.fill",
                    tint: .dmvTealDeep
                ) {
                    coordinator.switchTab(to: .flashcards)
                }

                HomeQuickActionCard(
                    title: "Intersection",
                    subtitle: "Who goes first?",
                    icon: "arrow.triangle.branch",
                    tint: .dmvTealDeep,
                    fill: .dmvLagoon
                ) {
                    coordinator.navigate(to: .intersectionLanding)
                }
            }
        }
    }

    // MARK: - More Ways to Study

    private var moreWaysSection: some View {
        VStack(alignment: .leading, spacing: DMVTheme.Spacing.md) {
            Text("More ways to study")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(.dmvNavy)
                .accessibilityAddTraits(.isHeader)

            studyRow("Study by topic", detail: "Practice just the part you find hard", icon: "books.vertical.fill", tint: Color(hex: "4F5BD5")) {
                coordinator.navigate(to: .topics(mode: .practice))
            }
            studyRow("20 hardest questions", detail: hardestDetail, icon: "list.number", tint: Color(hex: "7C5CD6")) {
                coordinator.openHardest()
            }
            studyRow(
                "Road sign match",
                detail: log.bestMatchTries > 0 ? "Your best is \(log.bestMatchTries) tries" : "Find each sign and its meaning",
                icon: "rectangle.grid.2x2.fill",
                tint: Color(hex: "2E9E5B")
            ) {
                coordinator.navigate(to: .signMatch)
            }
            studyRow(
                "Survival mode",
                detail: log.bestRun > 0 ? "Your best is \(log.bestRun) in a row" : "How far can you go without a mistake?",
                icon: "flame.fill",
                tint: Color(hex: "E5482D")
            ) {
                coordinator.playSurvival()
            }
            studyRow("Study guide", detail: "Read the questions with their answers", icon: "book.fill", tint: .dmvTealDeep) {
                coordinator.navigate(to: .topics(mode: .guide))
            }
        }
    }

    /// These questions exist in English only.
    private var hardestDetail: String {
        let isEnglish = (profile.language ?? .english) == .english
        return isEnglish ? "The ones that trip people up, explained" : "Explained one by one, in English"
    }

    private func studyRow(_ title: String, detail: String, icon: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: DMVTheme.Spacing.md) {
                QuizIconBadge(spec: QuizIconSpec(symbol: icon, tint: tint), size: 50)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundColor(.dmvNavy)
                    Text(detail)
                        .font(DMVTheme.Typography.subheadline)
                        .foregroundColor(.dmvTextSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                CircleChevron(size: 30)
            }
            .padding(DMVTheme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(TintedCardBackground(tint: tint))
            .cornerRadius(DMVTheme.CornerRadius.xl)
            .dmvShadow(DMVTheme.Shadow.sm)
        }
        .buttonStyle(.press)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title). \(detail)")
        .accessibilityAddTraits(.isButton)
    }

    // MARK: - Features Section

    private var featuresSection: some View {
        VStack(spacing: DMVTheme.Spacing.md) {
            FeatureRow(
                icon: "checkmark",
                title: "Official DMV Questions",
                description: "Practice with questions from the official California DMV handbook"
            ) {
                coordinator.switchTab(to: .quizzes)
            }
            .cardEntrance(index: 0)

            FeatureRow(
                icon: "bolt.fill",
                title: "Instant Feedback",
                description: "Get detailed explanations for every answer"
            ) {
                coordinator.switchTab(to: .quizzes)
            }
            .cardEntrance(index: 1)

            FeatureRow(
                icon: "chart.bar.fill",
                title: "Track Your Progress",
                description: "Compete with others on the leaderboard"
            ) {
                coordinator.switchTab(to: .progress)
            }
            .cardEntrance(index: 2)

            FeatureRow(
                icon: "checkmark.shield.fill",
                title: "Know When You're Ready",
                description: "See how your recent scores compare with the pass mark"
            ) {
                coordinator.switchTab(to: .progress)
            }
            .cardEntrance(index: 3)
        }
    }

    // MARK: - CTA Section

    private var ctaSection: some View {
        VStack(spacing: DMVTheme.Spacing.md) {
            // Animated car icon
            ZStack {
                // Glow effect
                Circle()
                    .fill(Color.dmvOrange.opacity(0.2))
                    .frame(width: 100, height: 100)
                    .blur(radius: 20)

                Image(systemName: "car.fill")
                    .font(.system(size: 48))
                    .foregroundColor(.dmvOrange)
                    .floating(yOffset: 6, duration: 2.5)
            }
            .heroAnimation()

            Text("Ready to Get Started?")
                .font(DMVTheme.Typography.title2)
                .foregroundColor(.dmvText)
                .staggeredAnimation(index: 1)

            Text("Start practicing now and ace your California DMV written test!")
                .font(DMVTheme.Typography.subheadline)
                .foregroundColor(.dmvTextSecondary)
                .multilineTextAlignment(.center)
                .staggeredAnimation(index: 2)

            // Pulsing start button
            Button {
                coordinator.switchTab(to: .quizzes)
            } label: {
                HStack(spacing: DMVTheme.Spacing.sm) {
                    Text("Start Practicing")
                        .font(DMVTheme.Typography.headline)
                    Image(systemName: "arrow.right")
                        .font(.system(size: 16, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, DMVTheme.Spacing.lg)
                .padding(.horizontal, DMVTheme.Spacing.xl)
                .background(
                    RoundedRectangle(cornerRadius: DMVTheme.CornerRadius.md)
                        .fill(Color.dmvOrange)
                )
            }
            .buttonStyle(.bounce)
            .pulse(minScale: 0.98, maxScale: 1.02, duration: 1.5)
            .glow(color: .dmvOrange, radius: 15)
            .staggeredAnimation(index: 3)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.dmvCard)
        .cornerRadius(DMVTheme.CornerRadius.lg)
        .dmvShadow(DMVTheme.Shadow.sm)
    }

    // MARK: - Rate & Share Section

    private var rateShareSection: some View {
        HStack(spacing: DMVTheme.Spacing.md) {
            // Rate App Button - Opens App Store directly
            Button(action: openAppStoreForRating) {
                HStack(spacing: 8) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 20))
                    Text("Rate App")
                        .font(DMVTheme.Typography.headline)
                }
                .foregroundColor(.dmvOrange)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.dmvCard)
                .cornerRadius(DMVTheme.CornerRadius.lg)
                .overlay(
                    RoundedRectangle(cornerRadius: DMVTheme.CornerRadius.lg)
                        .stroke(Color.dmvOrange, lineWidth: 2)
                )
            }

            // Share App Button
            ShareLink(
                item: URL(string: "https://apps.apple.com/app/dmv-california/id6754900213")!,
                subject: Text("DMV California App"),
                message: Text("Check out this app to help you pass the California DMV written test!")
            ) {
                HStack(spacing: 8) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 20))
                    Text("Share")
                        .font(DMVTheme.Typography.headline)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.dmvBlue)
                .cornerRadius(DMVTheme.CornerRadius.lg)
            }
            .buttonStyle(.press)
        }
    }

    private func openAppStoreForRating() {
        let appStoreID = "6754900213"
        // Use the standard App Store review URL format
        guard let url = URL(string: "https://apps.apple.com/app/id\(appStoreID)?action=write-review") else {
            return
        }
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
    }
}

// MARK: - Quick Action Card

/// Where Home is scrolled to, in points from the top.
private struct HomeScrollOffset: PreferenceKey {
    static let defaultValue: CGFloat = 0
    /// Adds up, because the views beside the header report the default 0.
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value += nextValue() }
}

struct HomeQuickActionCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let tint: Color
    /// A full-color card with white text. Without it the card is tinted.
    var fill: LinearGradient? = nil
    let action: () -> Void

    private var isFilled: Bool { fill != nil }

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: DMVTheme.Spacing.md) {
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(isFilled ? .white : tint)
                    .frame(width: 52, height: 52)
                    .background(RoundedRectangle(cornerRadius: 15).fill(Color.white.opacity(isFilled ? 0.24 : 0.85)))

                HStack(alignment: .bottom, spacing: 4) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(title)
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundColor(isFilled ? .white : .dmvNavy)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)

                        Text(subtitle)
                            .font(DMVTheme.Typography.footnote)
                            .foregroundColor(isFilled ? .white : Color(hex: "4A5568"))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }

                    Spacer(minLength: 0)

                    CircleChevron(fill: isFilled ? .white : tint.opacity(0.16), tint: tint, size: 30)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(DMVTheme.Spacing.lg)
            .background(ZStack {
                Color.dmvCard
                if let fill { fill } else { tint.opacity(0.11) }
            })
            .cornerRadius(DMVTheme.CornerRadius.xl)
            .shadow(color: tint.opacity(isFilled ? 0.28 : 0), radius: 9, x: 0, y: 5)
        }
        .buttonStyle(.press)
    }
}

// MARK: - Feature Row

struct FeatureRow: View {
    var icon: String = "checkmark"
    let title: String
    let description: String
    var action: (() -> Void)? = nil

    var body: some View {
        if let action {
            Button(action: action) { content(showsChevron: true) }
                .buttonStyle(.press)
        } else {
            content(showsChevron: false)
        }
    }

    private func content(showsChevron: Bool) -> some View {
        HStack(alignment: .center, spacing: DMVTheme.Spacing.md) {
            // Teal icon circle
            ZStack {
                Circle()
                    .fill(LinearGradient.dmvLagoon)
                    .frame(width: 46, height: 46)

                Image(systemName: icon)
                    .font(.system(size: 19, weight: .bold))
                    .foregroundColor(.white)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundColor(.dmvNavy)
                    .multilineTextAlignment(.leading)

                Text(description)
                    .font(DMVTheme.Typography.subheadline)
                    .foregroundColor(.dmvTextSecondary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)

            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.dmvTealDeep)
                    .accessibilityHidden(true)
            }
        }
        .padding()
        .background(Color.dmvCard)
        .cornerRadius(DMVTheme.CornerRadius.xl)
        .dmvShadow(DMVTheme.Shadow.sm)
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        HomeView()
            .environmentObject(AppCoordinator())
    }
}
