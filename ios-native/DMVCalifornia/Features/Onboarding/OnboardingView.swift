import SwiftUI

// MARK: - Onboarding View

/// First open: a welcome, then four quick questions.
struct OnboardingView: View {
    @ObservedObject var onboardingManager: OnboardingManager

    var body: some View {
        SetupView {
            withAnimation { onboardingManager.completeOnboarding() }
        }
    }
}

// MARK: - Setup

/// Language, license, age and test date. Every question can be skipped, and
/// the answers stay on the device. They can be changed in Settings.
struct SetupView: View {
    let onDone: () -> Void

    private enum Step: Int, CaseIterable {
        case welcome, language, license, age, date
    }

    @ObservedObject private var profile = StudyProfile.shared
    @State private var step: Step
    @State private var language: LanguageFilter
    @State private var license: LicenseKind
    @State private var isUnder18: Bool?
    @State private var date: Date
    @State private var remindersOn: Bool
    @State private var permissionDenied = false

    init(onDone: @escaping () -> Void) {
        self.onDone = onDone
        let profile = StudyProfile.shared
        let plan = StudyPlan.shared
        // A new plan starts two weeks out, so an untouched date is not today.
        let suggested = Calendar.current.date(byAdding: .day, value: 14, to: Date()) ?? Date()
        _step = State(initialValue: .welcome)
        _language = State(initialValue: profile.language ?? .fromDevice)
        _license = State(initialValue: profile.license)
        _isUnder18 = State(initialValue: profile.isUnder18)
        _date = State(initialValue: plan.daysLeft != nil ? plan.testDate ?? suggested : suggested)
        _remindersOn = State(initialValue: plan.remindersOn)
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar

            ScrollView {
                VStack(alignment: .leading, spacing: DMVTheme.Spacing.xl) {
                    switch step {
                    case .welcome: welcome
                    case .language: languageStep
                    case .license: licenseStep
                    case .age: ageStep
                    case .date: dateStep
                    }
                }
                .padding(.horizontal, DMVTheme.Spacing.xl)
                .padding(.vertical, DMVTheme.Spacing.lg)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
            .id(step)

            bottomButtons
        }
        .background(Color.dmvCanvas.ignoresSafeArea())
    }

    // MARK: Bars

    private var questions: [Step] { [.language, .license, .age, .date] }

    private var topBar: some View {
        HStack(spacing: DMVTheme.Spacing.md) {
            Button(action: goBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.dmvNavy)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Back")
            .opacity(step == .welcome ? 0 : 1)
            .disabled(step == .welcome)

            HStack(spacing: 6) {
                ForEach(questions, id: \.rawValue) { item in
                    Capsule()
                        .fill(item.rawValue <= step.rawValue ? Color.dmvTealDeep : Color(hex: "D8E0EA"))
                        .frame(height: 5)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Question \(step.rawValue) of \(questions.count)")
            .opacity(step == .welcome ? 0 : 1)

            Button("Skip", action: next)
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundColor(.dmvTealDeep)
                .frame(minWidth: 44, minHeight: 44)
                .opacity(step == .welcome || step == .date ? 0 : 1)
                .disabled(step == .welcome || step == .date)
        }
        .padding(.horizontal, DMVTheme.Spacing.md)
        .padding(.top, DMVTheme.Spacing.sm)
    }

    private var bottomButtons: some View {
        VStack(spacing: DMVTheme.Spacing.sm) {
            DMVButton(primaryTitle, style: .primary, isDisabled: step == .age && isUnder18 == nil) {
                save()
                next()
            }

            if step == .welcome {
                secondary("Skip the setup", action: onDone)
            } else if step == .date {
                secondary("I haven't booked a date yet") {
                    // Clears a date set earlier, and keeps the reminder choice.
                    StudyPlan.shared.save(
                        testDate: nil,
                        remindersOn: remindersOn,
                        reminderMinutes: StudyPlan.shared.reminderMinutes
                    )
                    onDone()
                }
            }
        }
        .padding(.horizontal, DMVTheme.Spacing.xl)
        .padding(.top, DMVTheme.Spacing.md)
        .padding(.bottom, DMVTheme.Spacing.lg)
        .frame(maxWidth: 560)
    }

    private func secondary(_ title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .font(.system(size: 16, weight: .semibold, design: .rounded))
            .foregroundColor(.dmvNavy)
            .frame(maxWidth: .infinity, minHeight: 44)
    }

    private var primaryTitle: String {
        switch step {
        case .welcome: return "Get started"
        case .date: return "Save my test date"
        default: return "Continue"
        }
    }

    // MARK: Moving

    private func goBack() {
        guard var previous = Step(rawValue: step.rawValue - 1) else { return }
        if previous == .age && license != .car { previous = .license }
        step = previous
    }

    private func next() {
        guard var following = Step(rawValue: step.rawValue + 1) else {
            onDone()
            return
        }
        // Age only changes the length of the car test.
        if following == .age && profile.license != .car { following = .date }
        step = following
    }

    /// Saves the current step only. Skip leaves the old answer in place.
    private func save() {
        switch step {
        case .welcome: break
        case .language: profile.language = language
        case .license: profile.license = license
        case .age: profile.isUnder18 = isUnder18
        case .date:
            StudyPlan.shared.save(
                testDate: Calendar.current.startOfDay(for: date),
                remindersOn: remindersOn,
                reminderMinutes: StudyPlan.shared.reminderMinutes
            )
        }
    }

    // MARK: Steps

    private var welcome: some View {
        VStack(spacing: DMVTheme.Spacing.xl) {
            SuccessSeal(size: 168)
                .padding(.top, DMVTheme.Spacing.xxxl)

            Text("Get ready for your California DMV test")
                .font(.system(size: 30, weight: .heavy, design: .rounded))
                .foregroundColor(.dmvNavy)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)

            Text("Practice tests in 13 languages, with an explanation for every answer. Four quick questions set it up for you.")
                .font(DMVTheme.Typography.body)
                .foregroundColor(Color(hex: "4A5568"))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
    }

    private var languageStep: some View {
        Group {
            heading("Which language do you want to study in?", "The app shows tests in this language first.")
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible())], spacing: 10) {
                ForEach(LanguageFilter.studyLanguages, id: \.self) { item in
                    option(item.nativeName, detail: item.nativeName == item.displayName ? nil : item.displayName, isSelected: language == item) {
                        language = item
                    }
                }
            }
        }
    }

    private var licenseStep: some View {
        Group {
            heading("Which license is it for?", nil)
            VStack(spacing: 10) {
                option("Car", detail: "Regular driver license or permit", icon: "car.fill", isSelected: license == .car) { license = .car }
                option("Motorcycle", detail: "Class M, in English", icon: "scooter", isSelected: license == .motorcycle) { license = .motorcycle }
                option("Commercial", detail: "Class A and B, in English", icon: "box.truck.fill", isSelected: license == .commercial) { license = .commercial }
            }
        }
    }

    private var ageStep: some View {
        Group {
            heading("How old are you?", "The test is longer for people under 18, so your practice exam will match.")
            VStack(spacing: 10) {
                option("Under 18", detail: "Practice exam with up to 46 questions", isSelected: isUnder18 == true) { isUnder18 = true }
                option("18 or older", detail: "Practice exam with 36 questions", isSelected: isUnder18 == false) { isUnder18 = false }
            }
        }
    }

    private var dateStep: some View {
        Group {
            heading("When is your DMV test?", "Home will count down the days.")

            DatePicker(
                "Test date",
                selection: $date,
                in: Calendar.current.startOfDay(for: Date())...,
                displayedComponents: .date
            )
            .datePickerStyle(.graphical)
            .tint(.dmvTealDeep)
            .padding(DMVTheme.Spacing.sm)
            .background(Color.dmvCard)
            .cornerRadius(DMVTheme.CornerRadius.xl)

            VStack(alignment: .leading, spacing: 4) {
                Toggle("Daily study reminder", isOn: $remindersOn)
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundColor(.dmvNavy)
                    .tint(.dmvTealDeep)
                Text(permissionDenied
                     ? "Notifications are off for this app. You can allow them in iPhone Settings."
                     : "Only on days you have not studied yet. You can change the time on Home.")
                    .font(DMVTheme.Typography.footnote)
                    .foregroundColor(Color(hex: "4A5568"))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(DMVTheme.Spacing.lg)
            .background(Color.dmvCard)
            .cornerRadius(DMVTheme.CornerRadius.xl)
            .onChange(of: remindersOn) { isOn in
                guard isOn else { return }
                Task {
                    let allowed = await StudyPlan.shared.requestPermission()
                    permissionDenied = !allowed
                    if !allowed { remindersOn = false }
                }
            }
        }
    }

    // MARK: Pieces

    private func heading(_ title: String, _ detail: String?) -> some View {
        VStack(alignment: .leading, spacing: DMVTheme.Spacing.sm) {
            Text(title)
                .font(.system(size: 27, weight: .heavy, design: .rounded))
                .foregroundColor(.dmvNavy)
                .accessibilityAddTraits(.isHeader)
            if let detail {
                Text(detail)
                    .font(DMVTheme.Typography.callout)
                    .foregroundColor(Color(hex: "4A5568"))
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func option(
        _ title: String,
        detail: String? = nil,
        icon: String? = nil,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: DMVTheme.Spacing.md) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.dmvTealDeep)
                        .frame(width: 46, height: 46)
                        .background(Circle().fill(Color.dmvTealSoft))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundColor(.dmvNavy)
                    if let detail {
                        Text(detail)
                            .font(DMVTheme.Typography.footnote)
                            .foregroundColor(Color(hex: "4A5568"))
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundColor(isSelected ? .dmvTealDeep : Color(hex: "B8C2CF"))
            }
            .padding(.horizontal, DMVTheme.Spacing.lg)
            .padding(.vertical, DMVTheme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
            .background(Color.dmvCard)
            .cornerRadius(DMVTheme.CornerRadius.xl)
            .overlay(
                RoundedRectangle(cornerRadius: DMVTheme.CornerRadius.xl)
                    .stroke(isSelected ? Color.dmvTealDeep : Color.dmvBorder, lineWidth: isSelected ? 2 : 1)
            )
        }
        .buttonStyle(.press)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Onboarding Manager

class OnboardingManager: ObservableObject {
    private let hasSeenOnboardingKey = "hasSeenOnboarding"

    @Published var shouldShowOnboarding: Bool

    init() {
        self.shouldShowOnboarding = !UserDefaults.standard.bool(forKey: hasSeenOnboardingKey)
    }

    func completeOnboarding() {
        UserDefaults.standard.set(true, forKey: hasSeenOnboardingKey)
        shouldShowOnboarding = false
    }

    // For testing - reset onboarding state
    func resetOnboarding() {
        UserDefaults.standard.set(false, forKey: hasSeenOnboardingKey)
        shouldShowOnboarding = true
    }
}

// MARK: - Preview

#Preview {
    OnboardingView(onboardingManager: OnboardingManager())
}
