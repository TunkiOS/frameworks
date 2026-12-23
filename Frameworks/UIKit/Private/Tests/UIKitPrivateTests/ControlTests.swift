import Testing
@testable import UIKitPrivate

private final class Target {}

@Test func controlStateMask() {
    var flags = ControlFlags()
    #expect(flags.mask == 0)
    flags.isHighlighted = true
    flags.isSelected = true
    #expect(flags.mask == 5)
    flags.isEnabled = false
    #expect(flags.mask == 7)
}

@Test func effectiveAlignment() {
    #expect(ContentAlignment.effective(ContentAlignment.leading, rightToLeft: false) == ContentAlignment.left)
    #expect(ContentAlignment.effective(ContentAlignment.trailing, rightToLeft: false) == ContentAlignment.right)
    #expect(ContentAlignment.effective(ContentAlignment.leading, rightToLeft: true) == ContentAlignment.right)
    #expect(ContentAlignment.effective(ContentAlignment.fill, rightToLeft: true) == ContentAlignment.fill)
}

@Test func addingAPairAgainMergesAndMovesIt() {
    var table = EventHandlerTable<String, Int>()
    let t = Target()
    table.add(target: t, action: "a", events: 64)
    table.add(target: t, action: "b", events: 64 | 4096)
    table.add(target: t, action: "a", events: 1)
    #expect(table.targets.map(\.action) == ["b", "a"])
    #expect(table.targets.last?.events == 65)
    table.add(target: nil, action: "a", events: 2)
    #expect(table.targets.count == 3)
    #expect(table.allEvents == 64 | 4096 | 1 | 2)
}

@Test func actionsForTargetNeedEveryEvent() {
    var table = EventHandlerTable<String, Int>()
    let t = Target()
    table.add(target: t, action: "a", events: 64 | 4096)
    table.add(target: t, action: "b", events: 64 | 4096 | 1)
    #expect(table.actions(for: t, events: 64 | 4096) == ["a", "b"])
    #expect(table.actions(for: t, events: 64 | 1) == ["b"])
    #expect(table.actions(for: t, events: 0) == ["a", "b"])
    #expect(table.actions(for: t, events: 1 << 17) == nil)
    #expect(table.actions(for: nil, events: 64) == nil)
}

@Test func removingPairs() {
    var table = EventHandlerTable<String, Int>()
    let t = Target(), u = Target()
    table.add(target: t, action: "a", events: 64)
    table.add(target: t, action: "b", events: 64 | 4096)
    table.add(target: u, action: "a", events: 64)
    table.add(handler: 1, identifier: "x", events: 64)
    table.remove(target: t, action: nil, events: 64)
    #expect(table.targets.map(\.action) == ["b", "a"])
    #expect(table.targets[0].events == 4096)
    table.remove(target: nil, action: "a", events: 64)
    #expect(table.targets.count == 1)
    #expect(table.handlers.count == 1)
    table.remove(target: nil, action: nil, events: ControlEventMask.allEvents)
    #expect(table.targets.isEmpty && table.handlers.isEmpty)
}

@Test func handlersByIdentifier() {
    var table = EventHandlerTable<String, Int>()
    table.add(handler: 1, identifier: "x", events: 64 | 4096)
    table.removeHandler(identifier: "x", events: 4096)
    #expect(table.handlers.first?.events == 64)
    table.add(handler: 2, identifier: "x", events: 1)
    #expect(table.handlers.count == 1)
    #expect(table.handlers[0].handler == 2 && table.handlers[0].events == 65)
    table.removeHandler(identifier: "x", events: 65)
    #expect(table.handlers.isEmpty)
    table.add(handler: 3, identifier: "y", events: 0)
    #expect(table.handlers.isEmpty)
}

@Test func pairsAndActionObjectsShareOneOrder() {
    var table = EventHandlerTable<String, Int>()
    let t = Target()
    table.add(target: t, action: "a", events: 64)
    table.add(handler: 1, identifier: "x", events: 8192)
    table.add(target: nil, action: "b", events: 1 << 17)
    table.add(handler: 2, identifier: "y", events: 1)
    table.add(target: t, action: "a", events: 4096)
    let order = table.inOrder.map { entry -> String in
        switch entry {
        case .target(let pair): return pair.action
        case .handler(let object): return object.identifier
        }
    }
    #expect(order == ["x", "b", "y", "a"])
}

@Test func deadTargetsAreSkippedButNilTargetsKept() {
    var table = EventHandlerTable<String, Int>()
    do {
        let t = Target()
        table.add(target: t, action: "a", events: 64)
    }
    table.add(target: nil, action: "b", events: 64)
    let found = table.entries(for: 64).targets
    #expect(found.count == 2)
    #expect(found[0].target == nil && !found[0].hasNoTarget)
    #expect(found[1].hasNoTarget)
}

@Test func touchTrackingEvents() {
    var tracking = TouchTracking()
    #expect(tracking.began(tapCount: 1) == ControlEventMask.touchDown)
    #expect(tracking.isTracking && tracking.isTouchInside)
    #expect(tracking.moved(inside: true) == ControlEventMask.touchDragInside)
    #expect(tracking.moved(inside: false) == ControlEventMask.touchDragOutside | ControlEventMask.touchDragExit)
    #expect(tracking.moved(inside: false) == ControlEventMask.touchDragOutside)
    #expect(tracking.moved(inside: true) == ControlEventMask.touchDragInside | ControlEventMask.touchDragEnter)
    #expect(tracking.ended(inside: true) == ControlEventMask.touchUpInside)
    #expect(!tracking.isTracking)
    #expect(tracking.began(tapCount: 2) == ControlEventMask.touchDown | ControlEventMask.touchDownRepeat)
    #expect(tracking.ended(inside: false) == ControlEventMask.touchUpOutside)
    _ = tracking.began(tapCount: 1)
    #expect(tracking.cancelled() == ControlEventMask.touchCancel)
    #expect(!tracking.isTracking && !tracking.isTouchInside)
}
