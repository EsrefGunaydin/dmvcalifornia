import Foundation
import UserNotifications

// MARK: - Study Plan

/// The user's DMV test date and their study reminders. Everything stays on
/// the device: reminders are local notifications.
@MainActor
final class StudyPlan: ObservableObject {
    static let shared = StudyPlan()

    @Published private(set) var testDate: Date?
    @Published private(set) var remindersOn: Bool
    /// Minutes after midnight.
    @Published private(set) var reminderMinutes: Int

    private let defaults: UserDefaults
    private let storage: StorageServiceProtocol
    private var scheduling: Task<Void, Never>?

    init(defaults: UserDefaults = .standard, storage: StorageServiceProtocol = StorageService.shared) {
        self.defaults = defaults
        self.storage = storage
        testDate = defaults.object(forKey: Constants.Storage.testDate) as? Date
        remindersOn = defaults.bool(forKey: Constants.Storage.remindersOn)
        reminderMinutes = defaults.object(forKey: Constants.Storage.reminderMinutes) as? Int ?? 18 * 60
    }

    /// Whole days until the test: 0 on the day, nil with no date or once the
    /// date has passed.
    var daysLeft: Int? {
        guard let testDate else { return nil }
        let days = Self.daysBetween(Date(), testDate)
        return days >= 0 ? days : nil
    }

    // MARK: - Changes

    func save(testDate: Date?, remindersOn: Bool, reminderMinutes: Int) {
        self.testDate = testDate
        self.remindersOn = remindersOn
        self.reminderMinutes = reminderMinutes
        if let testDate {
            defaults.set(testDate, forKey: Constants.Storage.testDate)
        } else {
            defaults.removeObject(forKey: Constants.Storage.testDate)
        }
        defaults.set(remindersOn, forKey: Constants.Storage.remindersOn)
        defaults.set(reminderMinutes, forKey: Constants.Storage.reminderMinutes)
        refreshReminders()
    }

    /// Asks iOS for permission the first time. Later calls return the choice
    /// the user already made.
    func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
    }

    // MARK: - Reminders

    /// Rebuilds the pending reminders. Called when the app opens or closes
    /// and when the plan changes, so a day already studied is skipped.
    func refreshReminders() {
        // One rebuild at a time, so an older one cannot add its reminders
        // back after a newer one has cleared them.
        let previous = scheduling
        previous?.cancel()
        scheduling = Task { [remindersOn, reminderMinutes, testDate, storage] in
            await previous?.value
            let center = UNUserNotificationCenter.current()
            let today = Self.dayKey(Date())
            let studiedToday = await storage.getStreak().lastStudyDate == today
            guard !Task.isCancelled else { return }

            center.removePendingNotificationRequests(withIdentifiers: Reminder.allIdentifiers)
            guard remindersOn else { return }

            let reminders = Reminder.plan(
                now: Date(),
                minutes: reminderMinutes,
                testDate: testDate,
                studiedToday: studiedToday
            )
            for reminder in reminders {
                let content = UNMutableNotificationContent()
                content.title = reminder.title
                content.body = reminder.body
                content.sound = .default
                let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminder.date)
                try? await center.add(UNNotificationRequest(
                    identifier: reminder.identifier,
                    content: content,
                    trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
                ))
            }
        }
    }

    /// Same format as the streak's saved study day.
    private static func dayKey(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}

// MARK: - Reminder

struct Reminder: Equatable {
    let identifier: String
    let date: Date
    let title: String
    let body: String

    /// Reminders stop after two weeks without opening the app.
    static let maxDays = 14
    static let allIdentifiers = (0..<maxDays).map { "study-reminder-\($0)" }

    static func plan(
        now: Date,
        minutes: Int,
        testDate: Date?,
        studiedToday: Bool,
        calendar: Calendar = .current
    ) -> [Reminder] {
        let today = calendar.startOfDay(for: now)
        // A test date in the past no longer limits the reminders.
        let daysToTest = testDate
            .map { StudyPlan.daysBetween(today, $0, calendar: calendar) }
            .flatMap { $0 >= 0 ? $0 : nil }

        return (0..<maxDays).compactMap { offset in
            if offset == 0 && studiedToday { return nil }
            // Nothing on test day itself or after it.
            if let daysToTest, offset >= daysToTest { return nil }
            guard let day = calendar.date(byAdding: .day, value: offset, to: today),
                  let date = calendar.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: day),
                  date > now else { return nil }

            let title: String
            let body: String
            switch daysToTest.map({ $0 - offset }) {
            case 1:
                title = "Your DMV test is tomorrow"
                body = "Take one last practice test, then get some rest."
            case let left?:
                title = "\(left) days until your DMV test"
                body = "Take a short practice test today."
            case nil:
                title = "Time for a little practice"
                body = "Take a short DMV practice test today."
            }
            return Reminder(identifier: allIdentifiers[offset], date: date, title: title, body: body)
        }
    }
}

extension StudyPlan {
    nonisolated static func daysBetween(_ start: Date, _ end: Date, calendar: Calendar = .current) -> Int {
        calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: start),
            to: calendar.startOfDay(for: end)
        ).day ?? 0
    }
}
