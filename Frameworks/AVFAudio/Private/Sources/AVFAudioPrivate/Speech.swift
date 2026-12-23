import Foundation
#if canImport(FoundationXML)
import FoundationXML
#endif

/// The text of a speech in SSML: what is between its tags.
public enum SpeechMarkup {
    private final class Reader: NSObject, XMLParserDelegate {
        var text = "", root: String?
        func parser(_ parser: XMLParser, didStartElement name: String, namespaceURI: String?, qualifiedName: String?, attributes: [String: String]) {
            if root == nil { root = name }
            // A pause keeps the words around it apart, and so does what is said in another way.
            if name == "break" || name == "sub" { text += " " }
        }
        func parser(_ parser: XMLParser, didEndElement name: String, namespaceURI: String?, qualifiedName: String?) {
            if name == "s" || name == "p" || name == "sub" { text += " " }
        }
        func parser(_ parser: XMLParser, foundCharacters string: String) { text += string }
    }
    /// Nil if it isn't a well-formed speech.
    public static func text(_ markup: String) -> String? {
        let reader = Reader(), parser = XMLParser(data: Data(markup.utf8))
        parser.delegate = reader
        guard parser.parse(), reader.root == "speak" else { return nil }
        return reader.text
    }
}

public enum SpeechText {
    /// Where the words of a text are, in UTF-16 units.
    public static func words(_ text: String) -> [Range<Int>] {
        var words: [Range<Int>] = [], start: Int?, at = 0
        for unit in text.utf16 {
            let isSpace = UnicodeScalar(unit).map { CharacterSet.whitespacesAndNewlines.contains($0) } ?? false
            if isSpace { if let begun = start { words.append(begun..<at); start = nil } } else if start == nil { start = at }
            at += 1
        }
        if let start { words.append(start..<at) }
        return words
    }
    /// The best of some languages for a wanted one: the same, or else the first with the same first part. Case and the kind of dash don't matter.
    public static func match(_ wanted: String, among languages: [String]) -> Int? {
        func plain(_ code: String) -> String { code.lowercased().replacingOccurrences(of: "_", with: "-") }
        let wanted = plain(wanted), first = wanted.split(separator: "-").first ?? ""
        return languages.firstIndex { plain($0) == wanted } ?? (wanted.contains("-") ? nil : languages.firstIndex { plain($0).split(separator: "-").first ?? "" == first })
    }
}
