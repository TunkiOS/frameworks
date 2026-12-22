/// How the methods of Objective-C protocols are named in JavaScript.
public enum ExportNames {
    /// What the macro JSExportAs puts between a method's selector and the name to give it.
    private static let marker = "__JS_EXPORT_AS__"

    /// The parts of a selector without the colons, each after the first with a capital: "doFoo:withBar:" is doFooWithBar.
    public static func name(ofSelector selector: String) -> String {
        let parts = selector.split(separator: ":")
        guard let first = parts.first else { return selector }
        return parts.dropFirst().reduce(String(first)) { $0 + $1.prefix(1).uppercased() + $1.dropFirst() }
    }

    /// The selector and the name in the selector of a method that JSExportAs declares, or nil for another method.
    public static func renaming(inSelector selector: String) -> (selector: String, name: String)? {
        let text = Array(selector.utf8), marker = Array(marker.utf8)
        guard text.count > marker.count, let start = (0...text.count - marker.count).first(where: { text[$0...].starts(with: marker) }) else { return nil }
        let name = text[(start + marker.count)...].prefix { $0 != UInt8(ascii: ":") }
        return (String(decoding: text[..<start], as: UTF8.self), String(decoding: name, as: UTF8.self))
    }

    /// Whether a selector is of a family of methods: its first word, after any underscores, is the family's name.
    private static func isInFamily(_ family: String, _ selector: String) -> Bool {
        let name = selector.drop { $0 == "_" }
        guard name.hasPrefix(family) else { return false }
        return !(name.dropFirst(family.count).first?.isLowercase ?? false)
    }

    public static func isInitializer(_ selector: String) -> Bool { isInFamily("init", selector) }

    /// Whether the caller owns what the method returns.
    public static func returnsOwned(_ selector: String) -> Bool {
        ["init", "new", "copy", "mutableCopy", "alloc"].contains { isInFamily($0, selector) }
    }
}
