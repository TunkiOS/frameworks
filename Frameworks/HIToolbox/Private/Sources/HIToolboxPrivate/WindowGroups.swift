import GraphiteCore
import GraphiteWindows

// Window groups, apart from C: the groups a program makes and the one each
// window class has, their levels, attributes, parents and owners, and which
// windows are in each. A group is kept by its address, as C names it; its
// name and owner are addresses for the C interface to interpret. The levels
// are kept and answered; GraphiteWindows orders the windows by class.

/// A group of windows, as CreateWindowGroup makes one.
public final class WindowGroup {
    /// The WindowGroupRef's address.
    public let address: UInt
    /// The WindowGroupAttributes.
    public var attributes: UInt32
    /// SetWindowGroupLevel: the level of its windows, a Core Graphics
    /// window level.
    public var level: Int32
    /// SetWindowGroupLevelOfType's levels for the application inactive (2)
    /// and promoted (3); the active level (1) is `level`.
    public var otherLevels: [UInt32: Int32] = [:]
    /// The group it is in; nil for the root.
    public internal(set) weak var parent: WindowGroup?
    /// The groups in it, front to back.
    public internal(set) var children: [WindowGroup] = []
    /// SetWindowGroupOwner's window, and SetWindowGroupName's string,
    /// retained by the C interface.
    public var owner: UInt = 0
    public var name: UInt = 0
    /// RetainWindowGroup's and ReleaseWindowGroup's count; a class's group
    /// and the root are never released.
    public internal(set) var retainCount = 1
    /// The class this is the group of, if it is one.
    public let windowClass: WindowClass?

    init(address: UInt, attributes: UInt32, level: Int32, windowClass: WindowClass? = nil) {
        self.address = address
        self.attributes = attributes
        self.level = level
        self.windowClass = windowClass
    }

    /// Whether this group is the given one or within it.
    public func isWithin(_ other: WindowGroup) -> Bool {
        var group: WindowGroup? = self
        while let current = group {
            if current === other { return true }
            group = current.parent
        }
        return false
    }
}

/// The level of each class's windows: the Core Graphics window levels
/// (CGWindowLevel.h) Mac OS X gives them.
public enum WindowLevel {
    public static let normal: Int32 = 0
    public static let floating: Int32 = 3
    public static let modalPanel: Int32 = 8
    public static let utility: Int32 = 19
    public static let overlay: Int32 = 102
    public static let help: Int32 = 200

    public static func of(_ windowClass: WindowClass) -> Int32 {
        switch windowClass {
        case .floating, .toolbar: floating
        case .utility: utility
        case .alert, .movableAlert, .modal, .movableModal: modalPanel
        case .overlay: overlay
        case .help: help
        default: normal
        }
    }
}

/// The program's groups.
public final class WindowGroupList {
    nonisolated(unsafe) public static let shared = WindowGroupList()

    /// The group every other is within.
    public let root: WindowGroup
    private var groups: [UInt: WindowGroup] = [:]
    private var classGroups: [WindowClass: WindowGroup] = [:]
    /// SetWindowGroup's choice for each window, by address.
    private var membership: [UInt: WindowGroup] = [:]
    private let makeAddress: () -> UInt

    /// `makeAddress` gives each new group the address C names it by.
    public init(makeAddress: @escaping () -> UInt) {
        self.makeAddress = makeAddress
        root = WindowGroup(address: makeAddress(), attributes: 0, level: WindowLevel.normal)
        groups[root.address] = root
    }

    /// For the program's list, addresses of objects that stay alive: each
    /// group's address is an allocation of its own, never reused while the
    /// group lives.
    public convenience init() {
        self.init { UInt(bitPattern: UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)) }
    }

    public func group(at address: UInt) -> WindowGroup? { groups[address] }

    /// CreateWindowGroup: a group in the root, in front of the others, at
    /// the normal level.
    public func make(attributes: UInt32) -> WindowGroup {
        let group = WindowGroup(address: makeAddress(), attributes: attributes, level: WindowLevel.normal)
        groups[group.address] = group
        adopt(group, into: root)
        return group
    }

    /// GetWindowGroupOfClass: the group of a class's windows, made the first
    /// time it is asked for.
    public func group(of windowClass: WindowClass) -> WindowGroup {
        if let group = classGroups[windowClass] { return group }
        let group = WindowGroup(address: makeAddress(), attributes: 0, level: WindowLevel.of(windowClass),
                                windowClass: windowClass)
        groups[group.address] = group
        classGroups[windowClass] = group
        adopt(group, into: root)
        return group
    }

    /// The group a window is in: the one SetWindowGroup gave it, or its
    /// class's.
    public func group(ofWindow address: UInt, windowClass: WindowClass) -> WindowGroup {
        membership[address] ?? group(of: windowClass)
    }

    /// SetWindowGroup.
    public func setGroup(_ group: WindowGroup?, ofWindow address: UInt) {
        membership[address] = group
    }

    /// A window gone: it is in no group, and owns none.
    public func forgetWindow(_ address: UInt) {
        membership[address] = nil
        for group in groups.values where group.owner == address { group.owner = 0 }
    }

    public func retain(_ group: WindowGroup) {
        guard group.windowClass == nil, group !== root else { return }
        group.retainCount += 1
    }

    /// ReleaseWindowGroup: true when the group is gone. Its windows go back
    /// to their classes' groups, its groups to its parent.
    @discardableResult
    public func release(_ group: WindowGroup) -> Bool {
        guard group.windowClass == nil, group !== root else { return false }
        group.retainCount -= 1
        guard group.retainCount == 0 else { return false }
        for (window, member) in membership where member === group { membership[window] = nil }
        let parent = group.parent ?? root
        for child in group.children { adopt(child, into: parent) }
        detach(group)
        groups[group.address] = nil
        return true
    }

    /// SetWindowGroupParent: into another group, in front of its groups.
    /// paramErr for a group within the one it would go into, or the root.
    public func setParent(_ parent: WindowGroup, of group: WindowGroup) throws(ToolboxStatus) {
        guard group !== root, !parent.isWithin(group) else { throw ToolboxStatus(WindowStatus.parameter) }
        adopt(group, into: parent)
    }

    /// GetWindowGroupSibling: the group behind (next) or in front.
    public func sibling(of group: WindowGroup, next: Bool) -> WindowGroup? {
        guard let siblings = group.parent?.children, let index = siblings.firstIndex(where: { $0 === group }) else {
            return nil
        }
        let other = next ? index + 1 : index - 1
        return siblings.indices.contains(other) ? siblings[other] : nil
    }

    /// SendWindowGroupBehind: behind a sibling, or behind all of them for
    /// nil. paramErr for a group of another parent.
    public func send(_ group: WindowGroup, behind other: WindowGroup?) throws(ToolboxStatus) {
        guard let parent = group.parent else { throw ToolboxStatus(WindowStatus.parameter) }
        if let other, other.parent !== parent || other === group { throw ToolboxStatus(WindowStatus.parameter) }
        parent.children.removeAll { $0 === group }
        if let other, let index = parent.children.firstIndex(where: { $0 === other }) {
            parent.children.insert(group, at: index + 1)
        } else {
            parent.children.append(group)
        }
    }

    /// The windows in a group, front to back as `ordered` lists every
    /// window: with `recurse`, those of the groups within it too, and with
    /// `visibleOnly`, only those shown.
    public func windows(in group: WindowGroup, from ordered: [WindowModel], recurse: Bool, visibleOnly: Bool) -> [WindowModel] {
        ordered.filter { model in
            let member = self.group(ofWindow: model.address, windowClass: model.window.windowClass)
            return (member === group || recurse && member.isWithin(group)) && (!visibleOnly || model.window.isVisible)
        }
    }

    /// The groups within a group, depth first, front to back.
    public func groups(in group: WindowGroup) -> [WindowGroup] {
        group.children.flatMap { [$0] + groups(in: $0) }
    }

    private func detach(_ group: WindowGroup) {
        group.parent?.children.removeAll { $0 === group }
        group.parent = nil
    }

    private func adopt(_ group: WindowGroup, into parent: WindowGroup) {
        detach(group)
        group.parent = parent
        parent.children.insert(group, at: 0)
    }
}

/// PinRect: a point moved into a rectangle, its right and bottom edges
/// excluded, as (v << 16) | h.
public func pinned(_ point: Point, in rect: Rect) -> Int32 {
    let h = min(max(point.h, rect.left), max(rect.left, rect.right - 1))
    let v = min(max(point.v, rect.top), max(rect.top, rect.bottom - 1))
    return Int32(bitPattern: UInt32(UInt16(bitPattern: v)) << 16 | UInt32(UInt16(bitPattern: h)))
}
