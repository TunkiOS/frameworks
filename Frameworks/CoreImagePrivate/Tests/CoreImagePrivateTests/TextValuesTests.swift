import CoreGraphics
import Testing
@testable import CoreImagePrivate

@Suite struct TextValuesTests {
    @Test func numbersAreFoundInBracketsAndCommas() {
        #expect(TextValues.numbers(in: "[1 2 3]") == [1, 2, 3])
        #expect(TextValues.numbers(in: "1, 2.5,-3") == [1, 2.5, -3])
        #expect(TextValues.numbers(in: "zzz") == [])
        #expect(TextValues.numbers(in: "") == [])
        #expect(TextValues.numbers(in: "1 x 2") == [1, 2])
    }

    @Test func wholeNumbersPrintWithoutAFraction() {
        #expect(TextValues.format(3) == "3")
        #expect(TextValues.format(-2) == "-2")
        #expect(TextValues.format(0.25) == "0.25")
        #expect(TextValues.format(1e20) == "1e+20")
    }

    @Test func colorTextFollowsItsLength() {
        func parse(_ s: String) -> [CGFloat] { let c = TextValues.colorComponents(in: s); return [c.0, c.1, c.2, c.3] }
        #expect(parse("") == [0, 0, 0, 1])
        #expect(parse("0.5") == [0.5, 0.5, 0.5, 1])
        #expect(parse("0.5 0.25") == [0.5, 0.5, 0.5, 0.25])
        #expect(parse("1 0 0") == [1, 0, 0, 1])
        #expect(parse("1 0 0 0.5") == [1, 0, 0, 0.5])
        #expect(parse("1 0 0 0.5 9") == [1, 0, 0, 0.5])
    }

    @Test func rectanglesAndTransformsAsNumbers() {
        #expect(TextValues.values(of: CGRect(x: 1, y: 2, width: 3, height: 4)) == [1, 2, 3, 4])
        #expect(TextValues.values(of: CGAffineTransform(a: 1, b: 2, c: 3, d: 4, tx: 5, ty: 6)) == [1, 2, 3, 4, 5, 6])
    }
}
