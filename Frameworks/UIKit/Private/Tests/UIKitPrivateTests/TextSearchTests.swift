import Foundation
import Testing
@testable import UIKitPrivate

// The word-matching rules follow the documentation of UITextSearchOptions'
// word match methods; comparison is Foundation's.

private let text = "cat Cat concat cats, catalog"

@Test func containsFindsEveryMatch() {
    let spans = textSearchMatches(of: "cat", in: text, wordMatch: .contains, options: [])
    #expect(spans.map(\.location) == [0, 11, 15, 21])
    let folded = textSearchMatches(of: "cat", in: text, wordMatch: .contains, options: .caseInsensitive)
    #expect(folded.map(\.location) == [0, 4, 11, 15, 21])
}

@Test func wordMatchMethods() {
    #expect(textSearchMatches(of: "cat", in: text, wordMatch: .startsWith, options: .caseInsensitive).map(\.location) == [0, 4, 15, 21])
    #expect(textSearchMatches(of: "cat", in: text, wordMatch: .fullWord, options: .caseInsensitive).map(\.location) == [0, 4])
}

@Test func matchesDoNotOverlap() {
    #expect(textSearchMatches(of: "aa", in: "aaaaa", wordMatch: .contains, options: []).map(\.location) == [0, 2])
    #expect(textSearchMatches(of: "", in: "abc", wordMatch: .contains, options: []).isEmpty)
    #expect(textSearchMatches(of: "e", in: "héllo", wordMatch: .contains, options: .diacriticInsensitive).map(\.location) == [1])
}

@Test func highlightWraps() {
    #expect(nextHighlightIndex(from: nil, count: 3, forward: true) == 0)
    #expect(nextHighlightIndex(from: nil, count: 3, forward: false) == 2)
    #expect(nextHighlightIndex(from: 2, count: 3, forward: true) == 0)
    #expect(nextHighlightIndex(from: 0, count: 3, forward: false) == 2)
    #expect(nextHighlightIndex(from: 1, count: 0, forward: true) == nil)
}
