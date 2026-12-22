import Testing
#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Foundation
@testable import UIKitPrivate

// List markers, moving through text, and line fragments in a container.

private func units(_ s: String) -> [UInt16] { Array(s.utf16) }

@Test func characterAndWordMovement() {
    let text = units("one  two, three")
    #expect(TextNavigation.nextWordEnd(in: text, from: 0) == 3)
    #expect(TextNavigation.nextWordEnd(in: text, from: 3) == 8)
    #expect(TextNavigation.previousWordStart(in: text, from: 15) == 10)
    #expect(TextNavigation.previousWordStart(in: text, from: 5) == 0)
    let w = TextNavigation.wordRange(in: text, at: 5)
    #expect(w.location == 5 && w.length == 3)
    let s = TextNavigation.wordRange(in: text, at: 3)
    #expect(s.location == 3 && s.length == 2)
    let pair = units("a\u{1F600}b")
    #expect(TextNavigation.nextCharacter(in: pair, from: 1) == 3)
    #expect(TextNavigation.previousCharacter(in: pair, from: 3) == 1)
    let crlf = units("a\r\nb")
    #expect(TextNavigation.nextCharacter(in: crlf, from: 1) == 3)
    #expect(TextNavigation.previousCharacter(in: crlf, from: 3) == 1)
    let accent = units("e\u{301}x")
    #expect(TextNavigation.nextCharacter(in: accent, from: 0) == 2)
    #expect(TextNavigation.previousCharacter(in: accent, from: 2) == 0)
}

@Test func paragraphsAndEdits() {
    let text = units("ab\ncde\n\nf")
    let p = TextNavigation.paragraphRange(in: text, at: 4)
    #expect(p.full.location == 3 && p.full.length == 4 && p.content.length == 3)
    let empty = TextNavigation.paragraphRange(in: text, at: 7)
    #expect(empty.full.location == 7 && empty.full.length == 1 && empty.content.length == 0)
    #expect(TextNavigation.position(5, afterReplacing: (1, 2), withLength: 5) == 8)
    #expect(TextNavigation.position(2, afterReplacing: (1, 2), withLength: 5) == 1)
    #expect(TextNavigation.position(0, afterReplacing: (1, 2), withLength: 5) == 0)
}

@Test func lineFragments() {
    let whole = LineFragmentGeometry.fragment(proposed: CGRect(x: 0, y: 0, width: 100, height: 10), container: CGSize(width: 50, height: 60), exclusions: [])
    #expect(whole.fragment == CGRect(x: 0, y: 0, width: 50, height: 10) && whole.remaining == .zero)
    let below = LineFragmentGeometry.fragment(proposed: CGRect(x: 0, y: 55, width: 100, height: 10), container: CGSize(width: 50, height: 60), exclusions: [])
    #expect(below.fragment == .zero)
    let split = LineFragmentGeometry.fragment(proposed: CGRect(x: 0, y: 0, width: 50, height: 10), container: CGSize(width: 50, height: 60),
                                              exclusions: [CGRect(x: 20, y: 0, width: 10, height: 100)])
    #expect(split.fragment == CGRect(x: 0, y: 0, width: 20, height: 10) && split.remaining == CGRect(x: 30, y: 0, width: 20, height: 10))
    let reversed = LineFragmentGeometry.fragment(proposed: CGRect(x: 0, y: 0, width: 50, height: 10), container: CGSize(width: 50, height: 60),
                                                 exclusions: [CGRect(x: 20, y: 0, width: 10, height: 100)], rightToLeft: true)
    #expect(reversed.fragment == CGRect(x: 30, y: 0, width: 20, height: 10) && reversed.remaining == CGRect(x: 0, y: 0, width: 20, height: 10))
    let clear = LineFragmentGeometry.fragment(proposed: CGRect(x: 0, y: 20, width: 50, height: 10), container: CGSize(width: 50, height: 60),
                                              exclusions: [CGRect(x: 20, y: 0, width: 10, height: 10)])
    #expect(clear.fragment == CGRect(x: 0, y: 20, width: 50, height: 10))
}

@Test func listMarkers() {
    #expect(TextListMarkers.marker(format: "{decimal}.", number: 3) == "3.")
    #expect(TextListMarkers.marker(format: "{lower-alpha}", number: 27) == "a")
    #expect(TextListMarkers.marker(format: "{upper-roman}", number: 1994) == "MCMXCIV")
    #expect(TextListMarkers.marker(format: "{upper-hexadecimal}", number: 30) == "1E")
    #expect(TextListMarkers.marker(format: "{octal}", number: 8) == "10")
    #expect(TextListMarkers.marker(format: "{disc}", number: 9) == "\u{2022}")
    #expect(TextListMarkers.marker(format: "({unknown})", number: 2) == "({unknown})")
    #expect(TextListMarkers.marker(format: "plain", number: 2) == "plain")
    #expect(TextListMarkers.isOrdered("{lower-roman}"))
    #expect(!TextListMarkers.isOrdered("{square}"))
}
