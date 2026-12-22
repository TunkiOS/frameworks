import Testing
@testable import HIToolboxPrivate

/// Button, tab, menu and grow box geometry, as recorded from the system's
/// HIToolbox on macOS 27.0.1.
struct ThemeControlTests {

    private let bounds = ThemeRect(x: 10, y: 20, width: 100, height: 30)

    @Test func buttonKindsOutsideTheTableFail() {
        #expect(ThemeControls.button(31) == nil)
        for kind: UInt16 in 35...200 { #expect(ThemeControls.button(kind) == nil) }
        for kind: UInt16 in 0...34 where kind != 31 { #expect(ThemeControls.button(kind) != nil) }
    }

    @Test func pushButtonLeavesRoomForItsBezel() throws {
        let push = try #require(ThemeControls.button(0))
        let background = try #require(push.background).apply(to: bounds)
        let content = try #require(push.content).apply(to: bounds)
        #expect(background.width >= bounds.width)
        #expect(content.minX >= background.minX && content.maxX <= background.maxX)
    }

    @Test func growBoxSizes() {
        #expect(ThemeControls.growBox(kind: 0, direction: 0, size: 0) == .square(15))
        #expect(ThemeControls.growBox(kind: 0, direction: 1, size: 1) == .square(14))
        #expect(ThemeControls.growBox(kind: 0, direction: 2, size: 1) == .square(11))
        #expect(ThemeControls.growBox(kind: 1, direction: 0, size: 0) == .square(16))
        #expect(ThemeControls.growBox(kind: 1, direction: 1, size: 0) == .notFound)
        #expect(ThemeControls.growBox(kind: 1, direction: 0, size: 1) == .notFound)
        #expect(ThemeControls.growBox(kind: 2, direction: 0, size: 0) == .refused)
        #expect(ThemeControls.growBox(kind: 0, direction: 0, size: 2) == .refused)
    }

    @Test func tabPaneContentLosesTheTabSide() {
        #expect(ThemeControls.tabPaneContent(bounds, direction: 0) == ThemeRect(minX: 10, minY: 30, maxX: 110, maxY: 50))
        #expect(ThemeControls.tabPaneDraw(bounds) == ThemeRect(minX: 2, minY: 14, maxX: 119, maxY: 58))
        #expect(ThemeControls.tabDrawShape(bounds, direction: 0, position: 0, version: 0) == bounds.outset(3, 3))
    }

    @Test func menuBackgroundGrowsForMenusOnly() {
        #expect(ThemeControls.menuBackground(bounds, type: 0) == bounds.outset(0, 5))
        #expect(ThemeControls.menuBackground(bounds, type: 2) == bounds.outset(0, 5))
        #expect(ThemeControls.menuBackground(bounds, type: 3) == nil)
    }

    @Test func scrollBarTrackIsTheWholeBar() {
        #expect(ThemeControls.scrollBarTrack(bounds) == bounds)
    }
}

/// Window frame regions.
struct ThemeWindowTests {

    private let content = ThemeRect(x: 10, y: 20, width: 100, height: 30)
    private let titleBar = ThemeRect(x: 10, y: -2, width: 100, height: 22)
    private let growBox = ThemeRect(x: 95, y: 35, width: 15, height: 15)

    private func region(_ code: UInt16, type: UInt16 = 0, attributes: UInt32 = 0) -> ThemeWindows.Region {
        ThemeWindows.region(code, type: type, content: content, attributes: attributes)
    }

    @Test func windowRegionErrors() {
        #expect(region(39) == .invalidRegion)
        #expect(region(39, type: 99) == .invalidRegion)
        #expect(region(35) == .invalidRegion)
        #expect(region(35, type: 10) != .invalidRegion)
        for type: UInt16 in [5, 6, 7, 12, 50] { #expect(region(0, type: type) == .refused) }
        for bit: UInt32 in 14..<32 {
            #expect(region(0, attributes: 1 << bit) == .refused)
            #expect(region(39, attributes: 1 << bit) == .refused)
        }
        #expect(region(45) == .shape([]))
    }

    @Test func contentIsTheContent() {
        #expect(region(9) == .shape([content]))
        #expect(region(0) == .shape([titleBar]))
        #expect(region(32) == .shape([ThemeRect(minX: 10, minY: -2, maxX: 110, maxY: 50)]))
    }

    @Test func collapsedWindowsKeepTitleBarAndGrowBox() {
        #expect(region(9, attributes: 1 << 8) == .shape([]))
        #expect(region(18, attributes: 1 << 8) == .shape([]))
        #expect(region(32, attributes: 1 << 8) == .shape([titleBar]))
        #expect(region(32, attributes: 1 << 8 | 1) == .shape([titleBar, growBox]))
        #expect(region(18, attributes: 1 << 8 | 1) == .shape([growBox]))
        #expect(region(29, attributes: 1 << 8 | 1) == .shape([]))
        // Frames other than the document and floating ones don't collapse.
        #expect(region(9, type: 1, attributes: 1 << 8) == .shape([content]))
    }

    @Test func documentWidgetsShrinkWhenAskedFor() throws {
        guard case .shape(let plain) = region(2), case .shape(let asked) = region(2, attributes: 1 << 5),
              let plainBox = plain.first, let askedBox = asked.first else {
            Issue.record("no close box")
            return
        }
        #expect(askedBox.maxY == plainBox.maxY - 1)
        #expect(askedBox.minX == plainBox.minX)
    }

    @Test func growBoxNeedsItsAttribute() {
        for code: UInt16 in [6, 11, 12, 38, 43, 44] {
            #expect(region(code) == .shape([]))
            #expect(region(code, attributes: 1) == .shape([growBox]))
            #expect(region(code, attributes: 3) == .shape([]))
        }
    }

    @Test func hitFindsTitleBarAndContent() {
        #expect(ThemeWindows.hit(x: 50, y: 30, type: 0, content: content, attributes: 0) == 33)
        #expect(ThemeWindows.hit(x: 100, y: 10, type: 0, content: content, attributes: 0) == 5)
        #expect(ThemeWindows.hit(x: 500, y: 500, type: 0, content: content, attributes: 0) == nil)
        #expect(ThemeWindows.hit(x: 50, y: 30, type: 0, content: content, attributes: 1 << 8) == nil)
    }

    @Test func hitFindsWidgetsOnlyWhenAskedFor() {
        #expect(ThemeWindows.hit(x: 20, y: 10, type: 0, content: content, attributes: 0) == 32)
        #expect(ThemeWindows.hit(x: 20, y: 10, type: 0, content: content, attributes: 1 << 5) == 2)
        #expect(ThemeWindows.hit(x: 65, y: 10, type: 0, content: content, attributes: 1 << 3) == 3)
        #expect(ThemeWindows.hit(x: 45, y: 10, type: 0, content: content, attributes: 1 << 6) == 7)
        #expect(ThemeWindows.hit(x: 100, y: 45, type: 0, content: content, attributes: 1) == 6)
        #expect(ThemeWindows.hit(x: 94.9, y: 35, type: 0, content: content, attributes: 1) == 33)
    }
}
