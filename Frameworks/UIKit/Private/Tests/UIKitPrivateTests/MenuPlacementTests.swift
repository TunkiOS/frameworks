import Foundation
import Testing
@testable import UIKitPrivate

@Suite struct MenuPlacementTests {
    private let bounds = CGRect(x: 0, y: 0, width: 300, height: 400)

    @Test func aMenuGoesUnderOrOver() {
        let under = MenuPlacement.beside(CGRect(x: 20, y: 40, width: 60, height: 30), size: CGSize(width: 200, height: 100), in: bounds)
        #expect(under == MenuPlacement(frame: CGRect(x: 20, y: 78, width: 200, height: 100), isAbove: false))
        let over = MenuPlacement.beside(CGRect(x: 220, y: 340, width: 60, height: 30), size: CGSize(width: 200, height: 100), in: bounds)
        #expect(over == MenuPlacement(frame: CGRect(x: 80, y: 232, width: 200, height: 100), isAbove: true))
    }

    @Test func aTallMenuIsCutToTheLargerRoom() {
        let low = MenuPlacement.beside(CGRect(x: 0, y: 300, width: 10, height: 10), size: CGSize(width: 200, height: 900), in: bounds)
        #expect(low.isAbove && low.frame == CGRect(x: 0, y: 0, width: 200, height: 292))
        let high = MenuPlacement.beside(CGRect(x: 290, y: 50, width: 10, height: 10), size: CGSize(width: 200, height: 900), in: bounds)
        #expect(!high.isAbove && high.frame == CGRect(x: 100, y: 68, width: 200, height: 332))
    }

    @Test func aMenuCoversWhatLeavesItNoRoom() {
        let covering = MenuPlacement.beside(bounds, size: CGSize(width: 200, height: 100), in: bounds)
        #expect(covering == MenuPlacement(frame: CGRect(x: 0, y: 150, width: 200, height: 100), isAbove: false))
        let short = MenuPlacement.beside(CGRect(x: 0, y: 10, width: 10, height: 350), size: CGSize(width: 200, height: 30), in: bounds)
        #expect(short.frame == CGRect(x: 0, y: 368, width: 200, height: 30))
    }

    @Test func aPreviewStaysWhereTheMenuFits() {
        let preview = CGRect(x: 50, y: 50, width: 100, height: 100), menu = CGSize(width: 200, height: 100)
        let placed = MenuPlacement.withPreview(preview, menu: menu, in: bounds)
        #expect(placed.preview == preview && placed.menu.frame == CGRect(x: 50, y: 158, width: 200, height: 100))
        let low = MenuPlacement.withPreview(preview.offsetBy(dx: 0, dy: 240), menu: menu, in: bounds)
        #expect(low.preview.minY == 290 && low.menu.isAbove && low.menu.frame.maxY == 282)
    }

    @Test func aPreviewMovesAndShrinksToMakeRoom() {
        let menu = CGSize(width: 200, height: 192)
        let moved = MenuPlacement.withPreview(CGRect(x: 50, y: 150, width: 100, height: 100), menu: menu, in: bounds)
        #expect(moved.preview == CGRect(x: 50, y: 100, width: 100, height: 100) && moved.menu.frame.maxY == 400)
        let small = MenuPlacement.withPreview(CGRect(x: 0, y: 0, width: 300, height: 400), menu: menu, in: bounds)
        #expect(small.preview == CGRect(x: 75, y: 0, width: 150, height: 200) && small.menu.frame.minY == 208)
        let none = MenuPlacement.withPreview(CGRect(x: -20, y: 380, width: 100, height: 100), menu: .zero, in: bounds)
        #expect(none.preview == CGRect(x: 0, y: 300, width: 100, height: 100) && none.menu.frame.height == 0)
    }

    @Test func aMenuCoversAPreviewThatStaysTooTall() {
        let menu = CGSize(width: 200, height: 100)
        // At 0.4 of its size it is 1000 points tall, so that the menu goes around the middle of what is seen of it.
        let covered = MenuPlacement.withPreview(CGRect(x: 0, y: 0, width: 300, height: 2500), menu: menu, in: bounds)
        #expect(covered.preview == CGRect(x: 90, y: 0, width: 120, height: 1000))
        #expect(covered.menu == MenuPlacement(frame: CGRect(x: 90, y: 150, width: 200, height: 100), isAbove: false))
        // 360 points tall it leaves 32, too little for the menu.
        let sliver = MenuPlacement.withPreview(CGRect(x: 0, y: 0, width: 300, height: 900), menu: menu, in: bounds)
        #expect(sliver.preview.height == 360 && sliver.menu.frame.height == 100 && bounds.contains(sliver.menu.frame))
        // 200 points tall it leaves more than a third to a menu that is cut.
        let cut = MenuPlacement.withPreview(CGRect(x: 0, y: 0, width: 300, height: 500), menu: CGSize(width: 200, height: 900), in: bounds)
        #expect(cut.preview.height == 200 && cut.menu.frame.minY == 208 && cut.menu.frame.height == 192)
    }
}
