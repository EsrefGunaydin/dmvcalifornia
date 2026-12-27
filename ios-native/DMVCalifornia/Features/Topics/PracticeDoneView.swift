import SwiftUI

// MARK: - Practice Summary

/// How a practice session that is not a test went.
struct PracticeSummary: Hashable {
    enum Kind: Hashable {
        case topic(StudyTopic, practiced: Int, total: Int)
        case survival(best: Int, isNewBest: Bool)
        case hardest
    }

    let kind: Kind
    let correct: Int
    let answered: Int
}

// MARK: - Practice Done

struct PracticeDoneView: View {
    let summary: PracticeSummary

    @EnvironmentObject private var coordinator: AppCoordinator
    @ObservedObject private var bank = MistakeBank.shared

    var body: some View {
        ScrollView {
            VStack(spacing: DMVTheme.Spacing.xl) {
                VStack(spacing: DMVTheme.Spacing.md) {
                    Image(systemName: icon)
                        .font(.system(size: 56))
                        .foregroundColor(.dmvTealDeep)
                        .accessibilityHidden(true)

                    Text(headline)
                        .font(.system(size: 30, weight: .heavy, design: .rounded))
                        .foregroundColor(.dmvNavy)
                        .multilineTextAlignment(.center)

                    Text(detail)
                        .font(DMVTheme.Typography.body)
                        .foregroundColor(.dmvTextSecondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(DMVTheme.Spacing.xxl)
                .frame(maxWidth: .infinity)
                .background(Color.dmvCard)
                .cornerRadius(DMVTheme.CornerRadius.xl)
                .dmvShadow(DMVTheme.Shadow.sm)

                VStack(spacing: DMVTheme.Spacing.md) {
                    switch summary.kind {
                    case .topic(let topic, let practiced, let total):
                        DMVButton(practiced < total ? "Next questions" : "Start over", style: .primary) {
                            coordinator.practice(topic)
                        }
                    case .survival:
                        DMVButton("Play again", style: .primary, icon: "arrow.counterclockwise") {
                            coordinator.playSurvival()
                        }
                    case .hardest:
                        DMVButton("Try again", style: .primary, icon: "arrow.counterclockwise") {
                            coordinator.openHardest()
                        }
                    }
                    if summary.correct < summary.answered && bank.count > 0 {
                        DMVButton("Practice your mistakes", style: .secondary) {
                            coordinator.practiceMistakes()
                        }
                    }
                    DMVButton("Done", style: .outline) {
                        coordinator.popToRoot()
                    }
                }
            }
            .padding()
            .readableWidth()
        }
        .background(Color.dmvCanvas)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
    }

    private var title: String {
        switch summary.kind {
        case .topic(let topic, _, _): return topic.title
        case .survival: return "Survival mode"
        case .hardest: return "20 hardest questions"
        }
    }

    private var icon: String {
        switch summary.kind {
        case .topic: return "checkmark.circle.fill"
        case .hardest: return summary.correct == summary.answered ? "trophy.fill" : "checkmark.circle.fill"
        case .survival(_, let isNewBest): return isNewBest ? "trophy.fill" : "flag.checkered"
        }
    }

    private var headline: String {
        switch summary.kind {
        case .topic, .hardest: return "\(summary.correct) of \(summary.answered) right"
        case .survival: return "\(summary.correct) in a row"
        }
    }

    private var detail: String {
        switch summary.kind {
        case .topic(_, let practiced, let total):
            return practiced < total
                ? "You've practiced \(practiced) of \(total) questions in this topic."
                : "You've practiced all \(total) questions in this topic."
        case .hardest:
            return summary.correct == summary.answered
                ? "You got every one of the hardest questions right."
                : "The ones you missed are saved in your mistakes, so you can practice them."
        case .survival(let best, let isNewBest):
            if summary.correct == summary.answered && summary.correct > 0 {
                return "You answered every question in the app without a mistake."
            }
            return isNewBest ? "That's your new best." : "Your best is \(best)."
        }
    }
}
