import CoreTextPrivate
import Foundation
import Testing

/// These need a Mac's own fonts, and are of nothing where there are none.
@Suite struct TextLineTests {
    private func text(_ string: String, _ name: String = "Helvetica", size: Double = 20, change: (inout AttributedText.Attributes) -> Void = { _ in }) -> AttributedText? {
        guard let face = FontCatalog.shared.typeface(named: name), face.location.path?.hasPrefix("/System/Library/") == true else { return nil }
        var attributes = AttributedText.Attributes(font: SizedFont(face, size: size))
        change(&attributes)
        let units = Array(string.utf16)
        return AttributedText(units, pieces: [.init(end: units.count, attributes: attributes)])
    }
    private func line(_ text: AttributedText) -> TextLine { text.line(0 ..< text.count, offset: 0) }
    private func isNear(_ a: Double, _ b: Double) -> Bool { abs(a - b) < 0.02 }

    @Test func boundsOfOldFonts() throws {
        guard let old = text("ab"), let new = text("ab", "TimesNewRomanPSMT") else { return }
        let bounds = try #require(line(old).bounds()), metrics = line(old).metrics
        #expect(isNear(bounds.top, 19.4) && isNear(bounds.bottom, -4.6) && isNear(metrics.ascent, 15.4))
        let newer = line(new)
        #expect(isNear(try #require(newer.bounds()).top, newer.metrics.ascent))
    }

    @Test func trackingAtTheEnd() {
        guard let tracked = text("ab  ", change: { $0.tracking = 3 }), let kerned = text("ab  ", change: { $0.kerning = 3 }) else { return }
        #expect(isNear(line(tracked).trailingWhitespaceWidth - line(kerned).trailingWhitespaceWidth, 3))
    }

    @Test func hangingPunctuation() throws {
        guard let quoted = text("\u{201C}ab,"), let plain = text("ab") else { return }
        let whole = line(quoted), bounds = try #require(whole.bounds(.hangingPunctuation))
        #expect(isNear(bounds.width, line(plain).width) && bounds.left > 0 && bounds.right < whole.width)
        // Other marks stay in.
        guard let other = text("(ab)") else { return }
        #expect(isNear(try #require(line(other).bounds(.hangingPunctuation)).width, line(other).width))
    }

    @Test(arguments: [("AV", [0, 63.01, 126.03]), ("World", [0, 93.51, 148.24, 181.54, 203.76, 259.38]), ("AVAV", [0, 63.01, 122.34, 181.67, 244.68])])
    func caretsInKerning(_ string: String, _ places: [Double]) {
        guard let text = text(string, size: 100) else { return }
        let line = line(text)
        for (index, place) in places.enumerated() { #expect(isNear(line.caret(at: index).primary, place)) }
    }

    @Test func textInAShape() {
        guard let text = text("The quick brown fox jumps over the lazy dog.") else { return }
        let outline = TextFrame.Outline([.move(to: .init(x: 0, y: 0)), .line(to: .init(x: 200, y: 0)), .line(to: .init(x: 200, y: 60)), .line(to: .init(x: 0, y: 60)), .close])
        let frame = text.frame(0 ..< text.count, in: outline)
        #expect(frame.lines.map(\.range.lowerBound) == [0, 20])
        #expect(frame.visibleRange == 0 ..< 40 && isNear(frame.origins[0].y, 41) && isNear(frame.origins[1].y, 17))
        #expect(text.frame(0 ..< text.count, in: TextFrame.Outline([])).lines.isEmpty)
        #expect(text.suggestedSize(0 ..< text.count, width: 0, height: 0).range == 0 ..< text.count)
    }
}
