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
}
