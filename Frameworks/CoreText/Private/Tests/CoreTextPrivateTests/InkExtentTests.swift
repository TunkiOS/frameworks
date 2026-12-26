import SwiftText
import Testing
@testable import CoreTextPrivate

struct InkExtentTests {

    /// Two boxes with nothing between them, one higher than the other.
    static let boxes: [PathElement] = [
        .move(to: .init(x: 1, y: -4)), .line(to: .init(x: 2, y: -4)), .line(to: .init(x: 2, y: 0)), .line(to: .init(x: 1, y: 0)), .close,
        .move(to: .init(x: 5, y: -1)), .line(to: .init(x: 8, y: -1)), .line(to: .init(x: 8, y: 6)), .line(to: .init(x: 5, y: 6)), .close,
    ]

    @Test func boxesBetweenHeights() {
        #expect(SizedFont.extents(of: Self.boxes, between: -3 ... -2) == [1 ... 2])
        #expect(SizedFont.extents(of: Self.boxes, between: -3 ... -0.5) == [1 ... 2, 5 ... 8])
        #expect(SizedFont.extents(of: Self.boxes, between: 2 ... 3) == [5 ... 8])
        #expect(SizedFont.extents(of: Self.boxes, between: -9 ... -5).isEmpty)
        // What only touches a height isn't between them.
        #expect(SizedFont.extents(of: Self.boxes, between: -6 ... -4).isEmpty)
        #expect(SizedFont.extents(of: [], between: -1 ... 1).isEmpty)
    }

    /// Legs are apart where they are connected above, and together where they are connected below, wherever the contour starts.
    @Test(arguments: 0 ..< 8) func legs(first: Int) {
        let arch: [Point] = [.init(x: 0, y: 0), .init(x: 0, y: 10), .init(x: 9, y: 10), .init(x: 9, y: 0), .init(x: 7, y: 0), .init(x: 7, y: 8), .init(x: 2, y: 8), .init(x: 2, y: 0)]
        func outline(isTurned: Bool) -> [PathElement] {
            let points = (arch[first...] + arch[..<first]).map { Point(x: $0.x, y: isTurned ? 10 - $0.y : $0.y) }
            return [.move(to: points[0])] + points.dropFirst().map { .line(to: $0) } + [.close]
        }
        for heights in [3.0 ... 4, -1 ... 1] {
            #expect(SizedFont.extents(of: outline(isTurned: false), between: heights).sorted { $0.lowerBound < $1.lowerBound } == [0 ... 2, 7 ... 9])
        }
        // The outer side is one part, and the inner another inside it.
        #expect(SizedFont.extents(of: outline(isTurned: true), between: 5 ... 6).contains(0 ... 9))
    }

    @Test func slantsAndCurves() throws {
        // As wide as it is at the heights, not as it is in all.
        let slanted: [PathElement] = [.move(to: .init(x: 0, y: 0)), .line(to: .init(x: 10, y: 10)), .line(to: .init(x: 12, y: 10)), .line(to: .init(x: 2, y: 0))]
        #expect(SizedFont.extents(of: slanted, between: 4 ... 6) == [4 ... 8])
        let quadratic: [PathElement] = [.move(to: .init(x: 0, y: 0)), .quadCurve(to: .init(x: 0, y: 10), control: .init(x: 10, y: 5)), .close]
        let extent = try #require(SizedFont.extents(of: quadratic, between: 4 ... 6).first)
        #expect(abs(extent.lowerBound) < 0.01 && abs(extent.upperBound - 5) < 0.02)
        let cubic: [PathElement] = [.move(to: .init(x: 0, y: 0)), .curve(to: .init(x: 0, y: 10), control1: .init(x: 8, y: 0), control2: .init(x: 8, y: 10)), .close]
        let other = try #require(SizedFont.extents(of: cubic, between: 4 ... 6).first)
        #expect(abs(other.lowerBound) < 0.01 && abs(other.upperBound - 6) < 0.02)
    }

    @Test func scripts() {
        for letter in "日々〇㐀豈⼀𠀀かゝカヽㇰﾊ㋐한ㄱᄀﾡ".unicodeScalars { #expect(letter.isEastAsian, "\(letter)") }
        // Punctuation, circled numbers and bopomofo are of other scripts, or of none.
        for letter in "aЖ、。「〆〓①ㄅＡ！ꀀ".unicodeScalars { #expect(!letter.isEastAsian, "\(letter)") }
    }
}
