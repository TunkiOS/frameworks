import Testing
import GraphiteCore
import Graphite2D
import GraphiteControls
@testable import HIToolboxPrivate

// A scrolling text box's data tags, the values NewControl takes for it and
// the tracking of its scroll bar. The tags, their sizes and the meaning of
// the values are documented.
@Suite struct ScrollingTextControlTests {

    private let bounds = Rect(top: 8, left: 8, bottom: 68, right: 148)

    private func box(autoScrolls: Bool = false) -> ControlModel {
        let made = ControlModel(address: 1, window: 1, control: Control(kind: .scrollingText(autoScrolls: autoScrolls), bounds: bounds))
        made.control.text = Array((0 ..< 20).map { "Line \($0)" }.joined(separator: "\r").utf8)
        let area = Rect(top: 0, left: 0, bottom: 80, right: 160)
        made.control.measureScrollingText(in: Port(pixels: PixelBuffer(bounds: area, format: .argb32)))
        return made
    }

    @Test func newControlsValuesAreTheDelays() {
        let made = box(autoScrolls: true)
        #expect(made.takeScrollingTextValues(minimum: 90, maximum: 3))
        #expect(made.control.delayBeforeScrolling == 90 && made.control.delayBetweenScrolls == 3)
        #expect(made.control.value == 0 && made.control.maximum == 0)
        let button = ControlModel(address: 2, window: 1, control: Control(kind: .button, bounds: bounds))
        #expect(!button.takeScrollingTextValues(minimum: 1, maximum: 1))
    }

    @Test func itsSettingsGoInAndOut() {
        let made = box(autoScrolls: true)
        #expect(made.kindCode == 0x7374_6278 && made.features & (1 << 3 | 1 << 6) == 1 << 3 | 1 << 6)
        #expect(made.scrollingTextData(for: ScrollingTextTag.amount) == withUnsafeBytes(of: UInt16(1)) { Array($0) })
        let ticks = withUnsafeBytes(of: UInt32(70000)) { Array($0) }
        #expect(made.setScrollingTextData(ticks, for: ScrollingTextTag.delayBefore))
        #expect(made.scrollingTextData(for: ScrollingTextTag.delayBefore) == ticks)
        #expect(made.setScrollingTextData([0], for: ScrollingTextTag.animating) && !made.control.isScrollAnimating)
        #expect(!made.setScrollingTextData([0], for: ScrollingTextTag.amount))
        #expect(!made.canRead(ScrollingTextTag.contents) && made.canRead(ScrollingTextTag.amount))
        #expect(ControlDataTag.shape(of: ScrollingTextTag.contents, for: made.control.kind) == .fixed(size: 2))
    }

    @Test func aHeldArrowScrollsALineAndThenRepeats() throws {
        let made = box(), arrow = try #require(made.rect(ofPart: 21))
        let place = Point(v: arrow.top + 2, h: arrow.left + 2)
        var now = 0.0
        let track = ControlTrack(model: made, start: place, clock: { now })
        #expect(track.start() == 21 && !track.clockChanged)
        let line = made.control.textScrollOffset
        #expect(line > 0)
        now = 0.2
        #expect(track.move(to: place) == nil && made.control.textScrollOffset == line)
        now = 0.5
        #expect(track.move(to: place) == 21 && made.control.textScrollOffset == 2 * line)
        #expect(track.end(at: place) == 21)
    }

    @Test func theThumbDragsTheText() throws {
        let made = box(), thumb = try #require(made.rect(ofPart: 129))
        let track = ControlTrack(model: made, start: Point(v: thumb.top + 2, h: thumb.left + 2))
        #expect(track.part == 129 && track.start() == nil)
        _ = track.move(to: Point(v: 200, h: thumb.left + 2))
        #expect(made.control.textScrollOffset == Int(try #require(made.control.textScrollBar).maximum) && track.needsDrawing)
        #expect(track.end(at: Point(v: 0, h: thumb.left + 2)) == 129 && made.control.textScrollOffset == 0)
    }
}
