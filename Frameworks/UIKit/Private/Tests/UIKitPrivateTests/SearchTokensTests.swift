import Testing
@testable import UIKitPrivate

@Suite struct SearchTokensTests {
    // Two tokens, then "hello": the shape recorded from a system search field.
    let layout = SearchTokenText(tokenCount: 2, length: 7)

    @Test func textualSpanFollowsTheTokens() {
        #expect(layout.textualSpan == TextSpan(location: 2, length: 5))
        #expect(SearchTokenText(tokenCount: 0, length: 0).textualSpan == TextSpan(location: 0, length: 0))
    }

    @Test func tokenOffsetsAreTheirIndexes() {
        #expect(layout.offset(ofToken: 0) == 0)
        #expect(layout.offset(ofToken: 1) == 1)
        #expect(layout.offset(ofToken: 9) == 2)
        #expect(layout.offset(ofToken: -1) == 0)
    }

    @Test func spansTakeInTheTokensTheyCover() {
        #expect(layout.tokens(in: TextSpan(location: 0, length: 7)) == 0..<2)
        #expect(layout.tokens(in: TextSpan(location: 1, length: 3)) == 1..<2)
        #expect(layout.tokens(in: TextSpan(location: 2, length: 5)).isEmpty)
    }

    @Test func textualPartLeavesTheTokensOut() {
        #expect(layout.textualPart(of: TextSpan(location: 0, length: 7)) == TextSpan(location: 2, length: 5))
        #expect(layout.textualPart(of: TextSpan(location: 0, length: 1)) == TextSpan(location: 2, length: 0))
        #expect(layout.textualPart(of: TextSpan(location: 4, length: 9)) == TextSpan(location: 4, length: 3))
    }

    @Test func lengthIsNeverShorterThanTheTokens() {
        #expect(SearchTokenText(tokenCount: 3, length: 1).length == 3)
    }
}
