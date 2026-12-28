import Foundation

struct CoachQuestionSelection {
    let questionId: String
    let selectedDate: String
    let instanceId: String
    let recentQuestionIds: [String]
    let language: String
}

final class QuestionWidgetStore {
    static let appGroup = "group.com.turskyi.lifecoach"
    private enum Key {
        static let questionId = "currentQuestionId"
        static let selectedDate = "selectedDate"
        static let instanceId = "instanceId"
        static let recentIds = "recentQuestionIds"
        static let language = "language"
    }

    private let defaults: UserDefaults?

    init() {
        defaults = UserDefaults(suiteName: Self.appGroup)
    }

    @discardableResult
    func setLanguage(_ code: String, now: Date = Date()) -> Bool {
        guard let defaults else { return false }
        let language = normalizedLanguage(code)
        defaults.set(language, forKey: Key.language)
        _ = current(now: now)
        return true
    }

    func current(now: Date = Date()) -> CoachQuestionSelection {
        guard let defaults else {
            return CoachQuestionSelection(
                questionId: QuestionCatalog.all.first?.id ?? "q01",
                selectedDate: localDateKey(now),
                instanceId: UUID().uuidString,
                recentQuestionIds: [],
                language: fallbackLanguage()
            )
        }
        let language = storedLanguage(defaults) ?? fallbackLanguage()
        let today = localDateKey(now)
        let currentId = defaults.string(forKey: Key.questionId)
        if let currentId,
           QuestionCatalog.question(id: currentId) != nil,
           defaults.string(forKey: Key.selectedDate) == today,
           let instanceId = defaults.string(forKey: Key.instanceId) {
            return CoachQuestionSelection(
                questionId: currentId,
                selectedDate: today,
                instanceId: instanceId,
                recentQuestionIds: validRecentIds(defaults),
                language: language
            )
        }
        return selectNext(defaults: defaults, date: today, language: language)
    }

    func refresh(now: Date = Date()) -> CoachQuestionSelection {
        guard let defaults else { return current(now: now) }
        let active = current(now: now)
        return selectNext(
            defaults: defaults,
            date: localDateKey(now),
            language: active.language
        )
    }

    private func selectNext(
        defaults: UserDefaults,
        date: String,
        language: String
    ) -> CoachQuestionSelection {
        guard !QuestionCatalog.all.isEmpty else {
            return CoachQuestionSelection(
                questionId: "q01",
                selectedDate: date,
                instanceId: UUID().uuidString,
                recentQuestionIds: [],
                language: language
            )
        }

        var recent = validRecentIds(defaults)
        let currentId = defaults.string(forKey: Key.questionId)
        if let currentId,
           QuestionCatalog.question(id: currentId) != nil,
           !recent.contains(currentId) {
            recent.append(currentId)
        }

        var available = QuestionCatalog.all.filter { !recent.contains($0.id) }
        if available.isEmpty {
            recent = []
            if let currentId, QuestionCatalog.question(id: currentId) != nil {
                recent.append(currentId)
            }
            available = QuestionCatalog.all.filter { !recent.contains($0.id) }
        }
        if available.isEmpty {
            available = QuestionCatalog.all
            recent = []
        }

        let question = available[Int.random(in: 0..<available.count)]
        recent.append(question.id)
        let instanceId = UUID().uuidString
        defaults.set(question.id, forKey: Key.questionId)
        defaults.set(date, forKey: Key.selectedDate)
        defaults.set(instanceId, forKey: Key.instanceId)
        defaults.set(recent, forKey: Key.recentIds)
        defaults.set(language, forKey: Key.language)
        return CoachQuestionSelection(
            questionId: question.id,
            selectedDate: date,
            instanceId: instanceId,
            recentQuestionIds: recent,
            language: language
        )
    }

    private func validRecentIds(_ defaults: UserDefaults) -> [String] {
        (defaults.stringArray(forKey: Key.recentIds) ?? [])
            .filter { QuestionCatalog.question(id: $0) != nil }
    }

    private func storedLanguage(_ defaults: UserDefaults) -> String? {
        guard let value = defaults.string(forKey: Key.language),
              value == "en" || value == "uk" else {
            return nil
        }
        return value
    }

    private func normalizedLanguage(_ value: String) -> String {
        value == "uk" ? "uk" : "en"
    }

    private func fallbackLanguage() -> String {
        Locale.current.languageCode == "uk" ? "uk" : "en"
    }

    private func localDateKey(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar.current
        formatter.timeZone = TimeZone.current
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}
