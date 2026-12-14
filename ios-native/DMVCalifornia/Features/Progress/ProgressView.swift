import SwiftUI
import Charts

struct ProgressScreenView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @StateObject private var viewModel = ProgressViewModel()

    /// The bar the user tapped in the scores chart. Nil shows the latest test.
    @State private var selectedScoreSlot: String?

    private var hasResults: Bool { viewModel.stats.totalQuizzes > 0 }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: DMVTheme.Spacing.lg) {
                    if !viewModel.hasLoaded {
                        // Saved results load in a moment; show nothing rather
                        // than a "no tests yet" card that would then vanish.
                        EmptyView()
                    } else {
                    streakCard

                    if hasResults {
                        statsRow

                        if viewModel.scoreHistory.count >= 2 {
                            scoresCard
                        }

                        if !viewModel.weakAreas.isEmpty {
                            weakAreasCard
                        }

                        bookmarksCard

                        if !viewModel.recentActivity.isEmpty {
                            recentTestsCard
                        }
                    } else {
                        // Questions can be bookmarked before a quiz is ever
                        // finished, so the way in must exist here too.
                        if !viewModel.bookmarks.isEmpty {
                            bookmarksCard
                        }

                        emptyCard
                    }
                    }
                }
                .padding(.horizontal)
                .padding(.top, DMVTheme.Spacing.sm)
                .padding(.bottom)
            }
            .safeAreaInset(edge: .top, spacing: 0) {
                header
            }

            // Banner Ad at bottom
            AdaptiveBannerAdView()
                .padding(.horizontal)
        }
        .background(Color.dmvCanvas)
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await viewModel.loadData()
        }
        .refreshable {
            await viewModel.loadData()
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Progress")
                    .font(.system(size: 32, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .accessibilityAddTraits(.isHeader)

                Text("Your scores, streak and saved questions")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.94))
            }

            Spacer(minLength: DMVTheme.Spacing.md)

            Button {
                coordinator.navigate(to: .about)
            } label: {
                Image(systemName: "info")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(Color.white.opacity(0.22)))
                    .overlay(Circle().stroke(Color.white.opacity(0.35), lineWidth: 1))
            }
            .buttonStyle(.press)
            .accessibilityLabel("About this app")
        }
        .padding(.horizontal)
        .padding(.top, DMVTheme.Spacing.sm)
        .padding(.bottom, 34)
        .background(
            ZStack {
                // The website's highway photo, showing faintly through the orange
                HighwayPhoto(alignment: .trailing)
                LinearGradient.dmvSunset.opacity(0.84)
            }
            .clipShape(WaveBottom(depth: 18))
            .ignoresSafeArea(edges: .top)
        )
    }

    // MARK: - Streak Card

    private var streakCard: some View {
        let streak = viewModel.streak
        let week = StreakWeek(streak: streak)

        return VStack(alignment: .leading, spacing: DMVTheme.Spacing.lg) {
            HStack(spacing: DMVTheme.Spacing.md) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 52, height: 52)
                    .background(Circle().fill(Color.white.opacity(0.22)))

                VStack(alignment: .leading, spacing: 2) {
                    Text(streak.currentStreak == 0 ? "No streak yet" : "\(streak.currentStreak)-day streak")
                        .font(.system(size: 24, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)

                    Text(streakMessage(studiedToday: week.studiedToday))
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.94))
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)
            }
            .accessibilityElement(children: .combine)

            // The last seven days, today on the right
            HStack(spacing: 0) {
                ForEach(week.days) { day in
                    VStack(spacing: 6) {
                        ZStack {
                            Circle()
                                .fill(day.studied ? Color.white : Color.white.opacity(0.2))
                            if day.studied {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 11, weight: .heavy))
                                    .foregroundColor(.dmvSunsetEnd)
                            }
                            if day.isToday {
                                Circle()
                                    .stroke(Color.white, lineWidth: 2)
                                    .padding(-4)
                            }
                        }
                        .frame(width: 26, height: 26)

                        Text(day.letter)
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(.white.opacity(day.isToday ? 1 : 0.8))
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Studied on \(week.days.filter { $0.studied }.count) of the last 7 days")

            // Nothing to report before the first study day
            if streak.totalDaysStudied > 0 {
                HStack(spacing: DMVTheme.Spacing.sm) {
                    streakFact(value: streak.longestStreak, label: streak.longestStreak == 1 ? "day best streak" : "days best streak")
                    streakFact(value: streak.totalDaysStudied, label: streak.totalDaysStudied == 1 ? "day studied" : "days studied")
                }
            }
        }
        .padding(DMVTheme.Spacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LinearGradient.dmvSunsetCard)
        .cornerRadius(DMVTheme.CornerRadius.xl)
        .dmvShadow(DMVTheme.Shadow.md)
    }

    private func streakFact(value: Int, label: String) -> some View {
        HStack(spacing: 6) {
            Text("\(value)")
                .font(.system(size: 16, weight: .heavy, design: .rounded))
            Text(label)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .foregroundColor(.white)
        .padding(.horizontal, DMVTheme.Spacing.md)
        .padding(.vertical, DMVTheme.Spacing.sm)
        .frame(maxWidth: .infinity)
        .background(Capsule().fill(Color.white.opacity(0.18)))
        .accessibilityElement(children: .combine)
    }

    private func streakMessage(studiedToday: Bool) -> String {
        if viewModel.streak.currentStreak == 0 {
            return "Finish a test or a flashcard set today to start one."
        }
        return studiedToday ? "Today is done. Come back tomorrow." : "Study today to keep it going."
    }

    // MARK: - Stats Row

    private var statsRow: some View {
        HStack(spacing: DMVTheme.Spacing.md) {
            ProgressStatTile(
                value: "\(viewModel.stats.totalQuizzes)",
                label: viewModel.stats.totalQuizzes == 1 ? "Test taken" : "Tests taken",
                icon: "doc.text.fill"
            )
            ProgressStatTile(
                value: "\(Int(viewModel.stats.averageScore.rounded()))%",
                label: "Average",
                icon: "chart.line.uptrend.xyaxis"
            )
            ProgressStatTile(
                value: "\(Int(viewModel.stats.bestScore.rounded()))%",
                label: "Best score",
                icon: "trophy.fill"
            )
        }
    }

    // MARK: - Scores Card

    /// Bars always sit in ten slots, so two results and ten results draw
    /// bars of the same width, filling from the left.
    private static let scoreSlots = (1...10).map(String.init)

    /// Teal for the score bars. Checked against the white card for contrast.
    private static let scoreBarColor = Color(hex: "0A97A3")

    private var scorePoints: [ScorePoint] {
        viewModel.scoreHistory.suffix(Self.scoreSlots.count).enumerated().map { index, entry in
            ScorePoint(slot: Self.scoreSlots[index], entry: entry)
        }
    }

    private var scoresCard: some View {
        let points = scorePoints
        let shown = points.first { $0.slot == selectedScoreSlot } ?? points.last
        let isLatest = shown?.slot == points.last?.slot

        return ProgressCard(title: "Recent scores") {
            VStack(alignment: .leading, spacing: DMVTheme.Spacing.md) {
                // The test the chart is pointing at: the latest, or the bar
                // the user tapped.
                if let shown {
                    HStack(alignment: .firstTextBaseline, spacing: DMVTheme.Spacing.md) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(isLatest ? "Latest test" : shown.entry.date.formatted(date: .abbreviated, time: .omitted))
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundColor(.dmvTealDeep)
                            Text(shown.entry.quizTitle)
                                .font(DMVTheme.Typography.subheadline)
                                .foregroundColor(.dmvText)
                                .lineLimit(1)
                        }
                        Spacer(minLength: 0)
                        Text("\(Int(shown.entry.percentage.rounded()))%")
                            .font(.system(size: 28, weight: .heavy, design: .rounded))
                            .foregroundColor(.dmvNavy)
                    }
                    .accessibilityElement(children: .combine)
                }

                Chart {
                    ForEach(points) { point in
                        BarMark(
                            x: .value("Test", point.slot),
                            y: .value("Score", point.entry.percentage),
                            width: .fixed(16)
                        )
                        .clipShape(UnevenRoundedRectangle(topLeadingRadius: 4, topTrailingRadius: 4))
                        .foregroundStyle(Self.scoreBarColor.opacity(shown?.slot == point.slot ? 1 : 0.5))
                        .accessibilityLabel(point.entry.quizTitle)
                        .accessibilityValue("\(Int(point.entry.percentage.rounded())) percent")
                    }

                    RuleMark(y: .value("Pass mark", Constants.Quiz.passingScore))
                        .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                        .foregroundStyle(Color.dmvNavy.opacity(0.55))
                }
                .chartXScale(domain: Self.scoreSlots)
                .chartYScale(domain: 0...100)
                .chartXAxis(.hidden)
                .chartYAxis {
                    AxisMarks(position: .leading, values: [0, 50, 100]) { value in
                        AxisGridLine()
                            .foregroundStyle(Color.dmvBorder)
                        AxisValueLabel {
                            if let number = value.as(Int.self) {
                                Text("\(number)%")
                                    .font(.system(size: 11))
                                    .foregroundColor(.dmvTextSecondary)
                            }
                        }
                    }
                }
                .chartOverlay { proxy in
                    GeometryReader { geo in
                        Rectangle()
                            .fill(Color.clear)
                            .contentShape(Rectangle())
                            .onTapGesture { location in
                                let x = location.x - geo[proxy.plotAreaFrame].origin.x
                                guard let slot = proxy.value(atX: x, as: String.self),
                                      points.contains(where: { $0.slot == slot }) else {
                                    selectedScoreSlot = nil
                                    return
                                }
                                selectedScoreSlot = (slot == selectedScoreSlot) ? nil : slot
                            }
                    }
                }
                .frame(height: 150)

                HStack(spacing: 6) {
                    DashedRuleSwatch()
                    Text("Pass mark \(Constants.Quiz.passingScore)%")
                    Spacer(minLength: DMVTheme.Spacing.sm)
                    Text("Oldest to newest. Tap a bar for details.")
                        .multilineTextAlignment(.trailing)
                }
                .font(.system(size: 12))
                .foregroundColor(.dmvTextSecondary)
            }
        }
    }

    // MARK: - Weak Areas Card

    private var weakAreasCard: some View {
        // Most missed first; ties in name order so rows do not swap between visits
        let areas = viewModel.weakAreas.sorted {
            $0.wrongCount != $1.wrongCount ? $0.wrongCount > $1.wrongCount : $0.category < $1.category
        }.prefix(4)
        let most = max(areas.map { $0.wrongCount }.max() ?? 1, 1)

        return ProgressCard(title: "Topics to review") {
            VStack(spacing: DMVTheme.Spacing.md) {
                ForEach(Array(areas)) { area in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(area.category)
                                .font(DMVTheme.Typography.subheadline)
                                .foregroundColor(.dmvText)
                                .lineLimit(1)
                            Spacer(minLength: DMVTheme.Spacing.sm)
                            Text("\(area.wrongCount) missed")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundColor(.dmvTextSecondary)
                        }

                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Color.dmvCanvas)
                                Capsule()
                                    .fill(Color(hex: "F4511E"))
                                    .frame(width: max(geo.size.width * CGFloat(area.wrongCount) / CGFloat(most), 8))
                            }
                        }
                        .frame(height: 8)
                        .accessibilityHidden(true)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    // MARK: - Bookmarks Card

    private var bookmarksCard: some View {
        Button {
            coordinator.navigate(to: .bookmarks)
        } label: {
            HStack(spacing: DMVTheme.Spacing.md) {
                Image(systemName: "bookmark.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.dmvTealDeep)
                    .frame(width: 46, height: 46)
                    .background(Circle().fill(Color.dmvTealSoft))

                VStack(alignment: .leading, spacing: 2) {
                    Text("Saved questions")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundColor(.dmvNavy)

                    Text(viewModel.bookmarks.isEmpty
                         ? "Tap the bookmark on any question to save it"
                         : "\(viewModel.bookmarks.count) question\(viewModel.bookmarks.count == 1 ? "" : "s") saved")
                        .font(DMVTheme.Typography.caption)
                        .foregroundColor(.dmvTextSecondary)
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: 0)

                CircleChevron()
            }
            .padding(DMVTheme.Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.dmvCard)
            .cornerRadius(DMVTheme.CornerRadius.xl)
            .dmvShadow(DMVTheme.Shadow.sm)
        }
        .buttonStyle(.press)
    }

    // MARK: - Recent Tests Card

    private var recentTestsCard: some View {
        let attempts = Array(viewModel.recentActivity.prefix(5))

        return ProgressCard(title: "Recent tests") {
            VStack(spacing: 0) {
                ForEach(Array(attempts.enumerated()), id: \.element.id) { index, attempt in
                    if index > 0 {
                        Divider().overlay(Color.dmvBorder)
                    }

                    HStack(spacing: DMVTheme.Spacing.md) {
                        // Pass or fail is carried by the icon's shape and the
                        // word next to the score, not by color alone.
                        Image(systemName: attempt.passed ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(attempt.passed ? .dmvSuccess : .dmvError)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(attempt.quizTitle)
                                .font(DMVTheme.Typography.subheadline)
                                .foregroundColor(.dmvText)
                                .lineLimit(1)

                            Text(attempt.completedAt, style: .date)
                                .font(DMVTheme.Typography.caption)
                                .foregroundColor(.dmvTextSecondary)
                        }

                        Spacer(minLength: DMVTheme.Spacing.sm)

                        VStack(alignment: .trailing, spacing: 2) {
                            Text("\(Int(attempt.percentage.rounded()))%")
                                .font(.system(size: 17, weight: .heavy, design: .rounded))
                                .foregroundColor(.dmvNavy)
                            Text(attempt.passed ? "Passed" : "Not passed")
                                .font(.system(size: 11, weight: .semibold, design: .rounded))
                                .foregroundColor(.dmvTextSecondary)
                        }
                    }
                    .padding(.vertical, DMVTheme.Spacing.md)
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.vertical, -DMVTheme.Spacing.md)
        }
    }

    // MARK: - Empty Card

    private var emptyCard: some View {
        VStack(spacing: DMVTheme.Spacing.lg) {
            Image(systemName: "chart.bar.fill")
                .font(.system(size: 30, weight: .bold))
                .foregroundColor(.dmvTealDeep)
                .frame(width: 72, height: 72)
                .background(Circle().fill(Color.dmvTealSoft))

            VStack(spacing: DMVTheme.Spacing.sm) {
                Text("No tests taken yet")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.dmvNavy)

                Text("Finish a practice test and your scores and the topics you miss most show up here.")
                    .font(DMVTheme.Typography.subheadline)
                    .foregroundColor(.dmvTextSecondary)
                    .multilineTextAlignment(.center)
            }

            DMVButton("Take a practice test", style: .primary) {
                coordinator.switchTab(to: .quizzes)
            }
        }
        .padding(DMVTheme.Spacing.xl)
        .frame(maxWidth: .infinity)
        .background(Color.dmvCard)
        .cornerRadius(DMVTheme.CornerRadius.xl)
        .dmvShadow(DMVTheme.Shadow.sm)
    }
}

// MARK: - Pieces

/// White card with a title, used for each section of the screen.
private struct ProgressCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: DMVTheme.Spacing.lg) {
            Text(title)
                .font(.system(size: 19, weight: .bold, design: .rounded))
                .foregroundColor(.dmvNavy)
                .accessibilityAddTraits(.isHeader)

            content
        }
        .padding(DMVTheme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.dmvCard)
        .cornerRadius(DMVTheme.CornerRadius.xl)
        .dmvShadow(DMVTheme.Shadow.sm)
    }
}

private struct ProgressStatTile: View {
    let value: String
    let label: String
    let icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: DMVTheme.Spacing.sm) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(.dmvTealDeep)
                .frame(width: 34, height: 34)
                .background(Circle().fill(Color.dmvTealSoft))

            Text(value)
                .font(.system(size: 26, weight: .heavy, design: .rounded))
                .foregroundColor(.dmvNavy)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(label)
                .font(DMVTheme.Typography.caption)
                .foregroundColor(.dmvTextSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(DMVTheme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.dmvCard)
        .cornerRadius(DMVTheme.CornerRadius.xl)
        .dmvShadow(DMVTheme.Shadow.sm)
        .accessibilityElement(children: .combine)
    }
}

/// The dashed line from the chart, for its key.
private struct DashedRuleSwatch: View {
    var body: some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: 1))
            path.addLine(to: CGPoint(x: 22, y: 1))
        }
        .stroke(Color.dmvNavy.opacity(0.55), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
        .frame(width: 22, height: 2)
        .accessibilityHidden(true)
    }
}

private struct ScorePoint: Identifiable {
    let slot: String
    let entry: ScoreHistoryEntry
    var id: String { slot }
}

/// The last seven days and which of them belong to the current streak.
private struct StreakWeek {
    struct Day: Identifiable {
        let id: Int
        let letter: String
        let studied: Bool
        let isToday: Bool
    }

    let days: [Day]
    let studiedToday: Bool

    init(streak: StudyStreak, today: Date = Date(), calendar: Calendar = .current) {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"

        // A streak is a run of days ending on the last study day.
        var studiedKeys = Set<String>()
        if streak.currentStreak > 0, let last = formatter.date(from: streak.lastStudyDate) {
            for offset in 0..<min(streak.currentStreak, 7) {
                if let day = calendar.date(byAdding: .day, value: -offset, to: last) {
                    studiedKeys.insert(formatter.string(from: day))
                }
            }
        }

        let todayKey = formatter.string(from: today)
        studiedToday = studiedKeys.contains(todayKey)
        days = (0..<7).reversed().compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            return Day(
                id: offset,
                letter: date.formatted(.dateTime.weekday(.narrow)),
                studied: studiedKeys.contains(formatter.string(from: date)),
                isToday: offset == 0
            )
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        ProgressScreenView()
            .environmentObject(AppCoordinator())
    }
}
