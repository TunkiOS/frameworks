import Testing
@testable import HIToolboxPrivate

/// Scroll bars, sliders and progress bars, with values recorded from the
/// system's HIToolbox on macOS 27.0.1.
struct ThemeTrackTests {

    private func scrollBar(value: Int32, attributes: UInt16 = 4) -> ThemeTrack {
        ThemeTrack(kind: 0, bounds: ThemeRect(x: 10, y: 20, width: 15, height: 200), maximum: 100, value: value,
                   attributes: attributes, viewSize: 50)
    }

    @Test func scrollBarParts() {
        let bar = scrollBar(value: 50)
        #expect(bar.trackBounds == ThemeRect(x: 9, y: 20, width: 17, height: 200))
        #expect(bar.dragRect == bar.bounds)
        #expect(bar.parts == [.pageUp, .thumb, .pageDown, .upArrow, .downArrow])
        #expect(bar.bounds(of: 20) == ThemeRect(x: 10, y: 176, width: 15, height: 28))
        #expect(bar.bounds(of: 21) == ThemeRect(x: 10, y: 204, width: 15, height: 16))
        #expect(bar.bounds(of: 22) == ThemeRect(x: 10, y: 24, width: 15, height: 55))
        #expect(bar.bounds(of: 23) == ThemeRect(x: 10, y: 135, width: 15, height: 55))
        #expect(bar.bounds(of: 129) == ThemeRect(x: 10, y: 79, width: 15, height: 56))
        #expect(bar.bounds(of: 0) == bar.bounds)
    }

    @Test func scrollBarWithoutArrowsOrThumb() {
        let bare = scrollBar(value: 50, attributes: 4 | 16)
        #expect(bare.bounds(of: 129) == .zero)
        #expect(bare.trackBounds == ThemeRect.zero.outset(1, 0))
        #expect(scrollBar(value: 50, attributes: 0).bounds(of: 129) == .zero)
    }

    @Test func scrollBarThumbPlacement() {
        #expect(scrollBar(value: 50).thumbShape == ThemeRect(x: 10, y: 86, width: 15, height: 67))
        #expect(scrollBar(value: 100).thumbShape == ThemeRect(x: 10, y: 152, width: 15, height: 67))
        #expect(scrollBar(value: 25, attributes: 6).thumbShape == ThemeRect(x: 10, y: 153, width: 15, height: 67))
        #expect(scrollBar(value: 100, attributes: 6).thumbShape == ThemeRect(x: 10, y: 87, width: 15, height: 67))
        let bar = scrollBar(value: 50)
        #expect(bar.part(atX: 17, y: 20.5) == .pageUp)
        #expect(bar.part(atX: 17, y: 86.5) == .pageUp)
        #expect(bar.part(atX: 17, y: 87.5) == .thumb)
        #expect(bar.part(atX: 17, y: 153.5) == .thumb)
        #expect(bar.part(atX: 17, y: 154.5) == .pageDown)
        #expect(bar.part(atX: 17, y: 220.5) == nil)
        #expect(scrollBar(value: 25, attributes: 6).part(atX: 17, y: 120.5) == .thumb)
    }

    @Test func scrollBarPositionsAndValues() {
        let bar = scrollBar(value: 50)
        #expect(bar.thumbPosition(offset: 0) == 67)
        #expect(bar.thumbPosition(offset: -100) == 0)
        #expect(bar.thumbPosition(ofThumbStart: 79) == 59)
        #expect(bar.liveValue(at: 9) == 7)
        #expect(bar.liveValue(at: 132.5) == 100)
        #expect(bar.liveValue(at: 142) == nil)
        #expect(bar.liveValue(at: -0.5) == nil)
    }

    private func slider(value: Int32, horizontal: Bool = false, direction: UInt8 = 0) -> ThemeTrack {
        let bounds = horizontal ? ThemeRect(x: 10, y: 20, width: 200, height: 22) : ThemeRect(x: 10, y: 20, width: 22, height: 150)
        return ThemeTrack(kind: 2, bounds: bounds, maximum: 100, value: value, attributes: horizontal ? 5 : 4, thumbDirection: direction)
    }

    @Test func sliderThumbDeadZones() {
        let vertical = slider(value: 30)
        #expect(vertical.bounds(of: 129).minY == 58)
        #expect(vertical.part(atX: 21, y: 57.5) == .pageUp)
        #expect(vertical.part(atX: 21, y: 59.5) == nil)
        #expect(vertical.part(atX: 21, y: 60.5) == .thumb)
        #expect(vertical.part(atX: 21, y: 76.5) == nil)
        #expect(vertical.part(atX: 21, y: 79.5) == .pageDown)
        let horizontal = slider(value: 0, horizontal: true)
        #expect(horizontal.part(atX: 10.5, y: 31) == .pageUp)
        #expect(horizontal.part(atX: 11.5, y: 31) == .thumb)
    }

    @Test func sliderPagesAtTheEnds() {
        let low = slider(value: 0)
        let page = low.bounds(of: 22)
        #expect(page.height >= 0)
        #expect(low.parts == nil)
    }

    @Test func positionFromThumbBounds() {
        #expect(slider(value: 30).thumbPosition(ofThumbStart: 58) == 40)
        #expect(slider(value: 60).thumbPosition(offset: 60) == 134)
    }

    @Test func sliderLiveValues() {
        let vertical = slider(value: 30)
        #expect(vertical.liveValue(at: 28) == 21)
        #expect(vertical.liveValue(at: 132.5) == 100)
        #expect(vertical.liveValue(at: -0.5) == nil)
    }

    private func bar(kind: UInt16) -> ThemeTrack {
        ThemeTrack(kind: kind, bounds: ThemeRect(x: 10, y: 20, width: 20, height: 120), maximum: 50, value: 30)
    }

    @Test func barPositionsAndValues() {
        #expect(bar(kind: 3).thumbPosition(offset: 0) == 71)
        #expect(bar(kind: 3).thumbPosition(offset: 60) == 118)
        #expect(bar(kind: 3).liveValue(at: 9) == 4)
        #expect(bar(kind: 3).liveValue(at: 113.5) == 49)
        #expect(bar(kind: 3).liveValue(at: 123) == nil)
        #expect(bar(kind: 5).thumbPosition(offset: 0) == 12)
        #expect(bar(kind: 5).liveValue(at: 9) == 25)
        #expect(bar(kind: 4).thumbPosition(offset: 30) == 0)
        #expect(bar(kind: 4).liveValue(at: 500) == 30)
        #expect(bar(kind: 3).bounds(of: 129) == .zero)
    }

    @Test func unknownKindsAreRefused() {
        for kind: UInt16 in [9, 11, 12, 13, 99] {
            let track = ThemeTrack(kind: kind, bounds: ThemeRect(x: 10, y: 20, width: 200, height: 20), attributes: 5)
            #expect(!track.isKnown)
            #expect(track.trackBounds == nil)
            #expect(track.dragRect == ThemeRect(x: 9, y: 20, width: 202, height: 20))
        }
    }
}

/// Text sizing apart from the font engine.
struct ThemeTextTests {

    @Test func fontsMapToUIFonts() {
        #expect(ThemeText.font(0) == .ui(2))
        #expect(ThemeText.font(200) == .currentPort)
        #expect(ThemeText.font(99) == .unknown)
        #expect(ThemeText.font(1000) == .unknown)
    }

    @Test func linesRoundUpAndStack() {
        let line = ThemeText.Line(width: 30.2, ascent: 12.1, descent: 3.2, leading: 0)
        let one = ThemeText.dimensions(of: [line])
        #expect(one.width == 31 && one.height == 16 && one.baseline == 13)
        let three = ThemeText.dimensions(of: [line, ThemeText.Line(width: 40.5, ascent: 12.1, descent: 3.2, leading: 0), line])
        #expect(three.width == 41 && three.height == 48 && three.baseline == 13)
        let none = ThemeText.dimensions(of: [])
        #expect(none.width == 0 && none.height == 0 && none.baseline == 0)
    }
}
