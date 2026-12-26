import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Testing
@testable import UIKitPrivate

// Where a tab bar's prominent item, its shrunken item and a bottom accessory go, and the parts of an item. The numbers
// not named as this implementation's were read on Mac Catalyst 27.0.

@Test func prominentItemIsAtTheEnd() {
    let frames = TabBarLayout.frames(count: 3, prominent: 0, width: 390, height: 64)
    #expect(frames[0] == CGRect(x: 308, y: 10, width: 44, height: 44))
    #expect(frames[1].minX == 38 && frames[1].maxX == frames[2].minX && frames[2].maxX == 308)
    #expect(TabBarLayout.frames(count: 3, prominent: 3, width: 390, height: 64).isEmpty)
}

@Test func compactIdentifiersChooseTheTabs() {
    let tabs = ["a", "b", "c"]
    #expect(TabBarLayout.compactTabs(tabs, named: nil) == [0, 1, 2])
    #expect(TabBarLayout.compactTabs(tabs, named: []) == [0, 1, 2])
    #expect(TabBarLayout.compactTabs(tabs, named: ["c", "x", "a"]) == [2, 0])
    #expect(TabBarLayout.compactTabs(tabs, named: ["x"]).isEmpty)
}

@Test func minimizedBar() {
    let frames = TabBarLayout.minimizedFrames(count: 4, selected: 2, prominent: 3, width: 390, height: 64)
    #expect(frames[0].isEmpty && frames[1].isEmpty)
    #expect(frames[2] == CGRect(x: 10, y: 8, width: 48, height: 48) && frames[3] == CGRect(x: 332, y: 8, width: 48, height: 48))
    #expect(TabBarLayout.index(at: 30, in: frames) == 2 && TabBarLayout.index(at: 0, in: frames) == nil)
    let prominentSelected = TabBarLayout.minimizedFrames(count: 3, selected: 0, prominent: 0, width: 390, height: 64)
    #expect(prominentSelected[1].minX == 10 && prominentSelected[2].isEmpty)
}

@Test func accessoryPlaces() {
    let compact = TabAccessoryLayout(minX: 0, width: 390, bottom: 800, bar: 64, compact: true)
    #expect(compact.accessory(fitting: nil) == CGRect(x: 38, y: 680, width: 314, height: 48))
    #expect(compact.covered(accessory: compact.accessory(fitting: nil)) == 120 && compact.covered(accessory: nil) == 64)
    #expect(compact.inlineAccessory(prominent: false) == CGRect(x: 66, y: 744, width: 314, height: 48))
    #expect(compact.inlineAccessory(prominent: true).maxX == 324)
    let hidden = TabAccessoryLayout(minX: 0, width: 390, bottom: 800, bar: 0, compact: true)
    #expect(hidden.accessory(fitting: nil) == CGRect(x: 10, y: 742, width: 370, height: 48))
    let regular = TabAccessoryLayout(minX: 200, width: 800, bottom: 700, bar: 0, compact: false)
    #expect(regular.offered == CGSize(width: 780, height: 64))
    #expect(regular.accessory(fitting: CGSize(width: 300, height: 10)) == CGRect(x: 450, y: 642, width: 300, height: 48))
    #expect(regular.accessory(fitting: CGSize(width: 10, height: 100)).size == CGSize(width: 48, height: 64))
    #expect(regular.accessory(fitting: nil).size == CGSize(width: 780, height: 64))
}

@Test func minimizingFollowsTheFinger() {
    #expect(TabBarMinimizing.onScrollDown.isMinimized(moved: -20, minimized: false))
    #expect(!TabBarMinimizing.onScrollDown.isMinimized(moved: 20, minimized: true))
    #expect(TabBarMinimizing.onScrollDown.isMinimized(moved: 5, minimized: true), "a small move changes nothing")
    #expect(TabBarMinimizing.onScrollUp.isMinimized(moved: 20, minimized: false))
    #expect(!TabBarMinimizing.never.isMinimized(moved: -20, minimized: true) && !TabBarMinimizing.automatic.isMinimized(moved: -20, minimized: false))
}

@Test func partsOfABarItem() {
    let frame = CGRect(x: 100, y: 0, width: 100, height: 64)
    let both = BarItemPlacement.tab(frame: frame, image: CGSize(width: 20, height: 20), title: CGSize(width: 40, height: 12))
    #expect(both.title == CGRect(x: 130, y: 44, width: 40, height: 12) && both.image == CGRect(x: 140, y: 20, width: 20, height: 20))
    #expect(BarItemPlacement.tab(frame: frame, image: CGSize(width: 20, height: 20), title: nil).image?.midY == 32)
    let content = CGRect(x: 140, y: 20, width: 20, height: 20)
    #expect(BarItemPlacement.badge(on: content, text: CGSize(width: 6, height: 14), rightToLeft: false) == CGRect(x: 152, y: 14, width: 18, height: 18))
    #expect(BarItemPlacement.badge(on: content, text: CGSize(width: 30, height: 14), rightToLeft: true) == CGRect(x: 108, y: 14, width: 40, height: 18))
    #expect(BarItemPlacement.badge(on: content, text: nil, rightToLeft: false).size == CGSize(width: 8, height: 8))
}
