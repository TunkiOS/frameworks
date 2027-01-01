import Foundation
import Testing
@testable import UIKitPrivate

// Every number here was observed through UITextField's and UITextView's public methods on Mac Catalyst 27.0, whose
// screen has two pixels to a point.

private let none = TextFieldLayout.Insets(top: 0, left: 0, bottom: 0, right: 0)
private let line = TextFieldLayout.Insets(top: 2, left: 2, bottom: 2, right: 2)
private let bezel = TextFieldLayout.Insets(top: 4, left: 7, bottom: 1, right: 7)
private let rounded = TextFieldLayout.Insets(top: 2, left: 7, bottom: 2, right: 7)

private func rect(_ x: Double, _ y: Double, _ width: Double, _ height: Double) -> CGRect { CGRect(x: x, y: y, width: width, height: height) }

@Suite struct TextFieldLayoutTests {
    @Test func aSearchFieldGrowsWithTheLineOfItsFont() {
        // The system font at 6, 13, 30 and 50 points, whose usual line is 15 points, and a text style's font.
        for (line, height) in [(7, 13), (15, 28), (16, 30), (35, 65.5), (59, 110)] as [(Double, Double)] {
            #expect(TextFieldLayout.searchHeight(lineHeight: line, usualLineHeight: 15) == height)
        }
        #expect(TextFieldLayout.searchHeight(lineHeight: 28.265625, usualLineHeight: 20.021484375) == 39.5)
        #expect(TextFieldLayout.searchHeight(lineHeight: 62, usualLineHeight: nil) == 28)
    }

    /// A view of 20 leads and one of 30 trails, in a field without a border.
    @Test func fromRightToLeft() {
        func text(_ leading: Double?, _ trailing: Double?, clear: Bool = false) -> CGRect {
            TextFieldLayout.mirroredTextRect(bounds: rect(0, 0, 200, 34), insets: none, leadingWidth: leading, trailingWidth: trailing, showsClearButton: clear, scale: 2)
        }
        #expect(text(nil, nil) == rect(0, 0, 200, 34) && text(20, nil) == rect(0, 0, 180, 34))
        #expect(text(nil, 30) == rect(57, 0, 143, 34) && text(20, 30) == rect(57, 0, 123, 34))
        #expect(TextFieldLayout.clearButtonRect(bounds: rect(0, 0, 200, 34), rightToLeft: true).minX == 5)
        #expect(TextFieldLayout.sideWidth(leading: nil, trailing: 30, showsClearButton: false, trailingInset: 0, scale: 2, rightToLeft: true) == 57)
        #expect(TextFieldLayout.sideWidth(leading: nil, trailing: 10.3, showsClearButton: true, trailingInset: 7, scale: 2, rightToLeft: true) == 37)
    }

    @Test func textRectKeepsTheInsetsWhereTheyFit() {
        for (insets, expected) in [(none, rect(0, 0, 200, 40)), (line, rect(2, 2, 196, 36)), (bezel, rect(7, 4, 186, 35)), (rounded, rect(7, 2, 186, 36))] {
            #expect(TextFieldLayout.textRect(bounds: rect(0, 0, 200, 40), insets: insets, scale: 2) == expected)
        }
    }

    @Test func insetsThatDoNotFitMeetInTheMiddle() {
        for (bounds, expected) in [(rect(0, 0, 9, 6), rect(4.5, 4, 0, 1)), (rect(0, 0, 100, 2), rect(7, 2.5, 86, 0)), (rect(0, 0, 100, 4), rect(7, 3.5, 86, 0)),
                                   (rect(0, 0, 0.75, 6), rect(0, 4, 0.5, 1)), (rect(10.3, 10.3, 14.25, 2), rect(17, 12.5, 1, 0.5))] {
            #expect(TextFieldLayout.textRect(bounds: bounds, insets: bezel, scale: 2) == expected, "\(bounds)")
        }
    }

    @Test func boundsWithoutAnExtentKeepNoInsets() {
        #expect(TextFieldLayout.textRect(bounds: .zero, insets: bezel, scale: 2) == .zero)
        #expect(TextFieldLayout.textRect(bounds: rect(0, 0, 50, 0), insets: bezel, scale: 2) == rect(0, 0, 50, 0))
        #expect(TextFieldLayout.textRect(bounds: rect(10.3, 10.3, 0, 2), insets: rounded, scale: 2) == rect(10, 10, 0.5, 2.5))
    }

    @Test func viewsAtTheSidesNarrowTheText() {
        #expect(TextFieldLayout.textRect(bounds: rect(0, 0, 200, 40), insets: rounded, leadingWidth: 20, trailing: .view(minX: 170), scale: 2) == rect(27, 2, 143, 36))
        // They push it no further than the trailing inset, and leave it no less than nothing.
        #expect(TextFieldLayout.textRect(bounds: rect(0, 0, 20, 20), insets: bezel, leadingWidth: 10, scale: 2) == rect(13, 4, 0, 15))
        #expect(TextFieldLayout.textRect(bounds: rect(0, 0, 30, 20), insets: bezel, leadingWidth: 20, trailing: .view(minX: 10), scale: 2) == rect(23, 4, 0, 15))
    }

    @Test func aClearButtonTakesTwentySevenPointsBeforeTheInset() {
        for (insets, expected) in [(none, rect(0, 0, 173, 40)), (line, rect(2, 2, 169, 36)), (bezel, rect(7, 4, 159, 35)), (rounded, rect(7, 2, 159, 36))] {
            #expect(TextFieldLayout.textRect(bounds: rect(0, 0, 200, 40), insets: insets, trailing: .clearButton, scale: 2) == expected)
        }
        #expect(TextFieldLayout.textRect(bounds: rect(12, 5, 100, 40), insets: bezel, leadingWidth: 20, trailing: .clearButton, scale: 2) == rect(39, 9, 39, 35))
    }

    @Test func theClearButtonLiesOnWholePoints() {
        #expect(TextFieldLayout.clearButtonRect(bounds: rect(0, 0, 200, 40)) == rect(176, 11, 19, 19))
        #expect(TextFieldLayout.clearButtonRect(bounds: rect(0, 0, 100.25, 30)) == rect(76, 6, 19, 19))
        #expect(TextFieldLayout.clearButtonRect(bounds: rect(0, 0, 100.5, 30)) == rect(77, 6, 19, 19))
    }

    @Test func sideViewsLieOnWholePixels() {
        let bounds = rect(0, 0, 100, 30)
        #expect(TextFieldLayout.sideRect(size: CGSize(width: 17.2, height: 12.7), minX: 82.8, bounds: bounds, scale: 2) == rect(83, 8.5, 17.2, 12.7))
        #expect(TextFieldLayout.sideRect(size: CGSize(width: 20.3, height: 11.3), minX: 0, bounds: bounds, scale: 2) == rect(0, 9.5, 20.3, 11.3))
        #expect(TextFieldLayout.sideRect(size: .zero, minX: 100.25, bounds: rect(0, 0, 100.25, 30.2), scale: 2) == rect(100.5, 15, 0, 0))
    }

    @Test func aFieldWithoutTextHasALeastHeight() {
        for (line, space, expected) in [(11.0, 2.918, CGSize(width: 3, height: 21.5)), (20, 4.03, CGSize(width: 5, height: 21.5)), (27, 4, CGSize(width: 4, height: 27)), (40.04, 7.35, CGSize(width: 8, height: 41))] {
            #expect(TextFieldLayout.size(of: .init(textWidth: nil, line: line, space: space), border: .none, scale: 2) == expected)
        }
        #expect(TextFieldLayout.size(of: .init(textWidth: nil, line: 11, space: 2.918, isSecure: true), border: .none, scale: 2) == CGSize(width: 3, height: 11))
        // The higher of the placeholder's line and the field's counts, and the placeholder's width up to a pixel.
        #expect(TextFieldLayout.size(of: .init(textWidth: nil, line: 11, placeholder: (12.17, 11), space: 2.918), border: .none, scale: 2) == CGSize(width: 12.5, height: 21.5))
        #expect(TextFieldLayout.size(of: .init(textWidth: nil, line: 11, placeholder: (12.17, 36), space: 2.918), border: .none, scale: 2) == CGSize(width: 12.5, height: 36))
    }

    @Test func aFieldWithTextIsAPointAndAHalfHigherThanItsLine() {
        func size(plain: Bool = true, secure: Bool = false, shrunk: Bool = false, _ border: TextFieldLayout.Border = .none) -> CGSize {
            TextFieldLayout.size(of: .init(textWidth: 14.186, isPlain: plain, line: 11, space: 2.918, isSecure: secure, isShrunk: shrunk), border: border, scale: 2)
        }
        #expect(size() == CGSize(width: 15, height: 12.5))
        #expect(size(plain: false) == CGSize(width: 14.5, height: 12.5))
        #expect(size(secure: true) == CGSize(width: 15, height: 11))
        #expect(size(shrunk: true) == CGSize(width: 15, height: 11))
        #expect(size(.line) == CGSize(width: 23, height: 20.5))
        #expect(size(.bezel) == CGSize(width: 43, height: 22.5))
        #expect(size(.rounded) == CGSize(width: 43, height: 34))
    }

    @Test func onlyTextThatShowsKeepsAFractionOfItsLine() {
        func height(secure: Bool, shrunk: Bool = false) -> Double {
            TextFieldLayout.size(of: .init(textWidth: 40.46, line: 40.043, space: 7.35, isSecure: secure, isShrunk: shrunk), border: .none, scale: 2).height
        }
        #expect(height(secure: false) == 42 && height(secure: true) == 41 && height(secure: false, shrunk: true) == 41)
        #expect(TextFieldLayout.size(of: .init(textWidth: nil, line: 20, placeholder: (40.46, 40.043), space: 5), border: .none, scale: 2) == CGSize(width: 40.5, height: 41))
    }

    @Test func textOfSeveralFontsIsMeasuredInTheFirst() {
        func size(_ runs: [(Int, Double)], field: Double, isDefault: Bool) -> Double {
            TextFieldLayout.uniformSize(runs: runs.map { (length: $0.0, size: $0.1) }, fieldSize: field, isDefaultFont: isDefault)
        }
        #expect(size([(1, 10), (3, 30)], field: 17, isDefault: true) == 25)
        #expect(size([(3, 10), (1, 30)], field: 17, isDefault: true) == 15)
        #expect(size([(3, 10), (1, 30)], field: 12, isDefault: false) == 12)
        #expect(size([], field: 17, isDefault: true) == 17)
        func content(_ uniform: (width: Double, line: Double)?) -> CGSize {
            TextFieldLayout.size(of: .init(textWidth: 28.887, isPlain: false, line: 36, uniform: uniform, space: 2.5), border: .none, scale: 2)
        }
        #expect(content(nil) == CGSize(width: 29, height: 37.5))
        #expect(content((width: 12.999, line: 11)) == CGSize(width: 13, height: 37.5))
        #expect(content((width: 57.773, line: 48)) == CGSize(width: 58, height: 48))
    }

    @Test func viewsAtTheSidesAddToTheWidth() {
        func width(_ leading: Double?, _ trailing: Double?, clear: Bool = false, inset: Double = 0) -> Double {
            TextFieldLayout.sideWidth(leading: leading, trailing: trailing, showsClearButton: clear, trailingInset: inset, scale: 2)
        }
        #expect(width(nil, nil) == 0)
        #expect(width(10.3, nil) == 10 && width(10.8, nil) == 10.5)
        #expect(width(nil, 10.3) == 10.5)
        #expect(width(nil, 50, inset: 2) == 48 && width(nil, 50, inset: 7) == 43 && width(nil, 7, inset: 7) == 0 && width(nil, 5, inset: 7) == 0)
        #expect(width(nil, nil, clear: true, inset: 7) == 27)
        #expect(width(nil, 10, clear: true) == 10)
    }

    @Test func aFieldKeepsSomeLineBreaks() {
        func lines(_ text: String) -> [Range<Int>] { TextFieldLayout.lines(of: Array(text.utf16)) }
        #expect(lines("") == [0..<0])
        #expect(lines("ab\u{0B}c\td") == [0..<6])
        #expect(lines("ab\u{2028}cd\u{2029}e\u{85}f\u{0C}g") == [0..<2, 3..<5, 6..<7, 8..<9, 10..<11])
        #expect(lines("\u{2028}ab\u{2028}") == [0..<0, 1..<3, 4..<4])
    }

    /// Of `intrinsicContentSize` on Mac Catalyst 27.0, for lines of Menlo and the system font.
    @Test func severalLinesAskForTheirHeight() {
        for (line, lines, height) in [(16.0, 1, 17.5), (16, 2, 32), (16, 3, 48), (11, 2, 22), (33, 2, 66), (20, 2, 40)] {
            #expect(TextFieldLayout.size(of: .init(textWidth: 16.86, line: line, space: 8.43, lines: lines), border: .none, scale: 2) == CGSize(width: 17, height: height), "\(lines) of \(line)")
        }
        // Also where they are secure, and all the discs stand on one.
        for (line, lines, height) in [(16.0, 1, 16.0), (16, 2, 32), (16, 3, 48)] {
            #expect(TextFieldLayout.size(of: .init(textWidth: 16.86, line: line, space: 8.43, isSecure: true, lines: lines), border: .none, scale: 2) == CGSize(width: 17, height: height), "\(lines) secure of \(line)")
        }
    }
}

@Suite struct CaretGeometryTests {
    @Test func aCaretStartsAPointAboveItsLine() {
        for (lineHeight, height) in [(20.0, 21.5), (14, 15.5), (10.3496, 12), (18, 19.5), (22, 23.5)] {
            #expect(CaretGeometry.rect(x: 5, lineTop: 8, lineHeight: lineHeight, scale: 2) == rect(5, 7, 1, height))
        }
        #expect(CaretGeometry.rect(x: 9.2, lineTop: 3.3, lineHeight: 20, scale: 2) == rect(9, 2.5, 1, 21.5))
        #expect(CaretGeometry.rect(x: 5, lineTop: 0, lineHeight: 20, scale: 2) == rect(5, -1, 1, 21.5))
    }

    @Test func anEmptyLinesCaretFollowsTheAlignment() {
        func places(_ width: Double) -> [Double] { [.leading, .center, .trailing].map { CaretGeometry.emptyLineX(width: width, padding: 5, alignment: $0) } }
        #expect(places(200) == [5, 100, 195])
        #expect(places(20) == [5, 10, 15])
        #expect(places(6) == [1, 3, 5])
        #expect(CaretGeometry.emptyLineX(width: 20, padding: 12, alignment: .center) == 10)
        #expect(CaretGeometry.emptyLineX(width: 200, padding: 5, indent: 20, alignment: .leading) == 25)
    }
}
