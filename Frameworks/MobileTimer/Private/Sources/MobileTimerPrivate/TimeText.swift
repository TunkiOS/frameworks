import Foundation

/// A time of day in a language, as digits and a word such as "PM", because a clock draws these differently.
public struct TimeText {
    /// The time of day as the language writes it, with the word.
    let pattern: String
    let locale: Locale

    public init(locale: Locale) {
        self.locale = locale
        pattern = DateFormatter.dateFormat(fromTemplate: "jmm", options: 0, locale: locale) ?? "HH:mm"
    }
    init(pattern: String, locale: Locale) { (self.pattern, self.locale) = (pattern, locale) }

    private static func isWord(_ character: Character) -> Bool { "abB".contains(character) }
    /// The word as the pattern has it: "a" for "AM" and "PM", "B" for parts of the day.
    private var word: String { String(pattern.filter(Self.isWord)) }

    public var has24Hours: Bool { word.isEmpty }
    /// Whether the word is one for a part of the day, such as "in the evening".
    public var usesPartsOfTheDay: Bool { word.contains("B") }
    /// Whether the word comes first, as in Korean.
    public var startsWithWord: Bool { pattern.first.map(Self.isWord) ?? false }

    private func text(_ pattern: String, _ date: Date, _ zone: TimeZone) -> String {
        let formatter = DateFormatter()
        (formatter.locale, formatter.timeZone, formatter.dateFormat) = (locale, zone, pattern)
        return formatter.string(from: date)
    }
    public func digits(_ date: Date, in zone: TimeZone) -> String {
        text(pattern.filter { !Self.isWord($0) }.trimmingCharacters(in: .whitespacesAndNewlines), date, zone)
    }
    /// The word, or nil with 24 hours.
    public func word(_ date: Date, in zone: TimeZone) -> String? { has24Hours ? nil : text(word, date, zone) }
}
