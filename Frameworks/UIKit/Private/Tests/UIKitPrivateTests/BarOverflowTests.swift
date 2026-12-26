import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Testing
@testable import UIKitPrivate

@Test func itemsLeaveACrowdedBar() {
    let items = [50, 60, 70].map { BarOverflow.Item(width: $0) }
    #expect(BarOverflow.leaving(items, room: 200, spacing: 10, button: 36).isEmpty)
    #expect(BarOverflow.leaving(items, room: 199, spacing: 10, button: 36) == [2], "the last leaves, for the button")
    #expect(BarOverflow.leaving(items, room: 165, spacing: 10, button: 36) == [1, 2])
    #expect(BarOverflow.leaving(items, room: 200, spacing: 10, button: 36, always: true) == [2], "a button that is there anyway takes room")
    #expect(BarOverflow.leaving(items, room: 0, spacing: 10, button: 36) == [0, 1, 2])
}

@Test func priorityDecidesWhichItemLeaves() {
    var items = [50, 60, 70].map { BarOverflow.Item(width: $0) }
    items[2].priority = 1
    #expect(BarOverflow.leaving(items, room: 199, spacing: 10, button: 36) == [1])
    items[1].stays = true
    #expect(BarOverflow.leaving(items, room: 0, spacing: 10, button: 36) == [0, 2])
}
