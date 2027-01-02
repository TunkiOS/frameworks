import Testing
import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif
@testable import UIKitPrivate

/// Frames measured on Mac Catalyst 27 for cells 320 by 44 points with 8-point margins.
struct CellLabelLayoutTests {
    let bounds = CGRect(x: 0, y: 0, width: 320, height: 44)
    let title = CGSize(width: 34.5, height: 20.5)

    @Test func defaultFillsTheWidth() {
        let plain = CellLabelLayout.frames(style: .default, in: bounds, leadingMargin: 8, trailingMargin: 8, imageSize: nil,
                                           titleSize: title, detailSize: nil)
        #expect(plain.title == CGRect(x: 8, y: 0, width: 304, height: 44) && plain.image == nil)
        let imaged = CellLabelLayout.frames(style: .default, in: bounds, leadingMargin: 8, trailingMargin: 8,
                                            imageSize: CGSize(width: 20, height: 20), titleSize: title, detailSize: nil)
        #expect(imaged.image == CGRect(x: 8, y: 12, width: 20, height: 20))
        #expect(imaged.title == CGRect(x: 43, y: 0, width: 269, height: 44))
    }

    @Test func value1EndsTheDetailAtTheMargin() {
        let frames = CellLabelLayout.frames(style: .value1, in: bounds, leadingMargin: 8, trailingMargin: 8, imageSize: nil,
                                            titleSize: title, detailSize: CGSize(width: 45.5, height: 20.5))
        #expect(frames.title == CGRect(x: 8, y: 12, width: 34.5, height: 20.5))
        #expect(frames.detail == CGRect(x: 266.5, y: 12, width: 45.5, height: 20.5))
    }

    @Test func value1FitsTheTitleFirst() {
        let frames = CellLabelLayout.frames(style: .value1, in: bounds, leadingMargin: 8, trailingMargin: 8, imageSize: nil,
                                            titleSize: CGSize(width: 400, height: 20.5), detailSize: CGSize(width: 80, height: 20.5))
        #expect(frames.title.width == 304 && frames.detail == CGRect(x: 312, y: 12, width: 0, height: 20.5))
    }

    @Test func value2UsesATitleColumn() {
        let frames = CellLabelLayout.frames(style: .value2, in: CGRect(x: 0, y: 0, width: 400, height: 60), leadingMargin: 8,
                                            trailingMargin: 8, imageSize: CGSize(width: 20, height: 20),
                                            titleSize: CGSize(width: 8, height: 16), detailSize: CGSize(width: 10, height: 16))
        #expect(frames.image == nil)
        #expect(frames.title == CGRect(x: 8, y: 22, width: 91, height: 16))
        #expect(frames.detail == CGRect(x: 105, y: 22, width: 10, height: 16))
    }

    @Test func subtitleStacksTheLabels() {
        let frames = CellLabelLayout.frames(style: .subtitle, in: bounds, leadingMargin: 8, trailingMargin: 8, imageSize: nil,
                                            titleSize: title, detailSize: CGSize(width: 41, height: 19))
        #expect(frames.title == CGRect(x: 8, y: 3, width: 34.5, height: 20.5))
        #expect(frames.detail == CGRect(x: 8, y: 23.5, width: 41, height: 19))
        let alone = CellLabelLayout.frames(style: .subtitle, in: bounds, leadingMargin: 8, trailingMargin: 8, imageSize: nil,
                                           titleSize: title, detailSize: nil)
        #expect(alone.title == CGRect(x: 8, y: 12, width: 34.5, height: 20.5) && alone.detail == nil)
    }

    /// The gap between a title and its subtitle, measured on Mac Catalyst 27.0 in steps of a quarter of a point.
    @Test func theGapOverASubtitleGrowsWithItsTitle() {
        for (size, values) in [(8, [(25, 0), (25.25, 0.5), (26.25, 1.5), (150, 1.5)]), (12, [(38.5, 0), (38.75, 1), (39.75, 2)]), (17, [(54.5, 0), (54.75, 1), (55.75, 2), (56.75, 3), (63, 3)]),
                               (19, [(60.25, 0), (60.5, 0.5), (63.5, 3.5)]), (40, [(128.25, 0), (128.5, 1), (134.5, 7), (150, 7)])] as [(CGFloat, [(CGFloat, CGFloat)])] {
            for (height, gap) in values { #expect(CellLabelLayout.subtitleGap(pointSize: size, height: height) == gap, "\(size) points, \(height) high") }
        }
        let frames = CellLabelLayout.frames(style: .subtitle, in: CGRect(x: 0, y: 0, width: 320, height: 63), leadingMargin: 16, trailingMargin: 16,
                                            imageSize: nil, titleSize: title, detailSize: CGSize(width: 11, height: 19))
        #expect(frames.title.minY == 9 && frames.detail?.minY == 32.5)
    }

    /// Images beside titles, measured on Mac Catalyst 27.0.
    @Test func imagesFitTheRow() {
        #expect(CellLabelLayout.fittedImage(CGSize(width: 60, height: 60), height: 44) == CGSize(width: 44, height: 44))
        #expect(CellLabelLayout.fittedImage(CGSize(width: 150, height: 100), height: 63) == CGSize(width: 95, height: 63))
        #expect(CellLabelLayout.fittedImage(CGSize(width: 30, height: 30), height: 44) == CGSize(width: 30, height: 30))
        let indented = CellLabelLayout.frames(style: .default, in: bounds, leadingMargin: 16, trailingMargin: 16, imageSize: CGSize(width: 30, height: 30),
                                              titleSize: title, detailSize: nil, indentation: 20)
        #expect(indented.image == CGRect(x: 16, y: 7, width: 30, height: 30) && indented.title == CGRect(x: 81, y: 0, width: 223, height: 44))
        let pushed = CellLabelLayout.frames(style: .default, in: bounds, leadingMargin: 16, trailingMargin: 16, imageSize: CGSize(width: 30, height: 30),
                                            titleSize: title, detailSize: nil, textStart: 80)
        #expect(pushed.image?.minX == 16 && pushed.title.minX == 80)
    }

    @Test func fittingHeights() {
        func height(_ style: CellLabelLayout.Style, title: CGFloat = 20.5, detail: CGFloat? = nil, image: CGFloat? = nil, lines: Int = 1, spacing: CGFloat = 22) -> CGFloat {
            CellLabelLayout.fittingHeight(style: style, imageHeight: image, titleLines: lines, titleHeight: title, detailHeight: detail, lineSpacing: spacing)
        }
        // With a separator below them these are the 44, 63 and 85 point rows the system's tables show.
        #expect(height(.default) == 43 && height(.default, title: 0) == 43 && height(.default, lines: 0) == 43 && height(.default, title: 0, lines: 0) == 40)
        #expect(height(.subtitle, detail: 19) == 62 && height(.subtitle, detail: 19, lines: 0) == 62 && height(.value1, detail: 19) == 43)
        #expect(height(.default, title: 61.5, lines: 0) == 84)
        #expect(height(.subtitle, title: 0, detail: 19) == 41 && height(.subtitle, title: 0) == 40 && height(.subtitle) == 43)
        #expect(height(.default, image: 60) == 43 && height(.default, image: 60, lines: 0) == 82 && height(.default, image: 60.5, lines: 0) == 83)
        #expect(height(.subtitle, detail: 19, image: 100) == 62 && height(.subtitle, detail: 19, image: 100, lines: 0) == 122)
        // Other fonts: the title's height, the distance of its lines, and the height with one line and with any number.
        for (title, spacing, one, any, empty) in [(40.5, 41, 81, 82, 41), (26, 28, 55, 54, 40), (19, 21, 41, 40, 40), (16, 18, 40, 40, 40), (28.5, 31.06, 62, 60, 40),
                                                  (20, 20, 40, 40, 40), (24, 23, 45, 47, 40), (36, 30, 59, 66, 40)] as [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)] {
            #expect(height(.default, title: title, spacing: spacing) == one && height(.default, title: title, lines: 0, spacing: spacing) == any
                    && height(.default, title: 0, lines: 0, spacing: spacing) == empty, "\(title), \(spacing)")
        }
        #expect(height(.subtitle, title: 40.5, detail: 19, spacing: 41) == 101 && height(.subtitle, title: 36, detail: 19, spacing: 30) == 85)
        #expect(CellLabelLayout.titleWidth(style: .default, width: 320, leadingMargin: 16, trailingMargin: 8, imageWidth: nil) == 296)
        #expect(CellLabelLayout.titleWidth(style: .default, width: 20, leadingMargin: 16, trailingMargin: 8, imageWidth: 5) == 0)
    }
}

@Suite struct CellTextPlaceTests {
    func titles(_ style: CellLabelLayout.Style = .default, image: CGFloat? = nil, textStart: CGFloat?, indentation: CGFloat, leading: CGFloat = 16) -> CGFloat {
        CellLabelLayout.frames(style: style, in: CGRect(x: 0, y: 0, width: 360, height: 44), leadingMargin: leading, trailingMargin: 16,
                               imageSize: image.map { CGSize(width: $0, height: $0) }, titleSize: CGSize(width: 40, height: 20), detailSize: nil,
                               textStart: textStart, indentation: indentation).title.minX
    }

    @Test func indentationCountsFromTheSeparator() {
        #expect([0, 10, 40].map { titles(textStart: 16, indentation: $0) } == [16, 26, 56])
        #expect([0, 10, 40].map { titles(textStart: 0, indentation: $0) } == [16, 16, 40])
        #expect([0, 10, 40].map { titles(textStart: 5, indentation: $0, leading: 40) } == [40, 40, 45])
        #expect([0, 20, 80].map { titles(image: 30, textStart: nil, indentation: $0) } == [61, 81, 141])
        #expect([0, 20, 80].map { titles(image: 30, textStart: 30, indentation: $0) } == [61, 61, 110])
        // The content of a row in editing begins 40 points in.
        #expect([0, 20, 80].map { titles(textStart: 16 - 40, indentation: $0) } == [16, 16, 56])
        #expect(CellLabelLayout.titleWidth(style: .default, width: 360, leadingMargin: 16, trailingMargin: 16, imageWidth: nil, textStart: 0, indentation: 40) == 304)
    }

    /// Helvetica's baseline is at 0.77 of its size.
    @Test(arguments: [(17, 20, 11, 13, 41, 11, 16), (11, 13, 17, 20, 41, 16, 11), (24, 29, 17, 20, 48, 10, 15), (17, 20, 24, 29, 41, 11, 6),
                      (11, 13, 30, 36, 41, 18, 3), (30, 36, 11, 13, 60, 12, 27)] as [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)])
    func twoTextsAreOnALine(_ title: CGFloat, _ titleHeight: CGFloat, _ detail: CGFloat, _ detailHeight: CGFloat, _ height: CGFloat, _ titleTop: CGFloat, _ detailTop: CGFloat) {
        for style in [CellLabelLayout.Style.value1, .value2] {
            let frames = CellLabelLayout.frames(style: style, in: CGRect(x: 0, y: 0, width: 400, height: height), leadingMargin: 16, trailingMargin: 16, imageSize: nil,
                                                titleSize: CGSize(width: 40, height: titleHeight), detailSize: CGSize(width: 20, height: detailHeight),
                                                baselines: (title * 0.77, detail * 0.77))
            #expect(frames.title.minY == titleTop && frames.detail?.minY == detailTop)
        }
    }
}
