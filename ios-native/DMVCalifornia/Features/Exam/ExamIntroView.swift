import SwiftUI

// MARK: - Exam Intro

/// Explains the practice exam and lets the user change what it is based on.
struct ExamIntroView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @ObservedObject private var profile = StudyProfile.shared
    /// Questions available for the current choice. Nil until counted.
    @State private var available: Int?

    private var questionCount: Int {
        min(profile.examRules.questionCount, available ?? profile.examRules.questionCount)
    }

    private var needed: Int {
        ExamRules.answersNeeded(total: questionCount, passingScore: profile.examRules.passingScore)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: DMVTheme.Spacing.lg) {
                VStack(alignment: .leading, spacing: DMVTheme.Spacing.lg) {
                    Text("\(questionCount) questions, \(needed) to pass")
                        .font(.system(size: 24, weight: .heavy, design: .rounded))
                        .foregroundColor(.dmvNavy)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)

                    fact("shuffle", "A new mix of questions every time")
                    fact("eye.slash.fill", "Right answers stay hidden until the end")
                    fact("arrow.left.arrow.right", "Skip questions and change answers as you go")
                }
                .padding(DMVTheme.Spacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.dmvCard)
                .cornerRadius(DMVTheme.CornerRadius.xl)
                .dmvShadow(DMVTheme.Shadow.sm)

                choices

                DMVButton("Start the exam", style: .primary) {
                    coordinator.navigate(to: .quizDetail(
                        quizId: SessionKind.examId(profile.license),
                        quizTitle: "Practice exam"
                    ))
                }

                Text("This is practice. The DMV decides the questions and length of the real test.")
                    .font(DMVTheme.Typography.footnote)
                    .foregroundColor(.dmvTextSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding()
            .readableWidth()
        }
        .background(Color.dmvCanvas)
        .sunsetNavigationBar(title: "Practice exam")
        .task(id: "\(profile.license.rawValue)-\(profile.examLanguage.code)") {
            guard let quizzes = try? await QuizDataService.shared.getAllQuizzes() else { return }
            available = ExamBuilder.pool(
                quizzes: quizzes,
                license: profile.license,
                language: profile.examLanguage.code
            ).count
        }
    }

    private func fact(_ icon: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: DMVTheme.Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.dmvTealDeep)
                .frame(width: 26)
                .accessibilityHidden(true)
            Text(text)
                .font(DMVTheme.Typography.body)
                .foregroundColor(.dmvText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var choices: some View {
        VStack(spacing: 0) {
            choiceRow("License") {
                Picker("License", selection: $profile.license) {
                    ForEach(LicenseKind.allCases, id: \.self) { Text($0.title).tag($0) }
                }
            }
            Divider().overlay(Color.dmvBorder)

            if profile.license == .car {
                choiceRow("Language") {
                    Picker("Language", selection: Binding(
                        get: { profile.language ?? .english },
                        set: { profile.language = $0 }
                    )) {
                        ForEach(LanguageFilter.studyLanguages, id: \.self) { Text($0.nativeName).tag($0) }
                    }
                }
                Divider().overlay(Color.dmvBorder)
                choiceRow("Age") {
                    Picker("Age", selection: Binding(
                        get: { profile.isUnder18 ?? false },
                        set: { profile.isUnder18 = $0 }
                    )) {
                        Text("18 or older").tag(false)
                        Text("Under 18").tag(true)
                    }
                }
            } else {
                Text("\(profile.license.title) questions are in English.")
                    .font(DMVTheme.Typography.subheadline)
                    .foregroundColor(.dmvTextSecondary)
                    .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            }
        }
        .padding(.horizontal, DMVTheme.Spacing.lg)
        .background(Color.dmvCard)
        .cornerRadius(DMVTheme.CornerRadius.xl)
        .dmvShadow(DMVTheme.Shadow.sm)
    }

    private func choiceRow<Control: View>(_ title: String, @ViewBuilder control: () -> Control) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundColor(.dmvNavy)
            Spacer()
            control()
                .pickerStyle(.menu)
                .tint(.dmvTealDeep)
        }
        .frame(minHeight: 52)
    }
}

#Preview {
    NavigationStack {
        ExamIntroView().environmentObject(AppCoordinator())
    }
}
