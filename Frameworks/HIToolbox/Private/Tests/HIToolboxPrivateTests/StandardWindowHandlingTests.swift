import Testing
import GraphiteCore
import GraphiteEvents
@testable import HIToolboxPrivate

// An event its target's handlers leave goes on to the target that
// contains it (a control's window, then the application), the standard
// handler being last at each; a click in a part of a window becomes that
// part's event; a modal window holds clicks back from those behind it.
// The chain's hooks are the program's, so these run one at a time.
@Suite(.serialized) struct StandardWindowHandlingTests {

    private func install(_ target: EventDispatchTarget, _ type: EventType, _ key: UInt,
                         _ body: @escaping () -> EventHandlingResult) {
        _ = target.install(key: EventHandlerKey(procedure: key, userData: 0), types: [type]) { _, _ in body() }
    }

    @Test func anEventGoesUpTheChain() {
        let control = EventDispatchTarget(), window = EventDispatchTarget(), top = EventDispatchTarget()
        let type = EventType(eventClass: "tst9", kind: 1)
        var seen: [String] = []
        let oldSuccessor = EventDispatchTarget.successor, oldDefault = EventDispatchTarget.defaultResponse
        defer {
            EventDispatchTarget.successor = oldSuccessor
            EventDispatchTarget.defaultResponse = oldDefault
        }
        EventDispatchTarget.successor = { $0 === control ? window : $0 === window ? top : nil }
        EventDispatchTarget.defaultResponse = { target, _ in
            if target === window { seen.append("window default") }
            return .notHandled
        }
        install(control, type, 1) { seen.append("control"); return .notHandled }
        install(window, type, 2) { seen.append("window"); return .notHandled }
        var topResult = EventHandlingResult.handled
        install(top, type, 3) { seen.append("top"); return topResult }
        let event = EventReference(CarbonEvent(type: type, time: 0))
        guard case .handled = control.sendThroughChain(event) else {
            Issue.record("the last target's answer is the chain's")
            return
        }
        #expect(seen == ["control", "window", "window default", "top"])
        // Nobody takes it: not handled, each seen once.
        seen = []
        topResult = .notHandled
        guard case .notHandled = control.sendThroughChain(event) else {
            Issue.record("an event nobody takes is not handled")
            return
        }
        #expect(seen == ["control", "window", "window default", "top"])
        // A target's own send goes no further.
        seen = []
        _ = control.send(event)
        #expect(seen == ["control"])
    }

    @Test func aHandledEventStopsAndDefaultsComeLast() {
        let window = EventDispatchTarget(), top = EventDispatchTarget()
        let type = EventType(eventClass: "tst9", kind: 2)
        var seen: [String] = []
        let oldSuccessor = EventDispatchTarget.successor, oldDefault = EventDispatchTarget.defaultResponse
        defer {
            EventDispatchTarget.successor = oldSuccessor
            EventDispatchTarget.defaultResponse = oldDefault
        }
        EventDispatchTarget.successor = { $0 === window ? top : $0 === top ? window : nil }
        EventDispatchTarget.defaultResponse = { target, _ in
            guard target === window else { return .notHandled }
            seen.append("default")
            return .handled
        }
        install(top, type, 1) { seen.append("top"); return .handled }
        let event = EventReference(CarbonEvent(type: type, time: 0))
        guard case .handled = window.sendThroughChain(event) else {
            Issue.record("the default response handles it")
            return
        }
        #expect(seen == ["default"])
        // A handler of the window's comes before its default.
        seen = []
        install(window, type, 2) { seen.append("window"); return .handled }
        _ = window.sendThroughChain(event)
        #expect(seen == ["window"])
        // Every handler: the whole chain once, even where targets point at each other.
        seen = []
        _ = window.sendThroughChain(event, toAllHandlers: true)
        #expect(seen == ["window", "default", "top"])
        // Nowhere passes nothing on.
        EventDispatchTarget.successor = { _ in top }
        seen = []
        guard case .notHandled = EventDispatchTarget.nowhere.sendThroughChain(event) else {
            Issue.record("nowhere handles nothing")
            return
        }
        #expect(seen.isEmpty)
    }

    @Test func theDispatcherRoutesWhatItLeaves() {
        let window = EventDispatchTarget()
        let type = EventType(eventClass: "tst9", kind: 3), other = EventType(eventClass: "tst9", kind: 4)
        var seen: [String] = []
        let oldRoute = EventDispatchTarget.route, oldSuccessor = EventDispatchTarget.successor
        defer {
            EventDispatchTarget.route = oldRoute
            EventDispatchTarget.successor = oldSuccessor
        }
        EventDispatchTarget.route = { $0.event.type == type ? window : nil }
        EventDispatchTarget.successor = { $0 === window ? .application : nil }
        install(window, type, 1) { seen.append("window"); return .notHandled }
        let key = EventHandlerKey(procedure: 0x7E57_0009, userData: 0)
        let id = EventDispatchTarget.application.install(key: key, types: [type, other]) { reference, _ in
            seen.append(reference.event.type == type ? "application" : "application other")
            return .handled
        }
        defer { if let id { _ = EventDispatchTarget.application.remove(id) } }
        _ = EventDispatchTarget.dispatch(EventReference(CarbonEvent(type: type, time: 0)))
        _ = EventDispatchTarget.dispatch(EventReference(CarbonEvent(type: other, time: 0)))
        #expect(seen == ["window", "application", "application other"])
    }

    @Test func aClickInAPartBecomesItsEvent() {
        #expect(WindowClick.event(forPart: 3) == WindowClick.content)
        #expect(WindowClick.event(forPart: 4) == WindowClick.drag)
        #expect(WindowClick.event(forPart: 5) == WindowClick.resize)
        #expect(WindowClick.event(forPart: 6) == WindowClick.closeBox)
        #expect(WindowClick.event(forPart: 7) == WindowClick.zoomBox && WindowClick.event(forPart: 8) == WindowClick.zoomBox)
        #expect(WindowClick.event(forPart: 11) == WindowClick.collapseBox)
        // The desktop, the menu bar and a system window have none.
        #expect(WindowClick.event(forPart: 0) == nil && WindowClick.event(forPart: 1) == nil && WindowClick.event(forPart: 2) == nil)
        var mouse = CarbonEvent(type: WindowClick.mouseDown, time: 4)
        mouse.setParameter("mloc", type: "hipt", bytes: [1, 2, 3, 4, 5, 6, 7, 8])
        mouse.setParameter("kmod", type: "magn", bytes: [0, 1, 0, 0])
        let click = WindowClick.event(WindowClick.drag, from: mouse, window: [9, 9, 9, 9])
        #expect(click.type == WindowClick.drag && click.time == 4)
        #expect(click.parameter("mloc")?.bytes == [1, 2, 3, 4, 5, 6, 7, 8] && click.parameter("kmod")?.bytes == [0, 1, 0, 0])
        #expect(click.parameter("----", type: "wind")?.bytes == [9, 9, 9, 9])
    }

    @Test func standardHandlersAreKeptByWindow() {
        let handlers = StandardHandlers()
        #expect(!handlers.isInstalled(for: 5) && !handlers.remove(from: 5))
        #expect(handlers.install(for: 5) && !handlers.install(for: 5) && handlers.isInstalled(for: 5))
        #expect(handlers.remove(from: 5) && !handlers.isInstalled(for: 5))
    }

    @Test func aModalWindowHoldsClicksBack() {
        let run = ApplicationRun()
        let order: [UInt] = [1, 2, 3, 4]
        #expect(order.allSatisfy { run.takesClicks($0, order: order) })
        _ = run.beginModalState(for: 3)
        #expect(run.takesClicks(1, order: order) && run.takesClicks(3, order: order))
        #expect(!run.takesClicks(4, order: order) && !run.takesClicks(9, order: order))
        // The latest modal window decides.
        _ = run.beginModalState(for: 2)
        #expect(run.takesClicks(1, order: order) && run.takesClicks(2, order: order) && !run.takesClicks(3, order: order))
        // A modal window that is gone holds nothing back.
        _ = run.endModalState(for: 2)
        _ = run.endModalState(for: 3)
        _ = run.beginModalState(for: 8)
        #expect(order.allSatisfy { run.takesClicks($0, order: order) })
    }
}
