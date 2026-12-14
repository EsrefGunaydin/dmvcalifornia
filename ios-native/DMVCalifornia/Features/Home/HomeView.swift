import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @StateObject private var viewModel = HomeViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Hero with badge
                headerSection

                VStack(spacing: DMVTheme.Spacing.xl) {
                    // Unfinished quiz
                    if let progress = viewModel.unfinishedQuiz {
                        continueCard(progress)
                    }

                    // Quick Actions
                    quickActionsSection

                    // Intersection game
                    intersectionSection

                    // Blog (the website's articles, shown inside the app)
                    blogSection

                    // Features
                    featuresSection

                    // CTA
                    ctaSection

                    // Rate & Share
                    rateShareSection
                }
                .padding()
            }
        }
        .background(Color.dmvCanvas)
        .sunsetNavigationBar(title: "DMV California")
        .task {
            await viewModel.loadData()
        }
        .onAppear {
            Task { await viewModel.refreshProgress() }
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
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: DMVTheme.Spacing.xs) {
                Text("DMV California")
                    .font(.system(size: 30, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(hex: "E5330F"))
                    .minimumScaleFactor(0.8)
                    .lineLimit(1)

                Text("Your DMV Success Partner")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(.dmvNavy)

                // Study streak, once there is one to keep
                if viewModel.streak.currentStreak > 0 {
                    HStack(spacing: 5) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 12, weight: .bold))
                        Text("\(viewModel.streak.currentStreak)-day streak")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(LinearGradient.dmvSunset))
                    .padding(.top, 4)
                    .accessibilityElement(children: .combine)
                }
            }

            Spacer(minLength: DMVTheme.Spacing.sm)

            // Same seal as the website's homepage
            SuccessSeal(size: 108)
        }
        .padding(.horizontal)
        .padding(.top, DMVTheme.Spacing.lg)
        .padding(.bottom, 64)
        .frame(maxWidth: .infinity)
        .background(
            ZStack {
                // Same photo as the website's homepage, with the same light
                // wash over it so the text stays readable.
                HighwayPhoto(alignment: .bottom)
                LinearGradient(
                    colors: [Color.white.opacity(0.88), Color.white.opacity(0.62), Color.white.opacity(0.10)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        )
        .clipped()
    }

    // MARK: - Quick Actions Section

    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: DMVTheme.Spacing.md) {
            BrandSectionTitle(title: "Quick Start")

            HStack(spacing: DMVTheme.Spacing.md) {
                // Practice Tests - Filled style
                HomeQuickActionCard(
                    title: "Practice Tests",
                    subtitle: "\(viewModel.totalQuizzes) Available",
                    icon: "doc.text.fill",
                    style: .filled
                ) {
                    coordinator.switchTab(to: .quizzes)
                }

                // Flashcards - Outline style
                HomeQuickActionCard(
                    title: "Flashcards",
                    subtitle: "\(viewModel.totalFlashcards) Sets",
                    icon: "rectangle.on.rectangle",
                    style: .outline
                ) {
                    coordinator.switchTab(to: .flashcards)
                }
            }
        }
    }

    // MARK: - Intersection Game Section

    private var intersectionSection: some View {
        Button {
            coordinator.navigate(to: .intersectionLanding)
        } label: {
            HStack(spacing: DMVTheme.Spacing.md) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 56, height: 56)
                    Image(systemName: "arrow.triangle.branch")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: DMVTheme.Spacing.sm) {
                        Text("Intersection")
                            .font(.system(size: 19, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        Text("NEW")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.dmvTealDeep)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(Color.white))
                    }
                    Text("Right-of-way puzzles: who goes first?")
                        .font(DMVTheme.Typography.caption)
                        .foregroundColor(.white.opacity(0.95))
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: 0)

                CircleChevron(fill: .white, tint: .dmvTealDeep, size: 34)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(LinearGradient.dmvLagoon)
            .cornerRadius(DMVTheme.CornerRadius.xl)
            .shadow(color: Color.dmvTealDeep.opacity(0.28), radius: 10, x: 0, y: 5)
        }
        .buttonStyle(.press)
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
                title: "Pass Guarantee",
                description: "Practice until you're ready to ace the real test"
            ) {
                coordinator.switchTab(to: .quizzes)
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

enum CardStyle {
    case filled
    case outline
}

struct HomeQuickActionCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let style: CardStyle
    let action: () -> Void

    private var isFilled: Bool { style == .filled }

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: DMVTheme.Spacing.md) {
                HStack(alignment: .top) {
                    Image(systemName: icon)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(isFilled ? .white : .dmvTealDeep)
                        .frame(width: 46, height: 46)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(isFilled ? Color.white.opacity(0.22) : Color.dmvTealSoft)
                        )

                    Spacer(minLength: 0)

                    CircleChevron(
                        fill: isFilled ? .white : .dmvTealDeep,
                        tint: isFilled ? Color(hex: "F4511E") : .white,
                        size: 30
                    )
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(isFilled ? .white : .dmvNavy)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)

                    Text(subtitle)
                        .font(DMVTheme.Typography.caption)
                        .foregroundColor(isFilled ? .white.opacity(0.92) : .dmvTealDeep)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(DMVTheme.Spacing.lg)
            .background(
                Group {
                    if isFilled {
                        LinearGradient.dmvSunsetCard
                    } else {
                        Color.dmvCard
                    }
                }
            )
            .cornerRadius(DMVTheme.CornerRadius.xl)
            .overlay(
                RoundedRectangle(cornerRadius: DMVTheme.CornerRadius.xl)
                    .stroke(Color.dmvTealDeep.opacity(0.55), lineWidth: isFilled ? 0 : 1.5)
            )
            .shadow(
                color: (isFilled ? Color(hex: "F4511E") : Color.dmvTealDeep).opacity(isFilled ? 0.30 : 0.12),
                radius: 10, x: 0, y: 5
            )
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
