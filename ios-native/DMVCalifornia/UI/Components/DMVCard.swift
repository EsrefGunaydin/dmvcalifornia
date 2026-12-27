import SwiftUI

// MARK: - DMV Card

struct DMVCard<Content: View>: View {
    let content: Content
    let padding: CGFloat

    init(
        padding: CGFloat = DMVTheme.Spacing.lg,
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
        self.padding = padding
    }

    var body: some View {
        content
            .padding(padding)
            .background(Color.dmvCard)
            .cornerRadius(DMVTheme.CornerRadius.lg)
            .dmvShadow(DMVTheme.Shadow.md)
    }
}

// MARK: - Quiz Card

struct QuizCard: View {
    let title: String
    let questionsCount: Int
    let category: String?
    var slug: String = ""
    /// Place in the list. Many tests share the car or clipboard icon, so
    /// their color changes with it.
    var index = 0
    let onTap: () -> Void

    private var spec: QuizIconSpec {
        var spec = QuizIcon.spec(title: title, category: category, slug: slug)
        if ["car.fill", "list.clipboard.fill"].contains(spec.symbol) {
            spec.tint = [Color(hex: "1F86D8"), .dmvTealDeep, Color(hex: "5B6BE0")][index % 3]
        }
        return spec
    }

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: DMVTheme.Spacing.sm) {
                QuizIconBadge(spec: spec, size: 48)

                // Title - full name with multiple lines
                Text(title)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.dmvNavy)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 0)

                // Questions count
                HStack(spacing: 4) {
                    Text("\(questionsCount) Questions")
                        .font(DMVTheme.Typography.caption)
                        .foregroundColor(.dmvTextSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)

                    Spacer(minLength: 0)

                    CircleChevron(size: 28)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(DMVTheme.Spacing.md)
            .frame(height: 176)
            .background(TintedCardBackground(tint: spec.tint))
            .cornerRadius(DMVTheme.CornerRadius.xl)
            .dmvShadow(DMVTheme.Shadow.md)
        }
        .buttonStyle(.press)
        .accessibilityLabel("\(title), \(questionsCount) questions")
    }
}

// MARK: - Flashcard Set Card

struct FlashcardSetCard: View {
    let title: String
    let cardsCount: Int
    let category: String
    var index = 0
    let onTap: () -> Void

    /// Sets about signs get the sign. The rest share a cards icon in turning
    /// colors.
    private var spec: QuizIconSpec {
        let spec = QuizIcon.spec(title: title, category: category)
        if spec.art != .symbol { return spec }
        let tints = [Color.dmvTealDeep, Color(hex: "1F86D8"), Color(hex: "5B6BE0"), Color(hex: "F4511E")]
        return QuizIconSpec(symbol: "rectangle.on.rectangle.fill", tint: tints[index % tints.count])
    }

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: DMVTheme.Spacing.sm) {
                QuizIconBadge(spec: spec, size: 48)

                // Title - full name with multiple lines
                Text(title)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.dmvNavy)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 0)

                // Cards count
                HStack(spacing: 4) {
                    Text("\(cardsCount) Cards")
                        .font(DMVTheme.Typography.caption)
                        .foregroundColor(.dmvTextSecondary)
                    Spacer(minLength: 0)
                    CircleChevron(size: 28)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(DMVTheme.Spacing.md)
            .frame(height: 176)
            .background(TintedCardBackground(tint: spec.tint))
            .cornerRadius(DMVTheme.CornerRadius.xl)
            .dmvShadow(DMVTheme.Shadow.md)
        }
        .buttonStyle(.press)
        .accessibilityLabel("\(title), \(cardsCount) cards")
    }
}

// MARK: - Stats Card

struct StatsCard: View {
    let title: String
    let value: String
    let icon: String
    let iconColor: Color

    var body: some View {
        VStack(spacing: DMVTheme.Spacing.sm) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(iconColor)

            Text(value)
                .font(DMVTheme.Typography.title2)
                .foregroundColor(.dmvText)

            Text(title)
                .font(DMVTheme.Typography.caption)
                .foregroundColor(.dmvTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(DMVTheme.Spacing.lg)
        .background(Color.dmvCard)
        .cornerRadius(DMVTheme.CornerRadius.lg)
        .dmvShadow(DMVTheme.Shadow.sm)
    }
}

// MARK: - Preview

#Preview {
    ScrollView {
        VStack(spacing: 16) {
            DMVCard {
                Text("Simple Card Content")
            }

            QuizCard(
                title: "DMV Simulation Test 1",
                questionsCount: 46,
                category: nil,
                onTap: {}
            )

            FlashcardSetCard(
                title: "Road Signs Set 1",
                cardsCount: 15,
                category: "Signs",
                onTap: {}
            )

            HStack(spacing: 12) {
                StatsCard(title: "Quizzes", value: "12", icon: "doc.text.fill", iconColor: .dmvOrange)
                StatsCard(title: "Avg Score", value: "85%", icon: "chart.line.uptrend.xyaxis", iconColor: .dmvBlue)
            }
        }
        .padding()
    }
    .background(Color.dmvBackground)
}
