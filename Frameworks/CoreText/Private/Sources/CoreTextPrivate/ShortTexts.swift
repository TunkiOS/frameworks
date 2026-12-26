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

    /// The lines made of late, and those before them, which go when there are too many.
    private static let kept = Guarded((new: [Key: TextLine](), old: [Key: TextLine]()))
    private static let limit = 256, longest = 32

    /// A text's line, which is made if it isn't there; its text is ``SwiftText/TextLine/text``.
    public static func line(_ units: [UInt16], pieces: [AttributedText.Piece], fonts: [SizedFont]) -> TextLine {
        func make() -> TextLine { AttributedText(units, pieces: pieces, fonts: fonts).line() }
        guard pieces.count == 1, units.count <= longest, pieces[0].attributes.ruby == nil, fonts.allSatisfy(\.cascade.isEmpty) else { return make() }
        let key = Key(units: units, attributes: pieces[0].attributes)
        let known: TextLine? = kept { kept in
            if let line = kept.new[key] { return line }
            guard let line = kept.old[key] else { return nil }
            add(line, key, to: &kept)
            return line
        }
        if let known { return known }
        let line = make()
        // A font that is added later may have what this one lacks.
        if line.runs.allSatisfy({ !$0.isFallback && $0.glyphs.allSatisfy { $0.id != 0 } }) { kept { add(line, key, to: &$0) } }
        return line
    }

    private static func add(_ line: TextLine, _ key: Key, to kept: inout (new: [Key: TextLine], old: [Key: TextLine])) {
        if kept.new.count >= limit { kept = ([:], kept.new) }
        kept.new[key] = line
    }
}
