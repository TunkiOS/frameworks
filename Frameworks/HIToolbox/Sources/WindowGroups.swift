// Window groups in the 32-bit HIToolbox, off Apple platforms: each
// WindowGroupRef is the address of HIToolboxPrivate's WindowGroup, which
// WindowGroupList keeps. These functions convert arguments and keep what
// only C has: the group's name, a Core Foundation string.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import CoreFoundation
import GraphiteWindows
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50
private let invalidGroup = WindowStatus.groupInvalid

private var groups: WindowGroupList { WindowGroupList.shared }

private func group(_ pointer: OpaquePointer?) -> WindowGroup? {
    pointer.flatMap { groups.group(at: UInt(bitPattern: UnsafeRawPointer($0))) }
}

private func groupPointer(_ group: WindowGroup?) -> OpaquePointer? {
    group.flatMap { OpaquePointer(bitPattern: $0.address) }
}

private func with(_ pointer: OpaquePointer?, _ body: (WindowGroup) -> Int32) -> Int32 {
    guard let found = group(pointer) else { return invalidGroup }
    return body(found)
}

/// The group a window is in.
func windowGroup(of model: WindowModel) -> WindowGroup {
    groups.group(ofWindow: model.address, windowClass: model.window.windowClass)
}

// MARK: Making and keeping groups

@c(CreateWindowGroup)
public func createWindowGroup(_ attributes: UInt32, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = groupPointer(groups.make(attributes: attributes))
    return noError
}

@c(RetainWindowGroup)
public func retainWindowGroup(_ pointer: OpaquePointer?) -> Int32 {
    with(pointer) { found in
        groups.retain(found)
        return noError
    }
}

@c(ReleaseWindowGroup)
public func releaseWindowGroup(_ pointer: OpaquePointer?) -> Int32 {
    with(pointer) { found in
        let name = found.name
        if groups.release(found), name != 0 { release(name) }
        return noError
    }
}

@c(GetWindowGroupRetainCount)
public func getWindowGroupRetainCount(_ pointer: OpaquePointer?) -> UInt {
    group(pointer).map { UInt($0.retainCount) } ?? 0
}

@c(GetWindowGroupOfClass)
public func getWindowGroupOfClass(_ windowClass: UInt32) -> OpaquePointer? {
    // kAllWindowClasses names the root.
    if windowClass == 0xFFFF_FFFF { return groupPointer(groups.root) }
    return GraphiteWindows.WindowClass(rawValue: windowClass).flatMap { groupPointer(groups.group(of: $0)) }
}

// MARK: Attributes, levels, names and owners

@c(GetWindowGroupAttributes)
public func getWindowGroupAttributes(_ pointer: OpaquePointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    with(pointer) { found in
        guard let output else { return parameterError }
        output.pointee = found.attributes
        return noError
    }
}

@c(ChangeWindowGroupAttributes)
public func changeWindowGroupAttributes(_ pointer: OpaquePointer?, _ set: UInt32, _ clear: UInt32) -> Int32 {
    with(pointer) { found in
        found.attributes = found.attributes & ~clear | set
        return noError
    }
}

@c(SetWindowGroupLevel)
public func setWindowGroupLevel(_ pointer: OpaquePointer?, _ level: Int32) -> Int32 {
    with(pointer) { found in
        found.level = level
        return noError
    }
}

@c(GetWindowGroupLevel)
public func getWindowGroupLevel(_ pointer: OpaquePointer?, _ output: UnsafeMutablePointer<Int32>?) -> Int32 {
    with(pointer) { found in
        guard let output else { return parameterError }
        output.pointee = found.level
        return noError
    }
}

/// The level types: kWindowGroupLevelActive (1), Inactive (2) and
/// Promoted (3). A type never set has the active level.
@c(SetWindowGroupLevelOfType)
public func setWindowGroupLevelOfType(_ pointer: OpaquePointer?, _ type: UInt32, _ level: Int32) -> Int32 {
    with(pointer) { found in
        switch type {
        case 1: found.level = level
        case 2, 3: found.otherLevels[type] = level
        default: return parameterError
        }
        return noError
    }
}

@c(GetWindowGroupLevelOfType)
public func getWindowGroupLevelOfType(_ pointer: OpaquePointer?, _ type: UInt32, _ output: UnsafeMutablePointer<Int32>?) -> Int32 {
    with(pointer) { found in
        guard let output, (1...3).contains(type) else { return parameterError }
        output.pointee = type == 1 ? found.level : found.otherLevels[type] ?? found.level
        return noError
    }
}

@c(SetWindowGroupName)
public func setWindowGroupName(_ pointer: OpaquePointer?, _ name: UnsafeRawPointer?) -> Int32 {
    with(pointer) { found in
        let address = UInt(bitPattern: name)
        if address != 0 { retain(address) }
        if found.name != 0 { release(found.name) }
        found.name = address
        return noError
    }
}

@c(CopyWindowGroupName)
public func copyWindowGroupName(_ pointer: OpaquePointer?, _ output: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    with(pointer) { found in
        guard let output else { return parameterError }
        if found.name != 0 { retain(found.name) }
        output.pointee = UnsafeMutableRawPointer(bitPattern: found.name)
        return noError
    }
}

@c(SetWindowGroupOwner)
public func setWindowGroupOwner(_ pointer: OpaquePointer?, _ window: OpaquePointer?) -> Int32 {
    with(pointer) { found in
        if window != nil, windowModel(window) == nil { return WindowStatus.invalidWindow }
        found.owner = UInt(bitPattern: window.map { UnsafeRawPointer($0) })
        return noError
    }
}

@c(GetWindowGroupOwner)
public func getWindowGroupOwner(_ pointer: OpaquePointer?) -> OpaquePointer? {
    group(pointer).flatMap { OpaquePointer(bitPattern: $0.owner) }
}

// MARK: The tree of groups

@c(SetWindowGroupParent)
public func setWindowGroupParent(_ pointer: OpaquePointer?, _ parent: OpaquePointer?) -> Int32 {
    with(pointer) { found in
        guard let into = group(parent) else { return invalidGroup }
        do throws(ToolboxStatus) { try groups.setParent(into, of: found) } catch { return error.status }
        return noError
    }
}

@c(GetWindowGroupParent)
public func getWindowGroupParent(_ pointer: OpaquePointer?) -> OpaquePointer? {
    group(pointer).flatMap { groupPointer($0.parent) }
}

@c(GetWindowGroupSibling)
public func getWindowGroupSibling(_ pointer: OpaquePointer?, _ next: UInt8) -> OpaquePointer? {
    group(pointer).flatMap { groupPointer(groups.sibling(of: $0, next: next != 0)) }
}

@c(SendWindowGroupBehind)
public func sendWindowGroupBehind(_ pointer: OpaquePointer?, _ behind: OpaquePointer?) -> Int32 {
    with(pointer) { found in
        let other = group(behind)
        if behind != nil, other == nil { return invalidGroup }
        do throws(ToolboxStatus) { try groups.send(found, behind: other) } catch { return error.status }
        return noError
    }
}

// MARK: Windows and groups

@c(SetWindowGroup)
public func setWindowGroup(_ window: OpaquePointer?, _ pointer: OpaquePointer?) -> Int32 {
    guard let model = windowModel(window) else { return WindowStatus.invalidWindow }
    guard let found = group(pointer) else { return invalidGroup }
    groups.setGroup(found.windowClass == model.window.windowClass ? nil : found, ofWindow: model.address)
    return noError
}

@c(GetWindowGroup)
public func getWindowGroup(_ window: OpaquePointer?) -> OpaquePointer? {
    windowModel(window).flatMap { groupPointer(windowGroup(of: $0)) }
}

@c(IsWindowContainedInGroup)
public func isWindowContainedInGroup(_ window: OpaquePointer?, _ pointer: OpaquePointer?) -> UInt8 {
    guard let model = windowModel(window), let found = group(pointer) else { return 0 }
    return windowGroup(of: model).isWithin(found) ? 1 : 0
}

/// The options: kWindowGroupContentsReturnWindows (1), Recurse (2) and
/// VisibleWindows (4). Without the first the contents are groups.
private func contents(of found: WindowGroup, _ options: UInt32) -> [UInt] {
    let recurse = options & 2 != 0
    if options & 1 != 0 {
        return groups.windows(in: found, from: WindowList.shared.ordered, recurse: recurse, visibleOnly: options & 4 != 0)
            .map(\.address)
    }
    return (recurse ? groups.groups(in: found) : found.children).map(\.address)
}

@c(CountWindowGroupContents)
public func countWindowGroupContents(_ pointer: OpaquePointer?, _ options: UInt32) -> UInt {
    group(pointer).map { UInt(contents(of: $0, options).count) } ?? 0
}

@c(GetWindowGroupContents)
public func getWindowGroupContents(_ pointer: OpaquePointer?, _ options: UInt32, _ allowed: UInt,
                                   _ count: UnsafeMutablePointer<UInt>?, _ items: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    with(pointer) { found in
        let list = contents(of: found, options).prefix(Int(allowed))
        if let items { for (index, address) in list.enumerated() { items[index] = UnsafeMutableRawPointer(bitPattern: address) } }
        count?.pointee = UInt(list.count)
        return noError
    }
}

/// GetIndexedWindow: the window at an index, from 1, of a group's windows
/// (every window's for NULL).
@c(GetIndexedWindow)
public func getIndexedWindow(_ pointer: OpaquePointer?, _ index: UInt, _ options: UInt32,
                             _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output else { return parameterError }
    guard let found = pointer == nil ? groups.root : group(pointer) else { return invalidGroup }
    let windows = contents(of: found, options | 1 | (pointer == nil ? 2 : 0))
    guard index >= 1, Int(index) <= windows.count else { return parameterError }
    output.pointee = OpaquePointer(bitPattern: windows[Int(index) - 1])
    return noError
}

@c(GetWindowIndex)
public func getWindowIndex(_ window: OpaquePointer?, _ start: OpaquePointer?, _ options: UInt32,
                           _ output: UnsafeMutablePointer<UInt>?) -> Int32 {
    guard let model = windowModel(window) else { return WindowStatus.invalidWindow }
    guard let output else { return parameterError }
    guard let found = start == nil ? groups.root : group(start) else { return invalidGroup }
    let windows = contents(of: found, options | 1 | (start == nil ? 2 : 0))
    guard let index = windows.firstIndex(of: model.address) else { return WindowStatus.windowNotFound }
    output.pointee = UInt(index + 1)
    return noError
}

#endif
