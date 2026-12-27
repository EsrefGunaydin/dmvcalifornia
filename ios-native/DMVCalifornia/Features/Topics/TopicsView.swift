import SwiftUI

// MARK: - Topics

/// The list of topics, for practice or for the study guide.
struct TopicsView: View {
    enum Mode: Hashable {
        case practice
        case guide

        var title: String { self == .practice ? "Study by topic" : "Study guide" }

        var intro: String {
            self == .practice
                ? "Pick what you find hardest. You get up to 20 questions at a time, and none repeat until you've seen them all."
                : "Read the questions with their answers. Nothing is scored."
        }
    }

    let mode: Mode

    @EnvironmentObject private var coordinator: AppCoordinator
    @ObservedObject private var profile = StudyProfile.shared
    @ObservedObject private var log = PracticeLog.shared
    @State private var library: StudyLibrary?

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: DMVTheme.Spacing.md) {
                    Text(mode.intro)
                        .font(DMVTheme.Typography.body)
                        .foregroundColor(.dmvTextSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)

                    languageRow

                    if let library {
                        ForEach(library.topics, id: \.self) { topic in
                            row(topic, questions: library.questions(in: topic))
                        }
                    } else {
                        ProgressView().padding(DMVTheme.Spacing.xxl)
                    }
                }
                .padding()
                .readableWidth()
            }

            AdaptiveBannerAdView()
                .padding(.horizontal)
        }
        .background(Color.dmvCanvas)
        .sunsetNavigationBar(title: mode.title)
        .task(id: "\(profile.license.rawValue)-\(profile.language?.rawValue ?? "")") {
            library = try? await StudyLibrary.load()
        }
    }

    private var languageRow: some View {
        HStack {
            Text("Language")
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundColor(.dmvNavy)
            Spacer()
            Picker("Language", selection: Binding(
                get: { profile.language ?? .english },
                set: { profile.language = $0 }
            )) {
                ForEach(LanguageFilter.studyLanguages, id: \.self) { Text($0.nativeName).tag($0) }
            }
            .pickerStyle(.menu)
            .tint(.dmvTealDeep)
        }
        .frame(minHeight: 52)
        .padding(.horizontal, DMVTheme.Spacing.lg)
        .background(Color.dmvCard)
        .cornerRadius(DMVTheme.CornerRadius.xl)
        .dmvShadow(DMVTheme.Shadow.sm)
    }

    private func row(_ topic: StudyTopic, questions: [SourcedQuestion]) -> some View {
        let done = log.practicedCount(in: questions)
        let count = questions.count == 1 ? "1 question" : "\(questions.count) questions"
        let detail = mode == .practice && done > 0 ? "\(done) of \(questions.count) practiced" : count

        return Button {
            switch mode {
            case .practice: coordinator.practice(topic)
            case .guide: coordinator.navigate(to: .studyGuide(topic: topic))
            }
        } label: {
            HStack(spacing: DMVTheme.Spacing.md) {
                QuizIconBadge(spec: topic.icon, size: 50)

                VStack(alignment: .leading, spacing: 5) {
                    Text(topic.title)
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundColor(.dmvNavy)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(detail)
                        .font(DMVTheme.Typography.subheadline)
                        .foregroundColor(.dmvTextSecondary)
                    if mode == .practice && done > 0 {
                        ProgressView(value: Double(done), total: Double(questions.count))
                            .tint(topic.icon.tint)
                            .accessibilityHidden(true)
                    }
                }

                Spacer(minLength: 0)
                CircleChevron(size: 30)
            }
            .padding(DMVTheme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(TintedCardBackground(tint: topic.icon.tint))
            .cornerRadius(DMVTheme.CornerRadius.xl)
            .dmvShadow(DMVTheme.Shadow.sm)
        }
        .buttonStyle(.press)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(topic.title), \(detail)")
        .accessibilityAddTraits(.isButton)
    }
}

#Preview {
    NavigationStack {
        TopicsView(mode: .practice).environmentObject(AppCoordinator())
    }
}
