import SwiftUI

// MARK: - Settings

/// The Settings tab: what the user studies, reminders, privacy and the app.
struct SettingsView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @ObservedObject private var profile = StudyProfile.shared
    @ObservedObject private var plan = StudyPlan.shared
    @ObservedObject private var consent = AdConsent.shared
    @State private var showPlan = false

    var body: some View {
        ScrollView {
            VStack(spacing: DMVTheme.Spacing.xl) {
                section("Your study") {
                    pickerRow("Language", icon: "globe") {
                        Picker("Language", selection: Binding(
                            get: { profile.language ?? .all },
                            set: { profile.language = $0 == .all ? nil : $0 }
                        )) {
                            ForEach(LanguageFilter.allCases, id: \.self) { Text($0.nativeName).tag($0) }
                        }
                    }
                    divider
                    pickerRow("License", icon: "car.fill") {
                        Picker("License", selection: $profile.license) {
                            ForEach(LicenseKind.allCases, id: \.self) { Text($0.title).tag($0) }
                        }
                    }
                    divider
                    pickerRow("Age", icon: "person.fill") {
                        Picker("Age", selection: $profile.isUnder18) {
                            if profile.isUnder18 == nil {
                                Text("Not set").tag(Bool?.none)
                            }
                            Text("18 or older").tag(Bool?.some(false))
                            Text("Under 18").tag(Bool?.some(true))
                        }
                    }
                    divider
                    buttonRow("Test date and reminders", icon: "calendar", value: planValue) { showPlan = true }
                }

                section("Privacy") {
                    if let url = URL(string: "https://dmvcalifornia.us/privacy-policy") {
                        Link(destination: url) { row("Privacy policy", icon: "hand.raised.fill") }
                    }
                    // Only where the law asks for it
                    if consent.hasPrivacyOptions {
                        divider
                        buttonRow("Ad privacy choices", icon: "slider.horizontal.3") { consent.showPrivacyOptions() }
                    }
                }

                section("App") {
                    buttonRow("Rate the app", icon: "star.fill") { ReviewPrompt.openWriteReview() }
                    divider
                    if let url = URL(string: "https://apps.apple.com/app/id6754900213") {
                        ShareLink(item: url) { row("Share the app", icon: "square.and.arrow.up") }
                        divider
                    }
                    buttonRow("About this app", icon: "info.circle.fill") { coordinator.navigate(to: .about) }
                }

                Text("Version \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "")")
                    .font(DMVTheme.Typography.footnote)
                    .foregroundColor(.dmvTextSecondary)
            }
            .padding(.horizontal)
            .padding(.top, DMVTheme.Spacing.sm)
            .padding(.bottom, DMVTheme.Spacing.xxl)
            .readableWidth()
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            SkylineHeader(title: "Settings", subtitle: "Set up the app for your test")
        }
        .background(Color.dmvCanvas)
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showPlan) {
            StudyPlanSheet()
        }
    }

    private var planValue: String {
        guard plan.daysLeft != nil, let date = plan.testDate else { return "Not set" }
        return date.formatted(.dateTime.month(.abbreviated).day())
    }

    // MARK: Pieces

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: DMVTheme.Spacing.sm) {
            Text(title)
                .font(.system(size: 19, weight: .bold, design: .rounded))
                .foregroundColor(.dmvNavy)
                .accessibilityAddTraits(.isHeader)

            VStack(spacing: 0) { content() }
                .padding(.horizontal, DMVTheme.Spacing.lg)
                .background(Color.dmvCard)
                .cornerRadius(DMVTheme.CornerRadius.xl)
                .dmvShadow(DMVTheme.Shadow.sm)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var divider: some View {
        Divider().overlay(Color.dmvBorder).padding(.leading, 46)
    }

    private func label(_ title: String, icon: String) -> some View {
        HStack(spacing: DMVTheme.Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(.dmvTealDeep)
                .frame(width: 34, height: 34)
                .background(RoundedRectangle(cornerRadius: 10).fill(Color.dmvTealSoft))
                .accessibilityHidden(true)
            Text(title)
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundColor(.dmvNavy)
                .multilineTextAlignment(.leading)
        }
    }

    private func pickerRow<Control: View>(_ title: String, icon: String, @ViewBuilder control: () -> Control) -> some View {
        HStack {
            label(title, icon: icon)
            Spacer(minLength: DMVTheme.Spacing.sm)
            control()
                .pickerStyle(.menu)
                .tint(.dmvTealDeep)
        }
        .frame(minHeight: 56)
    }

    private func buttonRow(_ title: String, icon: String, value: String? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) { row(title, icon: icon, value: value) }
            .buttonStyle(.plain)
    }

    private func row(_ title: String, icon: String, value: String? = nil) -> some View {
        HStack {
            label(title, icon: icon)
            Spacer(minLength: DMVTheme.Spacing.sm)
            if let value {
                Text(value)
                    .font(.system(size: 17, design: .rounded))
                    .foregroundColor(.dmvTealDeep)
            }
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(Color(hex: "9AA5B4"))
                .accessibilityHidden(true)
        }
        .frame(minHeight: 56)
        .contentShape(Rectangle())
    }
}

#Preview {
    NavigationStack {
        SettingsView().environmentObject(AppCoordinator())
    }
}
