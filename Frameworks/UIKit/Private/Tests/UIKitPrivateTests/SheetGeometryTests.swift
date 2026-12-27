import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Testing
@testable import UIKitPrivate

// Where sheets and popovers go. The frames of sheets were read on Mac Catalyst 27.0, in a window 1330 by 997 points and in
// a compact one 390 by 760, both with a safe area of 41 at the top.

@Test func sheetPlaces() {
    let wide = SheetGeometry(container: CGSize(width: 1330, height: 997), top: 41, bottom: 0)
    #expect(wide.largest == CGRect(x: 355, y: 148.5, width: 620, height: 700))
    #expect(wide.frame(height: wide.maximumHeight * SheetGeometry.medium) == CGRect(x: 355, y: 456.5, width: 620, height: 392))
    #expect(wide.frame(height: 200).minY == 648.5 && wide.maximumHeight == 700)
    var page = wide
    page.isPage = true
    #expect(page.largest == CGRect(x: 185, y: 41, width: 960, height: 915))
    var huge = wide
    huge.preferred = CGSize(width: 3000, height: 2000)
    #expect(huge.largest == CGRect(x: 25, y: 41, width: 1280, height: 915))
    var several = wide
    several.hasSeveralHeights = true
    #expect(several.largest == CGRect(x: 355, y: 41, width: 620, height: 956))
    #expect(several.frame(height: several.maximumHeight * SheetGeometry.medium) == CGRect(x: 355, y: 461.5, width: 620, height: 535.5))

    let narrow = SheetGeometry(container: CGSize(width: 390, height: 760), top: 41, bottom: 0, preferred: CGSize(width: 300, height: 200), compactWidth: true)
    #expect(narrow.largest == CGRect(x: 0, y: 41, width: 390, height: 719))
    #expect(narrow.frame(height: narrow.maximumHeight * SheetGeometry.medium) == CGRect(x: 0, y: 357.5, width: 390, height: 402.5))
    #expect(narrow.maximumHeight == 719 && narrow.frame(height: 200).minY == 560)
}

@Test func sheetsInACompactHeight() {
    var low = SheetGeometry(container: CGSize(width: 800, height: 390), top: 0, bottom: 20, preferred: CGSize(width: 300, height: 100), compactHeight: true)
    #expect(low.coversAll && low.frame(height: 100) == CGRect(x: 0, y: 0, width: 800, height: 390))
    low.attachedInCompactHeight = true
    #expect(low.largest.width == 800 && low.maximumHeight == 370)
    low.widthFollows = true
    #expect(low.frame(height: 100) == CGRect(x: 250, y: 290, width: 300, height: 100))
}

@Test func sheetSides() {
    let several = SheetGeometry(container: CGSize(width: 1000, height: 800), top: 0, bottom: 0, hasSeveralHeights: true)
    #expect(several.frame(height: 300, side: .leading).minX == 25 && several.frame(height: 300, side: .trailing).maxX == 975)
    #expect(several.frame(height: 300, side: .leading, rightToLeft: true).maxX == 975)
}

@Test func sheetsComeToRest() {
    #expect(SheetGeometry.resting(at: 420, speed: 0, among: [400, 800]) == 0)
    #expect(SheetGeometry.resting(at: 420, speed: -2000, among: [400, 800]) == 1)
    #expect(SheetGeometry.resting(at: 380, speed: 3000, among: [400, 800]) == nil)
    #expect(SheetGeometry.resting(at: 150, speed: 0, among: [400, 800]) == nil)
}

@Test func popoverPlaces() {
    let bounds = CGRect(x: 10, y: 10, width: 380, height: 580), size = CGSize(width: 200, height: 150), source = CGRect(x: 180, y: 100, width: 40, height: 30)
    let below = PopoverPlacement.beside(source, size: size, permitted: 15, in: bounds)
    #expect(below == PopoverPlacement(frame: CGRect(x: 100, y: 143, width: 200, height: 150), arrow: .up, tip: CGPoint(x: 200, y: 130)))
    let low = PopoverPlacement.beside(source.offsetBy(dx: 0, dy: 400), size: size, permitted: 15, in: bounds)
    #expect(low.arrow == .down && low.frame.maxY == 487)
    let side = PopoverPlacement.beside(CGRect(x: 20, y: 300, width: 40, height: 30), size: size, permitted: 4, in: bounds)
    #expect(side.arrow == .left && side.frame.minX == 73 && side.tip == CGPoint(x: 60, y: 315))
    let corner = PopoverPlacement.beside(CGRect(x: 10, y: 20, width: 10, height: 10), size: size, permitted: 1, in: bounds)
    #expect(corner.frame.minX == 10 && corner.tip.x == 36, "the arrow keeps off the corner")
    let tall = PopoverPlacement.beside(source, size: CGSize(width: 200, height: 2000), permitted: 3, in: bounds)
    #expect(tall.arrow == .up && tall.frame.maxY == 590)
    let over = PopoverPlacement.beside(source, size: CGSize(width: 200, height: 2000), permitted: 3, in: bounds, overlaps: true)
    #expect(over.arrow == nil && over.frame == CGRect(x: 100, y: 10, width: 200, height: 580))
}
