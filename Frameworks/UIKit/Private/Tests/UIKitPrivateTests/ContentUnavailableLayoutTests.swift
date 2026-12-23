import Testing
import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif
@testable import UIKitPrivate

/// Frames measured on Mac Catalyst 27 for content-unavailable views 320 by 480 points.
struct ContentUnavailableLayoutTests {
    let margins: (top: CGFloat, leading: CGFloat, bottom: CGFloat, trailing: CGFloat) = (16, 32, 16, 32)
    let bounds = CGRect(x: 0, y: 0, width: 320, height: 480)

    func padding(image: CGFloat = 15) -> ContentUnavailableLayout.Padding {
        .init(imageToText: image, textToSecondaryText: 3, textToButton: 20, buttonToSecondaryButton: 15)
    }

    @Test func loadingStacksTheIndicatorOverTheText() {
        let placed = ContentUnavailableLayout.place([.image: CGSize(width: 32, height: 32), .text: CGSize(width: 69, height: 19)],
                                                    padding: padding(image: 8), margins: margins, centered: true, in: bounds)
        #expect(placed.frames[.image] == CGRect(x: 144, y: 210.5, width: 32, height: 32))
        #expect(placed.frames[.text] == CGRect(x: 125.5, y: 250.5, width: 69, height: 19))
    }

    @Test func naturalAlignmentStartsAtTheLeadingMargin() {
        let placed = ContentUnavailableLayout.place([.text: CGSize(width: 41, height: 26), .secondaryText: CGSize(width: 8, height: 19)],
                                                    padding: padding(), margins: margins, centered: false, in: bounds)
        #expect(placed.frames[.text] == CGRect(x: 32, y: 216, width: 41, height: 26))
        #expect(placed.frames[.secondaryText] == CGRect(x: 32, y: 245, width: 8, height: 19))
    }

    @Test func nothingShownFitsTheMargins() {
        let placed = ContentUnavailableLayout.place([:], padding: padding(), margins: margins, centered: true, in: bounds)
        #expect(placed.frames.isEmpty)
        #expect(placed.fittingSize == CGSize(width: 64, height: 32))
    }

    @Test func buttonsTakeTheirOwnPadding() {
        let placed = ContentUnavailableLayout.place([.text: CGSize(width: 10, height: 20), .button: CGSize(width: 40, height: 30),
                                                     .secondaryButton: CGSize(width: 50, height: 30)],
                                                    padding: padding(), margins: margins, centered: true, in: bounds)
        #expect(placed.frames[.button]!.minY - placed.frames[.text]!.maxY == 20)
        #expect(placed.frames[.secondaryButton]!.minY - placed.frames[.button]!.maxY == 15)
        #expect(placed.fittingSize == CGSize(width: 114, height: 147))
    }

    @Test func aTallStackStartsAtTheTopMargin() {
        let placed = ContentUnavailableLayout.place([.text: CGSize(width: 10, height: 600)], padding: padding(), margins: margins,
                                                    centered: true, in: bounds)
        #expect(placed.frames[.text]!.minY == 16)
    }
}
