/// Shaders that iOS's compiler takes and stricter ones refuse.
public enum ShaderSource {
    /// The same shader for a strict compiler, or nil if nothing has to change:
    /// - Text after `#else` and `#endif` is left out.
    /// - `#extension` goes before all code. It stays without effect where the extension is missing.
    public static func fitted(_ source: String) -> String? {
        var lines = source.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
        var moved: [String] = []
        var hasCode = false, changed = false
        for (index, line) in lines.enumerated() {
            guard let directive = Directive(line) else {
                hasCode = hasCode || !isBlank(line)
                continue
            }
            switch directive.name {
            case "else", "endif":
                guard !directive.rest.isEmpty, !directive.rest.hasPrefix("//"), !directive.rest.hasPrefix("/*") else { continue }
                lines[index] = "#" + directive.name
                changed = true
            case "extension" where hasCode:
                guard let name = directive.rest.split(separator: ":").first.map(trimmed), !name.isEmpty, name != "all" else { continue }
                moved += ["#ifdef " + name, line, "#endif"]
                lines[index] = ""
                changed = true
            default:
                break
            }
        }
        guard changed else { return nil }
        let start = lines.firstIndex { Directive($0)?.name == "version" }.map { $0 + 1 } ?? 0
        lines.insert(contentsOf: moved, at: start)
        return lines.joined(separator: "\n")
    }

    private struct Directive {
        var name: String
        var rest: String

        init?(_ line: String) {
            let text = trimmed(line[...])
            guard text.hasPrefix("#") else { return nil }
            let body = trimmed(text.dropFirst())
            name = String(body.prefix { $0.isLetter })
            rest = trimmed(body.dropFirst(name.count))
        }
    }

    private static func trimmed(_ text: Substring) -> String {
        let start = text.drop { $0.isWhitespace }
        return String(start.reversed().drop { $0.isWhitespace }.reversed())
    }

    /// Whether a line has no code as far as the order of things goes.
    private static func isBlank(_ line: String) -> Bool {
        let text = trimmed(line[...])
        return text.isEmpty || text.hasPrefix("//")
    }
}
