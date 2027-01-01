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

/// The widths of the system's items, and the widths of the bar at which each way begins, as on Mac Catalyst 27.0: a bar
/// keeps 30 points at its sides, and 22 for a title of one letter.
@Test func groupsOfANarrowBar() {
    func ways(_ groups: [BarOverflow.Group], title: CGFloat, spacing: CGFloat) -> [String] {
        var list: [String] = [], last = ""
        for width in stride(from: CGFloat(520), through: 60, by: -4) {
            let way = BarOverflow.grouping(groups, room: width - 30 - title, bare: width - 30, spacing: spacing, button: 36)
            let now = groups.indices.map { way.represented.contains($0) ? "\($0 + 1)" : way.gone.contains($0) ? "-" : ["ab", "cd", "ef"][$0] }.joined() + (way.button ? "." : "")
            if now != last { list.append("\(Int(width)) \(now)"); last = now }
        }
        return list
    }
    func group(_ items: [CGFloat], _ one: CGFloat) -> BarOverflow.Group { BarOverflow.Group(items: items, representative: one) }
    // The system keeps 16 points between items and 20 between groups; here one spacing stands for both.
    let custom = [group([44, 44], 44), group([44, 44], 44)]
    #expect(ways(custom, title: 0, spacing: 20) == ["520 abcd", "264 ab2", "200 ab-", "136 1-.", "128 --."])
    let long = [group([58.5, 59.5], 100), group([55, 54], 102.5)]
    #expect(ways(long, title: 22, spacing: 18).map { $0.split(separator: " ")[1] } == ["abcd", "ab2", "ab-", "ab-.", "1-.", "--."])
    let short = [group([58.5, 59.5], 54), group([55, 54], 55)]
    #expect(ways(short, title: 22, spacing: 18).map { $0.split(separator: " ")[1] } == ["abcd", "ab2", "ab-", "12", "1-.", "--."])
    let three = short + [group([74, 55], 54)]
    #expect(ways(three, title: 0, spacing: 18).map { $0.split(separator: " ")[1] } == ["abcdef", "abcd3", "abcd-", "ab2-", "ab--", "ab--.", "12-.", "1--.", "---."])
}

@Test func groupsByPriorityAndBesideAButton() {
    let groups = [BarOverflow.Group(items: [50, 50], representative: 40), BarOverflow.Group(items: [50, 50], representative: 40, priority: 9)]
    func way(_ room: CGFloat, always: Bool = false) -> BarOverflow.Grouping {
        BarOverflow.grouping(groups, room: room, bare: room, spacing: 10, button: 36, always: always)
    }
    #expect(way(230) == BarOverflow.Grouping() && way(229).represented == [0] && way(159).gone == [0], "the important one stays")
    #expect(way(275, always: true).represented == [0] && way(275, always: true).button, "a button that is there anyway takes room")
}
