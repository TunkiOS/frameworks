import Testing
import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif
@testable import UIKitPrivate

/// Frames measured on Mac Catalyst 27 for list content views 320 points wide.
struct ListContentLayoutTests {
    let cellMargins: (top: CGFloat, leading: CGFloat, bottom: CGFloat, trailing: CGFloat) = (15, 16, 15, 8)
    let title = CGSize(width: 34.5, height: 20.5)
    let detail = CGSize(width: 41, height: 19)

    func measure(_ text: CGSize?, _ secondary: CGSize?) -> (Bool, CGFloat) -> CGSize? {
        { isSecondary, _ in isSecondary ? secondary : text }
    }

    @Test func textAloneSitsInTheMargins() {
        let frames = ListContentLayout.frames(.init(margins: cellMargins), in: CGRect(x: 0, y: 0, width: 320, height: 50.5),
                                              measure: measure(title, nil))
        #expect(frames.text == CGRect(x: 16, y: 15, width: 34.5, height: 20.5))
        #expect(frames.fittingSize == CGSize(width: 58.5, height: 50.5))
    }

    @Test func secondaryTextGoesBelow() {
        let frames = ListContentLayout.frames(.init(margins: cellMargins), in: CGRect(x: 0, y: 0, width: 320, height: 73.5),
                                              measure: measure(title, detail))
        #expect(frames.secondaryText == CGRect(x: 16, y: 39.5, width: 41, height: 19))
        #expect(frames.fittingSize.height == 73.5)
        let subtitle = ListContentLayout.frames(.init(margins: cellMargins, verticalPadding: 0),
                                                in: CGRect(x: 0, y: 0, width: 320, height: 69.5), measure: measure(title, detail))
        #expect(subtitle.secondaryText?.minY == 35.5)
    }

    @Test func theImageComesFirst() {
        let content = ListContentLayout.Content(margins: cellMargins, imageSize: CGSize(width: 20, height: 20))
        let frames = ListContentLayout.frames(content, in: CGRect(x: 0, y: 0, width: 320, height: 73.5), measure: measure(title, detail))
        #expect(frames.image == CGRect(x: 16, y: 27, width: 20, height: 20))
        #expect(frames.text?.minX == 52 && frames.secondaryText?.minX == 52)
    }

    @Test func valueTextEndsAtTheTrailingMargin() {
        let content = ListContentLayout.Content(margins: cellMargins, prefersSideBySide: true)
        let frames = ListContentLayout.frames(content, in: CGRect(x: 0, y: 0, width: 320, height: 50.5),
                                              measure: measure(title, CGSize(width: 45.5, height: 20.5)))
        #expect(frames.secondaryText == CGRect(x: 266.5, y: 15, width: 45.5, height: 20.5))
        #expect(frames.fittingSize.height == 50.5)
    }

    @Test func contentIsCentredInATallView() {
        let frames = ListContentLayout.frames(.init(margins: cellMargins), in: CGRect(x: 0, y: 0, width: 320, height: 100),
                                              measure: measure(CGSize(width: 9.5, height: 20.5), nil))
        #expect(frames.text?.minY == 40)
    }

    @Test func nothingShownTakesTheMargins() {
        let frames = ListContentLayout.frames(.init(margins: cellMargins), in: CGRect(x: 0, y: 0, width: 320, height: 44),
                                              measure: measure(nil, nil))
        #expect(frames.text == nil && frames.secondaryText == nil && frames.fittingSize == CGSize(width: 24, height: 30))
    }
}
