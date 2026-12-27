import SwiftUI

// MARK: - Study Guide

/// Every question of a topic with its answer and the reason, to read through.
struct StudyGuideView: View {
    let topic: StudyTopic

    @EnvironmentObject private var coordinator: AppCoordinator
    @State private var questions: [SourcedQuestion]?

    var body: some View {
        VStack(spacing: 0) {
            if let questions {
                ScrollView {
                    LazyVStack(spacing: DMVTheme.Spacing.md) {
                        ForEach(Array(questions.enumerated()), id: \.element.reference) { index, item in
                            card(item.question, number: index + 1, of: questions.count)
                                .environment(\.layoutDirection, item.isRTL ? .rightToLeft : .leftToRight)
                        }

                        DMVButton("Practice this topic", style: .primary) {
                            coordinator.practice(topic)
                        }
                        .padding(.top, DMVTheme.Spacing.sm)
                    }
                    .padding()
                    .readableWidth()
                }
            } else {
                LoadingView("Loading questions...")
            }

            AdaptiveBannerAdView()
                .padding(.horizontal)
        }
        .background(Color.dmvCanvas)
        .sunsetNavigationBar(title: topic.title)
        .task {
            guard questions == nil else { return }
            questions = (try? await StudyLibrary.load())?.questions(in: topic) ?? []
        }
    }

    private func card(_ question: Question, number: Int, of total: Int) -> some View {
        VStack(alignment: .leading, spacing: DMVTheme.Spacing.md) {
            Text("\(number) / \(total)")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundColor(topic.icon.tint)
                .accessibilityLabel("Question \(number) of \(total)")

            if question.hasImage, let imageName = question.bundleImageName {
                QuestionImageView(imageName: imageName)
            }

            Text(question.question)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(.dmvNavy)
                .fixedSize(horizontal: false, vertical: true)

            if question.options.indices.contains(question.correctAnswer) {
                HStack(alignment: .top, spacing: DMVTheme.Spacing.sm) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.dmvTealDeep)
                        .accessibilityLabel("Answer")
                    Text(question.options[question.correctAnswer])
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.dmvText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(DMVTheme.Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.dmvTealSoft)
                .cornerRadius(DMVTheme.CornerRadius.md)
            }

            if let explanation = question.explanation, !explanation.isEmpty {
                Text(explanation)
                    .font(DMVTheme.Typography.subheadline)
                    .foregroundColor(.dmvTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(DMVTheme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.dmvCard)
        .cornerRadius(DMVTheme.CornerRadius.xl)
        .dmvShadow(DMVTheme.Shadow.sm)
        .accessibilityElement(children: .combine)
    }
}
