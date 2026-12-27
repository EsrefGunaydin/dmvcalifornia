import SwiftUI
import UserNotifications

// MARK: - Home Row

/// Test date, recent average and missed questions, side by side in one card
/// on Home.
struct HomeStatusRow: View {
    let readiness: Readiness
    let onEditPlan: () -> Void
    let onShowReadiness: () -> Void
    let onPracticeMistakes: () -> Void

    @ObservedObject private var plan = StudyPlan.shared
    @ObservedObject private var bank = MistakeBank.shared

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            dateTile
            divider
            readinessTile
            divider
            mistakesTile
        }
        // As tall as the tallest part, so the whole of each part can be tapped.
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, DMVTheme.Spacing.md)
        .background(Color.dmvCard)
        .cornerRadius(DMVTheme.CornerRadius.xl)
        .dmvShadow(DMVTheme.Shadow.sm)
    }

    private var divider: some View {
        Rectangle()
            .fill(Color.dmvBorder)
            .frame(width: 1)
            .padding(.vertical, 4)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var dateTile: some View {
        switch plan.daysLeft {
        case nil:
            tile("calendar", title: "When is your DMV test?", detail: "Set the date and get reminders", action: onEditPlan)
        case 0:
            tile("calendar", title: "Your DMV test", value: "Today", detail: "Good luck!", action: onEditPlan)
        case 1:
            tile("calendar", title: "Your DMV test", value: "Tomorrow", detail: "Get some rest tonight", action: onEditPlan)
        case let days?:
            tile(
                "calendar",
                title: "Your DMV test",
                value: "\(days) days",
                detail: plan.remindersOn ? "Reminders are on" : "Tap to add reminders",
                action: onEditPlan
            )
        }
    }

    @ViewBuilder
    private var readinessTile: some View {
        if readiness.hasScore {
            tile(
                "chart.bar.fill",
                title: readiness.title,
                value: "\(readiness.score)%",
                detail: "Recent average. The pass mark is \(readiness.passMark)%.",
                action: onShowReadiness
            )
        } else {
            tile("chart.bar.fill", title: readiness.title, detail: readiness.shortMessage, action: onShowReadiness)
        }
    }

    @ViewBuilder
    private var mistakesTile: some View {
        if bank.count > 0 {
            tile(
                "arrow.uturn.backward",
                title: "Your mistakes",
                value: "\(bank.count)",
                detail: bank.count == 1 ? "question to practice" : "questions to practice",
                action: onPracticeMistakes
            )
        } else {
            tile("arrow.uturn.backward", title: "Your mistakes", detail: "Missed questions are saved here", action: onPracticeMistakes)
        }
    }

    private func tile(
        _ icon: String,
        title: String,
        value: String? = nil,
        detail: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.dmvTealDeep)
                    .frame(width: 58, height: 58)
                    .background(RoundedRectangle(cornerRadius: 18).fill(Color.dmvTealSoft))
                    .padding(.bottom, 4)

                Text(title)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(.dmvNavy)

                if let value {
                    Text(value)
                        .font(.system(size: 21, weight: .heavy, design: .rounded))
                        .foregroundColor(.dmvTealDeep)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }

                Text(detail)
                    .font(DMVTheme.Typography.footnote)
                    .foregroundColor(.dmvTextSecondary)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 6)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .contentShape(Rectangle())
            .accessibilityElement(children: .combine)
        }
        .buttonStyle(.press)
    }
}

// MARK: - Progress Card

/// The readiness score with what to practice next, on Progress.
struct ReadinessCard: View {
    let report: ReadinessReport
    let onPractice: (PracticeSuggestion) -> Void

    private var readiness: Readiness { report.readiness }

    var body: some View {
        VStack(alignment: .leading, spacing: DMVTheme.Spacing.lg) {
            HStack(spacing: DMVTheme.Spacing.lg) {
                if readiness.hasScore {
                    ReadinessRing(score: readiness.score, passMark: readiness.passMark)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(readiness.title)
                        .font(.system(size: 21, weight: .heavy, design: .rounded))
                        .foregroundColor(.dmvNavy)
                        .accessibilityAddTraits(.isHeader)
                    Text(readiness.message)
                        .font(DMVTheme.Typography.subheadline)
                        .foregroundColor(.dmvTextSecondary)
                }
                .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 0)
            }
            .accessibilityElement(children: .combine)

            if let next = report.suggestion {
                VStack(alignment: .leading, spacing: DMVTheme.Spacing.md) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Practice next: \(next.topic)")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.dmvNavy)
                        Text("You missed \(next.missed) lately. \(next.quizTitle) has \(next.questionsOnTopic) questions on it.")
                            .font(DMVTheme.Typography.footnote)
                            .foregroundColor(.dmvTextSecondary)
                    }
                    .fixedSize(horizontal: false, vertical: true)

                    DMVButton("Start this test", style: .primary) {
                        onPractice(next)
                    }
                }
                .padding(DMVTheme.Spacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.dmvTealSoft)
                .cornerRadius(DMVTheme.CornerRadius.lg)
            }

            if readiness.hasScore {
                Text("Based on your most recent practice tests in this app. It is a study guide, not a promise about the real test.")
                    .font(DMVTheme.Typography.caption)
                    .foregroundColor(.dmvTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(DMVTheme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.dmvCard)
        .cornerRadius(DMVTheme.CornerRadius.xl)
        .dmvShadow(DMVTheme.Shadow.sm)
    }
}

/// Score ring with a mark where the pass line sits.
private struct ReadinessRing: View {
    let score: Int
    let passMark: Int
    private let size: CGFloat = 88

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.dmvTealSoft, lineWidth: 10)
            Circle()
                .trim(from: 0, to: CGFloat(min(max(score, 0), 100)) / 100)
                .stroke(Color.dmvTealDeep, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Capsule()
                .fill(Color.dmvNavy)
                .frame(width: 3, height: 16)
                .offset(y: -size / 2)
                .rotationEffect(.degrees(Double(passMark) / 100 * 360))

            VStack(spacing: 0) {
                Text("\(score)%")
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .foregroundColor(.dmvNavy)
                Text("pass \(passMark)%")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundColor(.dmvTextSecondary)
            }
        }
        .frame(width: size, height: size)
        .padding(5)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Recent average \(score) percent. Pass mark \(passMark) percent.")
    }
}

// MARK: - Plan Sheet

/// Test date and reminder settings.
struct StudyPlanSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @ObservedObject private var plan = StudyPlan.shared

    @State private var hasDate = true
    @State private var date = Date()
    @State private var remindersOn = false
    @State private var time = Date()
    @State private var permissionDenied = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle("I have a test date", isOn: $hasDate)
                    if hasDate {
                        DatePicker("Test date", selection: $date, in: Calendar.current.startOfDay(for: Date())..., displayedComponents: .date)
                    }
                } footer: {
                    Text("Home shows how many days you have left.")
                }

                Section {
                    Toggle("Study reminders", isOn: $remindersOn)
                    if remindersOn {
                        DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                    }
                    if permissionDenied {
                        Button("Allow notifications in Settings") {
                            if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
                                openURL(url)
                            }
                        }
                    }
                } footer: {
                    Text(permissionDenied
                         ? "Notifications are turned off for this app, so reminders cannot be shown."
                         : "One reminder a day, only on days you have not studied yet. They stop on test day.")
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.dmvCanvas.ignoresSafeArea())
            .tint(.dmvTealDeep)
            .navigationTitle("Your test plan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .fontWeight(.bold)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .onAppear(perform: load)
        .onChange(of: remindersOn) { isOn in
            // Ask only when the user turns reminders on. The note stays up
            // after the switch falls back to off, so it is clear why.
            guard isOn else { return }
            Task {
                let allowed = await plan.requestPermission()
                permissionDenied = !allowed
                if !allowed { remindersOn = false }
            }
        }
    }

    private func load() {
        hasDate = plan.daysLeft != nil || plan.testDate == nil
        // A new plan starts two weeks out, so saving without touching the
        // date does not announce that the test is today.
        let suggested = Calendar.current.date(byAdding: .day, value: 14, to: Date()) ?? Date()
        date = plan.daysLeft != nil ? plan.testDate ?? suggested : suggested
        remindersOn = plan.remindersOn
        time = Calendar.current.date(
            bySettingHour: plan.reminderMinutes / 60,
            minute: plan.reminderMinutes % 60,
            second: 0,
            of: Date()
        ) ?? Date()
    }

    private func save() {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: time)
        plan.save(
            testDate: hasDate ? Calendar.current.startOfDay(for: date) : nil,
            remindersOn: remindersOn,
            reminderMinutes: (parts.hour ?? 18) * 60 + (parts.minute ?? 0)
        )
        dismiss()
    }
}
