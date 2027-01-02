import SwiftText

/// Short texts that are one line, such as the labels of a program, which makes the same ones again and again.
public enum ShortTexts {
    private struct Key: Hashable {
        let units: [UInt16]
        let attributes: AttributedText.Attributes

        func hash(into hasher: inout Hasher) {
            units.withUnsafeBytes { hasher.combine(bytes: $0) }
            hasher.combine(attributes.font.size)
        }
    }

    /// The lines made of late, each where its key's hash puts it. One that comes to the place of another takes it, so a program
    /// that makes texts which never come again pays for none of them but the one it has.
    private static let kept = Guarded([(key: Key, line: TextLine)?](repeating: nil, count: 256))
    private static let longest = 32

    /// A text's line, which is made if it isn't there; its text is ``SwiftText/TextLine/text``.
    ///
    /// - Parameter isKept: Whether the caller keeps it, so that it needn't be kept here too.
    public static func line(_ units: [UInt16], pieces: [AttributedText.Piece], fonts: [SizedFont], isKept: Bool = false) -> TextLine {
        // A short text of letters that its font has is kept here or by the caller as a line, so what it is shaped to needn't be kept as well.
        let isPlain = units.count <= longest && units.allSatisfy { 0x20 ..< 0x7F ~= $0 }
        func make() -> TextLine { AttributedText(units, pieces: pieces, fonts: fonts, keepsShapes: !isPlain).line() }
        guard !isKept, pieces.count == 1, units.count <= longest, pieces[0].attributes.ruby == nil, fonts.allSatisfy({ $0.cascade.isEmpty }) else { return make() }
        let key = Key(units: units, attributes: pieces[0].attributes), slot = key.hashValue & 255
        if let known = kept({ $0[slot] }), known.key == key { return known.line }
        let line = make()
        if lasts(line) { kept { $0[slot] = (key, line) } }
        return line
    }

    /// Whether a line stays as it is whatever fonts come or go: all of it is drawn by its own font. A font that is added later may
    /// have what this one lacks.
    public static func lasts(_ line: TextLine) -> Bool { line.runs.allSatisfy { !$0.isFallback && $0.glyphs.allSatisfy { $0.id != 0 } } }
}
