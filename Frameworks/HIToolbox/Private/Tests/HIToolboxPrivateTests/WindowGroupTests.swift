import GraphiteCore
import GraphiteEvents
import GraphiteWindows
import Testing
@testable import HIToolboxPrivate

// Window groups, from the Window Manager Reference's account of them, and
// following the mouse.

private func counter() -> () -> UInt {
    var next: UInt = 0x1000
    return {
        next += 0x10
        return next
    }
}

@Suite struct WindowGroupTests {

    @Test func newGroupsGoIntoTheRootInFront() {
        let list = WindowGroupList(makeAddress: counter())
        let first = list.make(attributes: 0)
        let second = list.make(attributes: 1)
        #expect(first.parent === list.root && second.parent === list.root)
        #expect(list.root.children.first === second)
        #expect(list.sibling(of: second, next: true) === first)
        #expect(list.sibling(of: first, next: false) === second)
        #expect(list.group(at: first.address) === first)
        #expect(second.attributes == 1)
    }

    @Test func eachClassHasOneGroupAtItsLevel() {
        let list = WindowGroupList(makeAddress: counter())
        let floating = list.group(of: .floating)
        #expect(list.group(of: .floating) === floating)
        #expect(floating.level == WindowLevel.floating)
        #expect(list.group(of: .document).level == WindowLevel.normal)
        #expect(list.group(of: .movableModal).level == WindowLevel.modalPanel)
        #expect(list.group(of: .help).level == WindowLevel.help)
        // A class's group is never released.
        #expect(!list.release(floating))
        #expect(list.group(at: floating.address) === floating)
    }

    @Test func releasingTheLastReferenceEndsTheGroup() {
        let list = WindowGroupList(makeAddress: counter())
        let parent = list.make(attributes: 0)
        let child = list.make(attributes: 0)
        try? list.setParent(parent, of: child)
        list.setGroup(parent, ofWindow: 0x9000)
        list.retain(parent)
        #expect(parent.retainCount == 2)
        #expect(!list.release(parent))
        #expect(list.release(parent))
        #expect(list.group(at: parent.address) == nil)
        // Its window goes back to its class's group, its group to the root.
        #expect(list.group(ofWindow: 0x9000, windowClass: .document) === list.group(of: .document))
        #expect(child.parent === list.root)
    }

    @Test func aGroupCannotGoIntoItself() throws {
        let list = WindowGroupList(makeAddress: counter())
        let outer = list.make(attributes: 0)
        let inner = list.make(attributes: 0)
        try list.setParent(outer, of: inner)
        #expect(inner.isWithin(outer))
        #expect(throws: ToolboxStatus(WindowStatus.parameter)) { try list.setParent(inner, of: outer) }
        #expect(throws: ToolboxStatus(WindowStatus.parameter)) { try list.setParent(outer, of: outer) }
        #expect(throws: ToolboxStatus(WindowStatus.parameter)) { try list.setParent(outer, of: list.root) }
        #expect(list.groups(in: list.root).map(\.address) == [outer.address, inner.address])
    }

    @Test func sendingBehind() throws {
        let list = WindowGroupList(makeAddress: counter())
        let a = list.make(attributes: 0), b = list.make(attributes: 0), c = list.make(attributes: 0)
        // c b a, front to back.
        try list.send(c, behind: a)
        #expect(list.root.children.map(\.address) == [b.address, a.address, c.address])
        try list.send(b, behind: nil)
        #expect(list.root.children.map(\.address) == [a.address, c.address, b.address])
        let other = list.make(attributes: 0)
        try list.setParent(other, of: a)
        #expect(throws: ToolboxStatus(WindowStatus.parameter)) { try list.send(c, behind: a) }
    }

    @Test func theWindowsOfAGroup() throws {
        let windows = WindowList()
        let groups = WindowGroupList(makeAddress: counter())
        func make(_ address: UInt, _ windowClass: WindowClass) throws -> WindowModel {
            let model = WindowModel(address: address, window: try windows.manager.newWindow(
                windowClass: windowClass, bounds: Rect(top: 40, left: 40, bottom: 80, right: 80)))
            windows.add(model)
            return model
        }
        let document = try make(0x1000, .document)
        let palette = try make(0x2000, .floating)
        let grouped = try make(0x3000, .document)
        let mine = groups.make(attributes: 0)
        groups.setGroup(mine, ofWindow: grouped.address)
        document.window.show()
        #expect(groups.windows(in: groups.group(of: .document), from: windows.ordered, recurse: false, visibleOnly: false)
            .map(\.address) == [0x1000])
        #expect(groups.windows(in: mine, from: windows.ordered, recurse: false, visibleOnly: false).map(\.address) == [0x3000])
        #expect(Set(groups.windows(in: groups.root, from: windows.ordered, recurse: true, visibleOnly: false).map(\.address))
            == [0x1000, 0x2000, 0x3000])
        #expect(groups.windows(in: groups.root, from: windows.ordered, recurse: true, visibleOnly: true).map(\.address)
            == [0x1000])
        _ = palette
        groups.forgetWindow(grouped.address)
        #expect(groups.group(ofWindow: grouped.address, windowClass: .document) === groups.group(of: .document))
    }

    @Test func ownersGoWithTheirWindows() {
        let list = WindowGroupList(makeAddress: counter())
        let group = list.make(attributes: 0)
        group.owner = 0x5000
        list.forgetWindow(0x5000)
        #expect(group.owner == 0)
    }

    @Test func pinningAPoint() {
        let rect = Rect(top: 10, left: 20, bottom: 30, right: 40)
        #expect(pinned(Point(v: 15, h: 25), in: rect) == 15 << 16 | 25)
        #expect(pinned(Point(v: 0, h: 0), in: rect) == 10 << 16 | 20)
        #expect(pinned(Point(v: 100, h: 100), in: rect) == 29 << 16 | 39)
    }
}

@Suite struct MouseFollowingTests {

    @Test func followsUntilTheButtonComesUp() {
        var samples: [MouseSample] = [.moved(Point(v: 10, h: 10)), .moved(Point(v: 10, h: 10)),
                                      .moved(Point(v: 12, h: 15)), .released(Point(v: 20, h: 30))]
        var seen: [Point] = []
        let end = MouseFollowing.follow(from: Point(v: 5, h: 5), next: { samples.removeFirst() }, moved: { seen.append($0) })
        #expect(end == Point(v: 20, h: 30))
        #expect(seen == [Point(v: 10, h: 10), Point(v: 12, h: 15), Point(v: 20, h: 30)])
    }

    @Test func leavingIsKnownAtTheFirstMove() {
        let start = Point(v: 5, h: 5)
        var samples: [MouseSample] = [.moved(start), .moved(Point(v: 5, h: 6)), .released(start)]
        #expect(MouseFollowing.leaves(start) { samples.removeFirst() })
        #expect(samples == [.released(start)])
        #expect(!MouseFollowing.leaves(start) { .released(start) })
    }

    @Test func aReleaseWhereItWentDownMovesNothing() {
        var seen: [Point] = []
        let end = MouseFollowing.follow(from: Point(v: 5, h: 5), next: { .released(Point(v: 5, h: 5)) },
                                        moved: { seen.append($0) })
        #expect(end == Point(v: 5, h: 5))
        #expect(seen.isEmpty)
    }

    @Test func mouseEventsReportTheirLocation() {
        var up = CarbonEvent(type: EventType(eventClass: "mous", kind: 2), time: 0)
        up.setParameter("mloc", type: "hipt", bytes: withUnsafeBytes(of: (12.75, 30.0)) { Array($0) })
        #expect(MouseFollowing.sample(of: up, last: .zero) == .released(Point(v: 30, h: 12)))
        var moved = CarbonEvent(type: EventType(eventClass: "mous", kind: 5), time: 0)
        moved.setParameter("mloc", type: "hipt", bytes: withUnsafeBytes(of: (Float(-1.5), Float(4))) { Array($0) })
        #expect(MouseFollowing.sample(of: moved, last: .zero) == .moved(Point(v: 4, h: -2)))
        let bare = CarbonEvent(type: EventType(eventClass: "mous", kind: 6), time: 0)
        #expect(MouseFollowing.sample(of: bare, last: Point(v: 1, h: 2)) == .moved(Point(v: 1, h: 2)))
    }
}
