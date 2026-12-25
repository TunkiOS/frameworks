import Testing
import GraphiteEvents
@testable import HIToolboxPrivate

// From the Carbon Event Manager reference: TrackMouseLocation ends at a
// mouse move, mouse down or mouse up, and TrackMouseRegion at the mouse
// entering or leaving a region. The results are the MouseTrackingResult
// constants.
@Suite struct MouseWaitingTests {

    @Test func eachEventHasItsResult() {
        #expect(MouseWaiting.result(of: EventType(eventClass: "mous", kind: 1)) == 1)
        #expect(MouseWaiting.result(of: EventType(eventClass: "mous", kind: 2)) == 2)
        #expect(MouseWaiting.result(of: EventType(eventClass: "mous", kind: 6)) == 5)
        #expect(MouseWaiting.result(of: EventType(eventClass: "keyb", kind: 4)) == 6)
        #expect(MouseWaiting.result(of: EventType(eventClass: "mous", kind: 5)) == 9)
        #expect(MouseWaiting.result(of: EventType(eventClass: "mous", kind: 10)) == nil)
        #expect(MouseWaiting.result(of: EventType(eventClass: "keyb", kind: 1)) == nil)
        for type in MouseWaiting.eventTypes { #expect(MouseWaiting.result(of: type) != nil) }
        #expect(MouseWaiting.eventTypes.count == 5 && MouseWaiting.eventTypes.contains(MouseWaiting.mouseUp))
    }

    @Test func onlyMovesCrossARegion() {
        #expect(MouseWaiting.isMotion(EventType(eventClass: "mous", kind: 5)))
        #expect(MouseWaiting.isMotion(EventType(eventClass: "mous", kind: 6)))
        #expect(!MouseWaiting.isMotion(EventType(eventClass: "mous", kind: 1)))
        #expect(!MouseWaiting.isMotion(EventType(eventClass: "keyb", kind: 5)))
        #expect(MouseWaiting.crossing(wasInside: false, isInside: true) == 4)
        #expect(MouseWaiting.crossing(wasInside: true, isInside: false) == 3)
        #expect(MouseWaiting.crossing(wasInside: true, isInside: true) == nil)
        #expect(MouseWaiting.crossing(wasInside: false, isInside: false) == nil)
    }
}
