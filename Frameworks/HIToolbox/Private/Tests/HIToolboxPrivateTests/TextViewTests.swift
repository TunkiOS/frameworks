import GraphiteControls
import GraphiteCore
import GraphiteEvents
import GraphiteViews
import Testing
@testable import HIToolboxPrivate

// The text view, from HITextViews.h: the edit text tags it has, and what a
// scroll view is told of its text.

@Suite struct TextViewTests {

    private func model() -> ControlModel {
        ControlModel(address: 16, window: 1, control: Control(kind: .textView, bounds: Rect(top: 10, left: 20, bottom: 60, right: 120)))
    }

    @Test func itHasTheTagsTheHeaderLists() {
        func shape(_ tag: UInt32) -> ControlDataTag.Shape { ControlDataTag.shape(of: tag, for: .textView) }
        #expect(shape(ControlDataTag.cfString) == .pointer && shape(TextViewTag.insert) == .pointer)
        #expect(shape(EditTextTag.selection) == .fixed(size: 4) && shape(EditTextTag.characterCount) == .fixed(size: 4))
        #expect(shape(EditTextTag.password) == .unsupported && shape(ControlDataTag.text) == .unsupported)
        #expect(!model().canRead(TextViewTag.insert) && model().canRead(ControlDataTag.cfString))
        #expect(model().kindCode == 0x6869_7478)
    }

    @Test func selectionRecordsHoldTheLowerOffsetFirst() {
        #expect(TextViewTag.range(TextViewTag.record(3 ..< 9)) == 3 ..< 9)
        let backwards = [Int16(9), 3].withUnsafeBytes { Array($0) }
        #expect(TextViewTag.range(backwards) == 3 ..< 9 && TextViewTag.range([0, 1]) == nil)
        #expect(TextViewTag.range(TextViewTag.record(0 ..< 100_000)) == 0 ..< 32767)
    }

    @Test func aViewThatMovesKeepsItsScrolling() {
        let place = TextViewPlace(view: Rect(top: 10, left: 20, bottom: 60, right: 120), top: -5, left: 20)
        let moved = place.moved(to: Rect(top: 110, left: 30, bottom: 200, right: 130))
        #expect(moved.top == 95 && moved.left == 30)
    }

    @Test func aScrollViewIsToldOfAllTheText() {
        let place = TextViewPlace(view: Rect(top: 10, left: 20, bottom: 60, right: 120), top: -5, left: 20)
        let extent = place.extent(width: 0, height: 300, lineHeight: 12)
        #expect(extent.image == ViewSize(width: 100, height: 300) && extent.view == ViewSize(width: 100, height: 50))
        #expect(extent.origin == ViewPoint(x: 0, y: 15) && extent.line.height == 12)
        #expect(place.distance(to: ViewPoint(x: 0, y: 40)) == (-25, 0))
        #expect(place.distance(to: extent.origin) == (0, 0))
    }

    @Test func itTakesKeysAndTheFocus() {
        let view = model()
        #expect(view.takesKeys && view.getsFocusOnClick && view.features & (1 << 2 | 1 << 3 | 1 << 8) == 1 << 2 | 1 << 3 | 1 << 8)
        view.hasTypedText = true
        #expect(view.hasUnacceptedText)
        view.noteAcceptedText()
        #expect(!view.hasUnacceptedText)
    }

    @Test func aWaitForMoreEventsSaysWhichEndedIt() {
        let wheel = EventType(eventClass: "mous", kind: 10), key = EventType(eventClass: "keyb", kind: 1)
        #expect(MouseWaiting.result(of: wheel, includingWheel: true) == 11)
        #expect(MouseWaiting.result(of: wheel, includingWheel: false) == 10)
        #expect(MouseWaiting.result(of: key, includingWheel: true) == 10)
        #expect(MouseWaiting.result(of: MouseWaiting.mouseUp, includingWheel: false) == 2)
    }
}
