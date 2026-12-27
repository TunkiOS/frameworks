import HIToolboxPrivate
import Testing

@Suite struct TextBoxTests {
    private func box(_ text: String, width: Int = 50, wraps: Bool = true, flushness: Double = 0) -> TextBox {
        TextBox(text, width: width, wraps: wraps, flushness: flushness, lineHeight: 12) { Double($0.count * 10) }
    }

    @Test func aLineIsPlacedByItsFlushness() {
        #expect(box("abc").lines == [.init(text: "abc", left: 0, top: 0)])
        #expect(box("abc", flushness: 0.5).left == 10)
        let right = box("abc", flushness: 1)
        #expect(right.left == 20)
        #expect(right.width == 30)
        #expect(right.height == 12)
        #expect(box("abc", flushness: 9).left == 20)
    }

    @Test func linesWrapUnlessToldNotTo() {
        let wrapped = box("abcd efgh")
        #expect(wrapped.lines.count == 2)
        #expect(wrapped.lines.last?.top == 12)
        #expect(wrapped.height == 24)
        #expect(wrapped.width <= 50)
        let single = box("abcd efgh", wraps: false)
        #expect(single.lines.count == 1)
        #expect(single.width == 90)
    }

    @Test func theSmallestRectangleHoldsEveryLine() {
        let two = box("ab\rabcd", flushness: 1)
        #expect(two.lines.map(\.left) == [30, 10])
        #expect(two.left == 10)
        #expect(two.width == 40)
    }

    @Test func textStopsWhereTheEncodingChanges() {
        #expect(SingleEncodingText.roman("caf\u{E9}") == [0x63, 0x61, 0x66, 0x8E])
        #expect(SingleEncodingText.roman("ab\u{65E5}c") == [0x61, 0x62])
        #expect(SingleEncodingText.roman("\u{65E5}c") == [0x3F, 0x63])
        #expect(SingleEncodingText.roman("").isEmpty)
    }
}
