import GraphiteCore
import GraphiteControls
import GraphiteViews
import Testing
@testable import HIToolboxPrivate

// What HISegmentedView.h says of segments and of clicks in them.

@Suite struct SegmentedViewTests {

    private let view: ControlModel = {
        let made = ControlModel(address: 1, window: 1,
                                control: Control(kind: .segmented, bounds: Rect(top: 0, left: 0, bottom: 20, right: 200)))
        _ = made.setSegmentCount(3)
        for number in UInt32(1) ... 3 { _ = made.changeSegment(number) { $0.contentWidth = 24 } }
        return made
    }()

    @Test func newSegments() throws {
        _ = view.setSegmentCount(4)
        let new = try #require(view.segment(4))
        #expect(new.behavior == .momentary && new.attributes == 0 && new.value == 0 && new.isEnabled && new.command == 0)
        #expect(new.label.isEmpty && new.contentWidth == nil && view.segmentImages.isEmpty)
        #expect(view.segment(0) == nil && view.segment(5) == nil && view.segment(.max) == nil)
        #expect(view.kindCode == 0x7367_6D74)
        _ = view.setSegmentCount(.max)
        #expect(view.control.segments.count == ControlModel.segmentLimit)
    }

    @Test func whatIsntThereIsAParameterError() {
        #expect(view.setSegmentBehavior(2, of: 4) == -50 && view.setSegmentBehavior(5, of: 1) == -50 && view.setSegmentBehavior(0, of: 1) == -50)
        #expect(view.setSegmentValue(1, of: 0) == -50 && view.changeSegmentAttributes(of: 9, set: 1, clear: 0) == -50)
        #expect(view.setSegmentImage(nil, of: 4).status == -50 && view.segmentImage(4, type: 134).status == -50)
        let button = ControlModel(address: 2, window: 1, control: Control(kind: .button, bounds: Rect(top: 0, left: 0, bottom: 20, right: 90)))
        #expect(!button.isSegmented && button.segment(1) == nil && button.segmentCommand(part: 1) == nil)
    }

    @Test func attributes() {
        #expect(view.changeSegmentAttributes(of: 1, set: 3, clear: 2) == 0 && view.segment(1)?.attributes == 1)
        #expect(view.changeSegmentAttributes(of: 1, set: 0, clear: 1) == 0 && view.segment(1)?.attributes == 0)
    }

    @Test func theViewsValueIsTheRadioSegment() {
        for number in UInt32(1) ... 3 { #expect(view.setSegmentBehavior(2, of: number) == 0) }
        #expect(view.setSegmentValue(1, of: 2) == 0 && view.control.value == 2)
        view.control.value = 3
        #expect(view.segment(2)?.value == 0 && view.segment(3)?.value == 1)
    }

    @Test func images() {
        let image = ControlContent(type: 134, address: 0x1000), icon = ControlContent(type: 132, address: 0x2000)
        #expect(view.segmentImage(3, type: 134).status == -30581)
        #expect(view.setSegmentImage(image, of: 3) == (0, nil))
        #expect(view.segmentImage(3, type: 134) == (0, image) && view.segmentImage(3, type: 132).status == -30581)
        #expect(view.setSegmentImage(ControlContent(type: 129, address: 1), of: 3) == (-50, nil))
        #expect(view.setSegmentImage(ControlContent(type: 134, address: 0), of: 3) == (-50, nil))
        #expect(view.setSegmentImage(icon, of: 3) == (0, image))
        #expect(view.setSegmentCount(2) == [icon] && view.segmentImages.isEmpty)
        #expect(view.setSegmentImage(icon, of: 1) == (0, nil) && view.setSegmentImage(nil, of: 1) == (0, icon))
    }

    @Test func aClick() throws {
        _ = view.setSegmentBehavior(2, of: 1)
        _ = view.setSegmentBehavior(3, of: 2)
        let rect = try #require(view.rect(ofPart: 2))
        #expect(view.rect(ofPart: 4) == nil)
        let point = Point(v: rect.top + 4, h: rect.left + 4)
        var tracking = ControlTrack(model: view, start: point)
        #expect(tracking.part == 2 && tracking.end(at: point) == 2 && view.segment(2)?.value == 1)
        tracking = ControlTrack(model: view, start: point)
        #expect(tracking.end(at: Point(v: 100, h: 100)) == 0 && view.segment(2)?.value == 1)
        tracking = ControlTrack(model: view, start: Point(v: 4, h: 4))
        #expect(tracking.end(at: Point(v: 4, h: 4)) == 1 && view.control.value == 1)
    }

    @Test func commands() {
        #expect(view.segmentCommand(part: 1) == nil)
        _ = view.changeSegment(1) { $0.command = 0x6162_6364 }
        #expect(view.segmentCommand(part: 1).map { [$0.command, $0.toUserFocus ? 1 : 0] } == [0x6162_6364, 0])
        _ = view.changeSegmentAttributes(of: 1, set: 1, clear: 0)
        #expect(view.segmentCommand(part: 1)?.toUserFocus == true && view.segmentCommand(part: -2) == nil)
    }
}
