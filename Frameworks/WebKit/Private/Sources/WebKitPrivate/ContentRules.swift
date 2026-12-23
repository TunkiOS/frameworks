import Foundation

/// Checks lists of rules that block parts of pages.
///
/// QUIRK: what is wrong, how it is said, and that the first rule with a mistake counts, are as Apple's on macOS 27.0; `mistakes` pins them.
public enum ContentRules {
    /// What is wrong with a list, or nil.
    public static func mistake(in text: String) -> String? {
        guard let list = try? JSONSerialization.jsonObject(with: Data(text.utf8), options: .fragmentsAllowed) else { return "Failed to parse the JSON String." }
        guard let rules = list as? [Any] else { return "Invalid input, the top level structure is not an array." }
        var count = 0
        for rule in rules {
            guard let rule = rule as? [String: Any] else { return "Invalid rule." }
            guard let trigger = rule["trigger"] as? [String: Any] else { return "Invalid trigger object." }
            if let mistake = mistake(inTrigger: trigger) { return mistake }
            guard let action = rule["action"] as? [String: Any] else { return "Invalid action object." }
            switch mistake(inAction: action) {
            case .wrong(let mistake): return mistake
            case .none: count += 1
            case .useless: break
            }
        }
        return count == 0 ? "Empty extension." : nil
    }

    private static let flags: [(key: String, names: Set<String>)] = [
        ("resource-type", ["document", "image", "style-sheet", "script", "font", "raw", "svg-document", "media", "popup", "ping", "fetch", "websocket", "other", "csp-report"]),
        ("load-type", ["first-party", "third-party"]), ("load-context", ["top-frame", "child-frame"]),
    ]
    private static let methods = ["get", "head", "options", "trace", "put", "delete", "post", "patch", "connect"]

    private static func mistake(inTrigger trigger: [String: Any]) -> String? {
        guard let filter = trigger["url-filter"] as? String, !filter.isEmpty else { return "Invalid url-filter object." }
        for (key, known) in flags {
            guard let value = trigger[key] else { continue }
            guard let names = value as? [Any] else { return "Invalid trigger flags array." }
            guard names.allSatisfy({ ($0 as? String).map(known.contains) ?? false }) else { return "Invalid string in the trigger flags array." }
        }
        if let method = trigger["request-method"] as? String, !methods.contains(method.lowercased()) {
            let names = methods.map { "\"\($0)\"" }
            return "The request-method string must be " + names.dropLast().joined(separator: ", ") + ", or " + names.last! + "."
        }
        let conditions = ["if-domain", "unless-domain", "if-top-url", "unless-top-url"].filter { trigger[$0] != nil }
        guard conditions.count < 2 else { return "A trigger cannot have more than one condition (if-domain, unless-domain, if-top-url, or unless-top-url)" }
        var patterns = [filter]
        if let condition = conditions.first {
            guard let values = trigger[condition] as? [String], !values.isEmpty else {
                return "Invalid list of if-domain, unless-domain, if-top-url, or unless-top-url conditions."
            }
            if condition.hasSuffix("url") {
                patterns += values
            } else if !values.allSatisfy({ $0.unicodeScalars.allSatisfy { $0.isASCII && !("A"..."Z").contains($0) } }) {
                return "Domains must be lower case ASCII. Use punycode to encode non-ASCII characters."
            }
        }
        return patterns.allSatisfy(isSupported(pattern:)) ? nil : "Invalid or unsupported regular expression."
    }

    private enum Verdict { case none, useless, wrong(String) }

    private static func mistake(inAction action: [String: Any]) -> Verdict {
        switch action["type"] as? String {
        case "block", "block-cookies", "ignore-previous-rules", "make-https", "notify": return .none
        case "css-display-none":
            guard let selector = action["selector"] as? String else { return .wrong("Invalid css-display-none action type. Requires a selector.") }
            // Whole selectors aren't checked here, only how they can begin.
            return selector.unicodeScalars.first.map { $0.properties.isAlphabetic || "*#.[:_-\\".unicodeScalars.contains($0) } ?? false ? .none : .useless
        case "redirect": return action["redirect"] is [String: Any] ? .none : .wrong("A redirect action must have a redirect member")
        case "modify-headers":
            guard let priority = action["priority"] as? Int, priority > 0 else { return .wrong("A priority must be a positive integer") }
            return .none
        default: return .wrong("Invalid action type.")
        }
    }

    /// Whether an address filter only uses what filters can: characters, sets, groups, `.`, `?`, `+`, `*`, and `^` and `$` at the ends.
    static func isSupported(pattern: String) -> Bool {
        var rest = Substring(pattern), depth = 0, canRepeat = false
        guard pattern.unicodeScalars.allSatisfy(\.isASCII) else { return false }
        if rest.first == "^" { rest.removeFirst() }
        while let character = rest.popFirst() {
            switch character {
            case "\\":
                guard let escaped = rest.popFirst(), !"bBdDwWsS".contains(escaped) else { return false }
                canRepeat = true
            case "[":
                if rest.first == "^" { rest.removeFirst() }
                var isOpen = true
                while isOpen, let member = rest.popFirst() {
                    if member == "\\" { _ = rest.popFirst() } else if member == "]" { isOpen = false }
                }
                guard !isOpen else { return false }
                canRepeat = true
            case "(":
                if rest.first == "?" {
                    guard rest.hasPrefix("?:") else { return false }
                    rest.removeFirst(2)
                }
                depth += 1
                canRepeat = false
            case ")":
                guard depth > 0 else { return false }
                depth -= 1
                canRepeat = true
            case "*", "+", "?":
                guard canRepeat else { return false }
                if rest.first == "?" { rest.removeFirst() }
                canRepeat = false
            case "$": return rest.isEmpty && depth == 0
            case "|", "^", "{", "}": return false
            default: canRepeat = true
            }
        }
        return depth == 0
    }
}
