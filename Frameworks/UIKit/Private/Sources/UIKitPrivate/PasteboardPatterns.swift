import Foundation

/// The kinds of text a pasteboard can be asked about without being read:
/// the three that judge the whole text, worked out here, and the ones that
/// look for a match inside it, which the platform's data detector finds.
public enum PasteboardTextPattern: String, CaseIterable, Sendable {
    case probableWebURL = "com.apple.uikit.pasteboard-detection-pattern.probable-web-url"
    case probableWebSearch = "com.apple.uikit.pasteboard-detection-pattern.probable-web-search"
    case number = "com.apple.uikit.pasteboard-detection-pattern.number"
}

/// Judging a pasteboard string as a whole.
public enum PasteboardPatterns {
    /// The text with the white space at its ends taken off.
    static func trimmed(_ text: String) -> Substring {
        let isSpace: (Character) -> Bool = { $0.isWhitespace || $0.isNewline }
        guard let start = text.firstIndex(where: { !isSpace($0) }),
              let end = text.lastIndex(where: { !isSpace($0) }) else { return "" }
        return text[start...end]
    }

    /// The number the text is, if all of it is one: digits with an optional
    /// sign, decimal point and exponent.
    public static func number(in text: String) -> Double? {
        let body = trimmed(text)
        guard !body.isEmpty, body.allSatisfy({ $0.isASCII && ($0.isNumber || "+-.eE".contains($0)) }),
              body.contains(where: \.isNumber) else { return nil }
        return Double(String(body))
    }

    /// Whether the text is likely a web address: one word that is an http or
    /// https URL with a host, or a host name of dotted labels ending in a
    /// letter label, with an optional path.
    public static func isProbableWebURL(_ text: String) -> Bool {
        let body = trimmed(text)
        guard !body.isEmpty, !body.contains(where: { $0.isWhitespace || $0.isNewline }) else { return false }
        let lower = body.lowercased()
        if lower.hasPrefix("http://") || lower.hasPrefix("https://") {
            let rest = lower.drop(while: { $0 != ":" }).dropFirst(3)
            return !rest.isEmpty && rest.first != "/"
        }
        let host = lower.prefix { $0 != "/" && $0 != "?" && $0 != "#" && $0 != ":" }
        let labels = host.split(separator: ".", omittingEmptySubsequences: false)
        guard labels.count >= 2, labels.allSatisfy({ label in
            !label.isEmpty && label.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "-") }
        }) else { return false }
        let top = labels.last!
        return top.count >= 2 && top.allSatisfy(\.isLetter)
    }

    /// Whether the text is likely words to search for: some text that is
    /// neither a web address nor a number.
    public static func isProbableWebSearch(_ text: String) -> Bool {
        !trimmed(text).isEmpty && !isProbableWebURL(text) && number(in: text) == nil
    }

    /// Which of the patterns the text matches.
    public static func matches(_ patterns: Set<PasteboardTextPattern>, in text: String) -> Set<PasteboardTextPattern> {
        patterns.filter { pattern in
            switch pattern {
            case .probableWebURL: return isProbableWebURL(text)
            case .probableWebSearch: return isProbableWebSearch(text)
            case .number: return number(in: text) != nil
            }
        }
    }
}
