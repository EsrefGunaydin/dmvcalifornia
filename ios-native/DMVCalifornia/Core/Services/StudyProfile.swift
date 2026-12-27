import Foundation

// MARK: - Study Profile

/// The answers from the first-open setup. They stay on the device and can be
/// changed on the practice exam screen.
@MainActor
final class StudyProfile: ObservableObject {
    static let shared = StudyProfile()

    /// Nil until the user picks one.
    @Published var language: LanguageFilter? {
        didSet { defaults.set(language?.rawValue, forKey: Constants.Storage.studyLanguage) }
    }
    @Published var license: LicenseKind {
        didSet { defaults.set(license.rawValue, forKey: Constants.Storage.license) }
    }
    /// Nil until the user says.
    @Published var isUnder18: Bool? {
        didSet { defaults.set(isUnder18, forKey: Constants.Storage.under18) }
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        language = defaults.string(forKey: Constants.Storage.studyLanguage).flatMap(LanguageFilter.init)
        license = defaults.string(forKey: Constants.Storage.license).flatMap(LicenseKind.init) ?? .car
        isUnder18 = defaults.object(forKey: Constants.Storage.under18) as? Bool
    }

    var examRules: ExamRules {
        ExamRules.rules(for: license, isUnder18: isUnder18 ?? false)
    }

    var examLanguage: LanguageFilter {
        license == .car ? (language ?? .english) : .english
    }
}

// MARK: - Languages

extension LanguageFilter {
    /// The languages a user can study in.
    static let studyLanguages = allCases.filter { $0 != .all }

    /// The code used in the quiz files.
    var code: String {
        switch self {
        case .all, .english: return "en"
        case .spanish: return "es"
        case .turkish: return "tr"
        case .chinese: return "zh"
        case .arabic: return "ar"
        case .armenian: return "hy"
        case .farsi: return "fa"
        case .hindi: return "hi"
        case .korean: return "ko"
        case .punjabi: return "pa"
        case .russian: return "ru"
        case .tagalog: return "tl"
        case .vietnamese: return "vi"
        }
    }

    /// The language's own name, so people find it without reading English.
    var nativeName: String {
        switch self {
        case .all: return "All languages"
        case .english: return "English"
        case .spanish: return "Español"
        case .turkish: return "Türkçe"
        case .chinese: return "中文"
        case .arabic: return "العربية"
        case .armenian: return "Հայերեն"
        case .farsi: return "فارسی"
        case .hindi: return "हिन्दी"
        case .korean: return "한국어"
        case .punjabi: return "ਪੰਜਾਬੀ"
        case .russian: return "Русский"
        case .tagalog: return "Tagalog"
        case .vietnamese: return "Tiếng Việt"
        }
    }

    /// The first of the phone's languages that the app has tests in.
    static var fromDevice: LanguageFilter {
        for identifier in Locale.preferredLanguages {
            var code = Locale(identifier: identifier).language.languageCode?.identifier ?? ""
            if code == "fil" { code = "tl" }
            if let match = studyLanguages.first(where: { $0.code == code }) { return match }
        }
        return .english
    }
}
