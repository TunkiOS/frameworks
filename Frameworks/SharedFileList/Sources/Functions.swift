import Foundation
import SharedFileListPrivate

// The C functions. References are the objects of Objects.swift, and the two places an item can be put at, first
// and last, are the addresses 1 and 2, which are no objects.

@_silgen_name("CFURLCreateFromFSRef")
private func urlFromFileReference(_ allocator: CFAllocator?, _ reference: UnsafeRawPointer) -> Unmanaged<NSURL>?

@_silgen_name("CFURLGetFSRef")
private func fileReference(_ url: NSURL, _ reference: UnsafeMutableRawPointer) -> UInt8

/// The status for a file that is not there.
private let fileNotFound: Int32 = -43

/// The item an address is, and nothing for no address and for the two places.
private func item(_ pointer: UnsafeRawPointer?) -> SharedItem? {
    guard let pointer, UInt(bitPattern: pointer) > 2 else { return nil }
    return Unmanaged<SharedItem>.fromOpaque(pointer).takeUnretainedValue()
}

/// The place an address means in a list: first, last, or after one of the list's items. No address means last.
private func position(_ pointer: UnsafeRawPointer?, in list: SharedList) -> Position? {
    switch UInt(bitPattern: pointer) {
    case 1: return .first
    case 0, 2: return .last
    default:
        guard let item = item(pointer), list.holds(item) else { return nil }
        return .after(item.id)
    }
}

private func observer(_ loop: CFRunLoop, _ mode: NSString, _ callback: UnsafeRawPointer, _ context: UnsafeMutableRawPointer?) -> Observer {
    Observer(runLoop: UInt(bitPattern: Unmanaged.passUnretained(loop).toOpaque()), mode: mode as String,
             callback: UInt(bitPattern: callback), context: UInt(bitPattern: context))
}

// MARK: Types

/// The Core Foundation type of a list.
@_cdecl("LSSharedFileListGetTypeID")
public func listTypeID() -> CFTypeID { ObjectType.list }

/// The Core Foundation type of an item.
@_cdecl("LSSharedFileListItemGetTypeID")
public func itemTypeID() -> CFTypeID { ObjectType.item }

// MARK: Lists

/// The list of a name. The allocator and the options are not used.
// QUIRK: asking twice for one name answers the same object, retained once more, and a name that is not one of
// the system's still answers a list. Observed on macOS 27.0 by comparing the references of two calls for each
// of the system's names and for a made-up one. Pinned by TestLists in Tests/main.m.
@_cdecl("LSSharedFileListCreate")
public func createList(_ allocator: CFAllocator?, _ type: NSString?, _ options: AnyObject?) -> Unmanaged<AnyObject>? {
    guard let type else { return nil }
    return .passRetained(SharedList.named(type as String) as AnyObject)
}

/// Takes the rights to change a list that needs them. No list here does, so there is nothing to take.
@_cdecl("LSSharedFileListSetAuthorization")
public func setAuthorization(_ reference: AnyObject?, _ authorization: OpaquePointer?) -> Int32 {
    let list = reference as? SharedList
    return (list == nil ? Status.badArgument : .done).rawValue
}

/// Has a function called on a run loop, in a mode, after each change to a list's items.
@_cdecl("LSSharedFileListAddObserver")
public func addObserver(_ reference: AnyObject?, _ loop: CFRunLoop?, _ mode: NSString?, _ callback: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?) {
    let list = reference as? SharedList
    guard let list, let loop, let mode, let callback else { return }
    list.addObserver(observer(loop, mode, callback, context), on: loop)
}

/// Ends the registration made with the same run loop, mode, function and context.
@_cdecl("LSSharedFileListRemoveObserver")
public func removeObserver(_ reference: AnyObject?, _ loop: CFRunLoop?, _ mode: NSString?, _ callback: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?) {
    let list = reference as? SharedList
    guard let list, let loop, let mode, let callback else { return }
    list.removeObserver(observer(loop, mode, callback, context))
}

/// A number that is different after every change to a list's items.
@_cdecl("LSSharedFileListGetSeedValue")
public func seedValue(_ reference: AnyObject?) -> UInt32 {
    let list = reference as? SharedList
    guard let list else { return 0 }
    return locked { list.items.seed }
}

/// A property of a list, retained: the most items it keeps, or whatever was set under the name.
@_cdecl("LSSharedFileListCopyProperty")
public func copyListProperty(_ reference: AnyObject?, _ name: NSString?) -> Unmanaged<AnyObject>? {
    let list = reference as? SharedList
    guard let list, let name else { return nil }
    return list.property(name as String).map(Unmanaged.passRetained)
}

/// Sets a property of a list, or takes it away with no value. A smaller bound drops items from the end.
@_cdecl("LSSharedFileListSetProperty")
public func setListProperty(_ reference: AnyObject?, _ name: NSString?, _ value: AnyObject?) -> Int32 {
    let list = reference as? SharedList
    guard let list, let name else { return Status.badArgument.rawValue }
    list.setProperty(name as String, value)
    return Status.done.rawValue
}

/// The items of a list now, first to last, in a new array, with the list's seed of that moment.
@_cdecl("LSSharedFileListCopySnapshot")
public func copySnapshot(_ reference: AnyObject?, _ seed: UnsafeMutablePointer<UInt32>?) -> Unmanaged<NSArray>? {
    let list = reference as? SharedList
    guard let list else {
        seed?.pointee = 0
        return nil
    }
    return locked {
        seed?.pointee = list.items.seed
        return .passRetained(list.items.entries.map(\.payload) as NSArray)
    }
}

// MARK: Changing a list

private func insert(_ url: NSURL, into list: SharedList, after: UnsafeRawPointer?, name: NSString?, icon: UnsafeMutableRawPointer?,
                    set: NSDictionary?, clear: NSArray?) -> Unmanaged<AnyObject>? {
    locked {
        guard let place = position(after, in: list) else { return nil }
        let key = url.absoluteString ?? ""
        let item = list.item(forKey: key) ?? SharedItem(url: url)
        guard let done = list.change({ $0.insert(key: key, payload: item, at: place) }) else { return nil }
        item.id = done.id
        if let name { item.name = name as String }
        if let icon { item.icon = icon }
        for case let (name as String, value) in set ?? [:] { item.properties[name] = value as AnyObject }
        for case let name as String in clear ?? [] { item.properties[name] = nil }
        return .passRetained(item as AnyObject)
    }
}

/// Puts an address in a list after an item, or first or last, and answers its item, retained. An address the
/// list already has keeps its item, which moves; a bounded list then drops items from its end.
@_cdecl("LSSharedFileListInsertItemURL")
public func insertURL(_ reference: AnyObject?, _ after: UnsafeRawPointer?, _ name: NSString?, _ icon: UnsafeMutableRawPointer?, _ url: NSURL?,
                      _ set: NSDictionary?, _ clear: NSArray?) -> Unmanaged<AnyObject>? {
    let list = reference as? SharedList
    guard let list, let url else { return nil }
    return insert(url, into: list, after: after, name: name, icon: icon, set: set, clear: clear)
}

/// Puts a file in a list as `LSSharedFileListInsertItemURL` does, from a file reference that Core Foundation
/// turns into an address. Nothing when it can't.
@_cdecl("LSSharedFileListInsertItemFSRef")
public func insertFileReference(_ reference: AnyObject?, _ after: UnsafeRawPointer?, _ name: NSString?, _ icon: UnsafeMutableRawPointer?,
                                _ file: UnsafeRawPointer?, _ set: NSDictionary?, _ clear: NSArray?) -> Unmanaged<AnyObject>? {
    let list = reference as? SharedList
    guard let list, let file, let url = urlFromFileReference(nil, file)?.takeRetainedValue() else { return nil }
    return insert(url, into: list, after: after, name: name, icon: icon, set: set, clear: clear)
}

/// Moves an item of a list after another, or first or last.
@_cdecl("LSSharedFileListItemMove")
public func moveItem(_ reference: AnyObject?, _ moved: UnsafeRawPointer?, _ after: UnsafeRawPointer?) -> Int32 {
    let list = reference as? SharedList
    return locked {
        guard let list, let moved = item(moved), list.holds(moved), let place = position(after, in: list),
              list.change({ $0.move(moved.id, to: place) }) else { return Status.badArgument.rawValue }
        return Status.done.rawValue
    }
}

/// Takes an item out of its list. The reference stays good for as long as it is retained.
@_cdecl("LSSharedFileListItemRemove")
public func removeItem(_ reference: AnyObject?, _ removed: UnsafeRawPointer?) -> Int32 {
    let list = reference as? SharedList
    return locked {
        guard let list, let removed = item(removed), list.holds(removed), list.change({ $0.remove(removed.id) }) else {
            return Status.badArgument.rawValue
        }
        return Status.done.rawValue
    }
}

/// Takes every item out of a list.
@_cdecl("LSSharedFileListRemoveAllItems")
public func removeAllItems(_ reference: AnyObject?) -> Int32 {
    let list = reference as? SharedList
    guard let list else { return Status.badArgument.rawValue }
    _ = list.change { $0.removeAll() }
    return Status.done.rawValue
}

// MARK: Items

/// The number that tells an item from the others of its list.
@_cdecl("LSSharedFileListItemGetID")
public func itemID(_ pointer: UnsafeRawPointer?) -> UInt32 {
    locked { item(pointer)?.id ?? 0 }
}

/// The icon an item was put in with, as it was given, or nothing. No icon is made for an item that has none.
@_cdecl("LSSharedFileListItemCopyIconRef")
public func copyIcon(_ pointer: UnsafeRawPointer?) -> UnsafeMutableRawPointer? {
    locked { item(pointer)?.icon }
}

/// The name an item is shown under, retained: the one it was given, else the last part of its address.
@_cdecl("LSSharedFileListItemCopyDisplayName")
public func copyDisplayName(_ pointer: UnsafeRawPointer?) -> Unmanaged<NSString>? {
    locked { item(pointer).map { .passRetained($0.shownName as NSString) } }
}

/// An item's address and, when asked, the file reference Core Foundation has for it. The flags are not used,
/// since nothing here mounts a volume or asks the user anything.
@_cdecl("LSSharedFileListItemResolve")
public func resolveItem(_ pointer: UnsafeRawPointer?, _ flags: UInt32, _ url: UnsafeMutablePointer<Unmanaged<NSURL>?>?,
                        _ reference: UnsafeMutableRawPointer?) -> Int32 {
    guard let address = locked({ item(pointer)?.url }) else { return Status.badArgument.rawValue }
    if let reference, fileReference(address, reference) == 0 { return fileNotFound }
    url?.pointee = .passRetained(address)
    return Status.done.rawValue
}

/// An item's address, retained. No error is made, since the address is kept as it was put in.
@_cdecl("LSSharedFileListItemCopyResolvedURL")
public func copyResolvedURL(_ pointer: UnsafeRawPointer?, _ flags: UInt32, _ error: UnsafeMutablePointer<Unmanaged<CFError>?>?) -> Unmanaged<NSURL>? {
    error?.pointee = nil
    return locked { item(pointer).map { .passRetained($0.url) } }
}

/// A property of an item, retained, or nothing when none was set under the name.
@_cdecl("LSSharedFileListItemCopyProperty")
public func copyItemProperty(_ pointer: UnsafeRawPointer?, _ name: NSString?) -> Unmanaged<AnyObject>? {
    guard let name else { return nil }
    return locked { item(pointer)?.properties[name as String].map(Unmanaged.passRetained) }
}

/// Sets a property of an item.
@_cdecl("LSSharedFileListItemSetProperty")
public func setItemProperty(_ pointer: UnsafeRawPointer?, _ name: NSString?, _ value: AnyObject?) -> Int32 {
    locked {
        guard let item = item(pointer), let name else { return Status.badArgument.rawValue }
        item.properties[name as String] = value
        return Status.done.rawValue
    }
}
