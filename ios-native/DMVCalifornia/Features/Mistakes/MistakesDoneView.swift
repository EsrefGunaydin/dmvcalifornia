import SwiftUI

// MARK: - Mistakes Summary

struct MistakesSummary: Hashable {
    let correct: Int
    let answered: Int
    /// Left the list during this session.
    let cleared: Int
    let remaining: Int
}

// MARK: - Mistakes Done

/// Shown at the end of a mistakes session.
struct MistakesDoneView: View {
    let summary: MistakesSummary

    @EnvironmentObject private var coordinator: AppCoordinator

    var body: some View {
        ScrollView {
            VStack(spacing: DMVTheme.Spacing.xl) {
                VStack(spacing: DMVTheme.Spacing.md) {
                    Image(systemName: summary.remaining == 0 ? "checkmark.seal.fill" : "arrow.uturn.backward.circle.fill")
                        .font(.system(size: 56))
                        .foregroundColor(.dmvTealDeep)
                        .accessibilityHidden(true)

                    Text("\(summary.correct) of \(summary.answered) right")
                        .font(.system(size: 30, weight: .heavy, design: .rounded))
                        .foregroundColor(.dmvNavy)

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
                    if summary.remaining > 0 {
                        DMVButton("Keep practicing", style: .primary, icon: "arrow.uturn.backward") {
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
        .navigationTitle("Your mistakes")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
    }

    private var detail: String {
        if summary.remaining == 0 {
            return "Your list is empty. Questions you miss in the next test will show up here."
        }
        let left = "\(summary.remaining) still on your list."
        let rule = "A question leaves after two right answers in a row."
        return summary.cleared > 0 ? "\(summary.cleared) cleared, \(left) \(rule)" : "\(left) \(rule)"
    }
}
