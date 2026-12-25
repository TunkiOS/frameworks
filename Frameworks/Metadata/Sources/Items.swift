import Foundation
import MetadataPrivate

// The C functions for items. An item's attributes are read from the file system each time they are asked for.

/// The Core Foundation type of an item.
@_cdecl("MDItemGetTypeID")
public func itemTypeID() -> CFTypeID { ObjectType.item }

/// The item of the file at a path, retained, or nothing when no file is there.
@_cdecl("MDItemCreate")
public func createItem(_ allocator: CFAllocator?, _ path: NSString?) -> Unmanaged<AnyObject>? {
    guard let path else { return nil }
    return Item.file(path as String).map { .passRetained($0) }
}

/// The item of an address, retained: a file that is there, or an address that is no file. Nothing for a file
/// that is not there.
@_cdecl("MDItemCreateWithURL")
public func createItem(_ allocator: CFAllocator?, url: NSURL?) -> Unmanaged<AnyObject>? {
    guard let url else { return nil }
    guard url.isFileURL else { return .passRetained(Item.elsewhere()) }
    return url.path.flatMap(Item.file).map { .passRetained($0) }
}

/// The items of several addresses in a new array, with a null where an address has none.
@_cdecl("MDItemsCreateWithURLs")
public func createItems(_ allocator: CFAllocator?, _ urls: NSArray?) -> Unmanaged<NSArray>? {
    guard let urls else { return nil }
    let items: [AnyObject] = urls.map { entry in
        guard let url = entry as? NSURL else { return NSNull() }
        if !url.isFileURL { return Item.elsewhere() }
        return url.path.flatMap(Item.file) ?? NSNull()
    }
    return .passRetained(items as NSArray)
}

/// The value of one attribute of an item, retained, or nothing when the item has none for the name.
@_cdecl("MDItemCopyAttribute")
public func copyAttribute(_ reference: AnyObject?, _ name: NSString?) -> Unmanaged<AnyObject>? {
    guard let item = reference as? Item, let name else { return nil }
    return item.facts?.value(of: name as String).map { .passRetained(object($0)) }
}

private func attributes(of item: Item, named names: NSArray) -> NSDictionary {
    let result = NSMutableDictionary()
    guard let facts = item.facts else { return result }
    for case let name as String in names {
        if let value = facts.value(of: name) { result[name] = object(value) }
    }
    return result
}

/// The values of several attributes of an item, in a new dictionary that leaves out the names with no value.
@_cdecl("MDItemCopyAttributes")
public func copyAttributes(_ reference: AnyObject?, _ names: NSArray?) -> Unmanaged<NSDictionary>? {
    guard let item = reference as? Item, let names else { return nil }
    return .passRetained(attributes(of: item, named: names))
}

/// The names of the attributes an item has, in a new array: for a file, the ones of the file system.
@_cdecl("MDItemCopyAttributeNames")
public func copyAttributeNames(_ reference: AnyObject?) -> Unmanaged<NSArray>? {
    guard let item = reference as? Item else { return nil }
    return .passRetained((item.facts?.listedAttributes.map(\.name) ?? []) as NSArray)
}

/// The values of several attributes of several items: a new array with a dictionary for each item, which
/// leaves out the names with no value.
// QUIRK: each row is a dictionary by name, not a list of values in the order of the names. Observed on
// macOS 27.0 for two files and three names, one of them unknown. Pinned by TestItems in Tests/main.m.
@_cdecl("MDItemsCopyAttributes")
public func copyAttributes(ofItems items: NSArray?, _ names: NSArray?) -> Unmanaged<NSArray>? {
    guard let items, let names else { return nil }
    let rows: [AnyObject] = items.map { entry in
        (entry as? Item).map { attributes(of: $0, named: names) } ?? NSDictionary()
    }
    return .passRetained(rows as NSArray)
}
