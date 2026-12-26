// The Collection Manager over CarbonCorePrivate's collections: a Collection is a pointer to one of these, which
// adds what a program sees around the items, how many owners the collection has and who hears of its errors.
import CarbonCorePrivate

private typealias FlattenProc = @convention(c) (Int32, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Int16
private typealias ExceptionProc = @convention(c) (UnsafeMutableRawPointer?, Int16) -> Int16

private final class OwnedCollection {
    let items = ItemCollection()
    var owners: Int32 = 1
    var exceptionProc: UnsafeRawPointer?

    static func at(_ pointer: UnsafeMutableRawPointer?) -> OwnedCollection? {
        pointer.map { Unmanaged<OwnedCollection>.fromOpaque($0).takeUnretainedValue() }
    }

    /// What a call ends with. A program's own procedure hears of an error first, and what it answers is what
    /// the call gives.
    func finish(_ status: Int16) -> Int16 {
        guard status != 0, let exceptionProc else { return status }
        return unsafeBitCast(exceptionProc, to: ExceptionProc.self)(Unmanaged.passUnretained(self).toOpaque(), status)
    }

    /// Does something with the item at a position, or ends with an error where there is none.
    func with(_ position: Int?, otherwise error: Int16, _ body: (Int) -> Int16) -> Int16 {
        finish(position.map(body) ?? error)
    }
}

private func with(_ c: UnsafeMutableRawPointer?, _ body: (OwnedCollection) -> Int16) -> Int16 {
    OwnedCollection.at(c).map(body) ?? MemoryStatus.parameter
}

/// Bytes a program gave. QUIRK: with no pointer the item is empty, whatever the size. Observed on macOS 27.0;
/// pinned by TestCollections.
private func given(_ data: UnsafeRawPointer?, _ size: Int32) -> [UInt8] {
    guard let data, size > 0 else { return [] }
    return Array(UnsafeRawBufferPointer(start: data, count: Int(size)))
}

/// Copies an item's bytes, at most as many as the size going in where it is above 0, and gives its whole size.
private func give(_ item: CollectionItem, _ size: UnsafeMutablePointer<Int32>?, _ data: UnsafeMutableRawPointer?) -> Int16 {
    let room = size.map { $0.pointee > 0 ? Int($0.pointee) : item.bytes.count } ?? item.bytes.count
    if let data { item.bytes.withUnsafeBytes { data.copyMemory(from: $0.baseAddress ?? UnsafeRawPointer(data), byteCount: min(room, $0.count)) } }
    size?.pointee = Int32(item.bytes.count)
    return 0
}

/// Makes a handle an item's bytes; without a handle there is nothing to do.
private func give(_ item: CollectionItem, _ handle: Handle?) -> Int16 { handle == nil ? 0 : setHandleBytes(handle, item.bytes) }

// MARK: - Collections

/// A new collection without items, which has one owner.
@_cdecl("NewCollection")
public func NewCollection() -> UnsafeMutableRawPointer? { Unmanaged.passRetained(OwnedCollection()).toOpaque() }

/// Takes one owner from a collection, which goes away with its last.
@_cdecl("DisposeCollection")
public func DisposeCollection(_ c: UnsafeMutableRawPointer?) {
    guard let c, let collection = OwnedCollection.at(c) else { return }
    collection.owners -= 1
    if collection.owners <= 0 { Unmanaged<OwnedCollection>.fromOpaque(c).release() }
}

/// Gives a collection one more owner; the result is the collection itself.
@_cdecl("CloneCollection")
public func CloneCollection(_ c: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? {
    OwnedCollection.at(c)?.owners += 1
    return c
}

/// How many owners a collection has.
@_cdecl("CountCollectionOwners")
public func CountCollectionOwners(_ c: UnsafeMutableRawPointer?) -> Int32 { OwnedCollection.at(c)?.owners ?? 0 }

/// Gives a collection one more owner.
@_cdecl("RetainCollection")
public func RetainCollection(_ c: UnsafeMutableRawPointer?) -> Int32 { CloneCollection(c) == nil ? -50 : 0 }

/// Takes one owner from a collection, which goes away with its last.
@_cdecl("ReleaseCollection")
public func ReleaseCollection(_ c: UnsafeMutableRawPointer?) -> Int32 {
    guard c != nil else { return -50 }
    DisposeCollection(c)
    return 0
}

/// How many owners a collection has.
@_cdecl("GetCollectionRetainCount")
public func GetCollectionRetainCount(_ c: UnsafeMutableRawPointer?) -> UInt { UInt(CountCollectionOwners(c)) }

/// Copies a collection's items and default attributes, but not its exception procedure, over another's, or into a
/// new collection when there is no other. The result is the copy.
@_cdecl("CopyCollection")
public func CopyCollection(_ srcCollection: UnsafeMutableRawPointer?, _ dstCollection: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? {
    guard let source = OwnedCollection.at(srcCollection) else { return nil }
    let copy = dstCollection ?? NewCollection()
    OwnedCollection.at(copy)?.items.copy(source.items)
    return copy
}

/// The attributes a collection gives new items.
@_cdecl("GetCollectionDefaultAttributes")
public func GetCollectionDefaultAttributes(_ c: UnsafeMutableRawPointer?) -> Int32 { Int32(bitPattern: OwnedCollection.at(c)?.items.defaults ?? 0) }

/// Changes some of the attributes a collection gives new items.
@_cdecl("SetCollectionDefaultAttributes")
public func SetCollectionDefaultAttributes(_ c: UnsafeMutableRawPointer?, _ whichAttributes: Int32, _ newAttributes: Int32) {
    OwnedCollection.at(c)?.items.setDefaults(which: UInt32(bitPattern: whichAttributes), to: UInt32(bitPattern: newAttributes))
}

/// The procedure that hears of a collection's errors.
@_cdecl("GetCollectionExceptionProc")
public func GetCollectionExceptionProc(_ c: UnsafeMutableRawPointer?) -> UnsafeRawPointer? { OwnedCollection.at(c)?.exceptionProc }

/// Sets the procedure that hears of a collection's errors and says what the calls that meet them give.
@_cdecl("SetCollectionExceptionProc")
public func SetCollectionExceptionProc(_ c: UnsafeMutableRawPointer?, _ exceptionProc: UnsafeRawPointer?) { OwnedCollection.at(c)?.exceptionProc = exceptionProc }

// MARK: - Counting

/// How many items a collection has.
@_cdecl("CountCollectionItems")
public func CountCollectionItems(_ c: UnsafeMutableRawPointer?) -> Int32 { Int32(OwnedCollection.at(c)?.items.items.count ?? 0) }

/// How many of a collection's items have a tag.
@_cdecl("CountTaggedCollectionItems")
public func CountTaggedCollectionItems(_ c: UnsafeMutableRawPointer?, _ tag: UInt32) -> Int32 { Int32(OwnedCollection.at(c)?.items.count(of: tag) ?? 0) }

/// How many different tags a collection's items have.
@_cdecl("CountCollectionTags")
public func CountCollectionTags(_ c: UnsafeMutableRawPointer?) -> Int32 { Int32(OwnedCollection.at(c)?.items.tags.count ?? 0) }

/// Whether any item of a collection has a tag.
@_cdecl("CollectionTagExists")
public func CollectionTagExists(_ c: UnsafeMutableRawPointer?, _ tag: UInt32) -> UInt8 { CountTaggedCollectionItems(c, tag) > 0 ? 1 : 0 }

/// The tag at a place, from 1, among the different tags of a collection.
@_cdecl("GetIndexedCollectionTag")
public func GetIndexedCollectionTag(_ c: UnsafeMutableRawPointer?, _ tagIndex: Int32, _ tag: UnsafeMutablePointer<UInt32>?) -> Int16 {
    with(c) { collection in
        let tags = collection.items.tags
        guard tagIndex >= 1, Int(tagIndex) <= tags.count else { return collection.finish(CollectionStatus.badIndex) }
        tag?.pointee = tags[Int(tagIndex) - 1]
        return 0
    }
}

// MARK: - Adding and replacing

/// Adds an item with a copy of some bytes, in place of any with the same tag and ID.
@_cdecl("AddCollectionItem")
public func AddCollectionItem(_ c: UnsafeMutableRawPointer?, _ tag: UInt32, _ id: Int32, _ itemSize: Int32, _ itemData: UnsafeRawPointer?) -> Int16 {
    guard itemSize >= 0 else { return MemoryStatus.parameter }
    return with(c) { $0.finish($0.items.add(tag: tag, id: id, bytes: given(itemData, itemSize))) }
}

/// Adds an item with a copy of a handle's bytes, in place of any with the same tag and ID.
@_cdecl("AddCollectionItemHdl")
public func AddCollectionItemHdl(_ aCollection: UnsafeMutableRawPointer?, _ tag: UInt32, _ id: Int32, _ itemData: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    with(aCollection) { $0.finish($0.items.add(tag: tag, id: id, bytes: handleBytes(itemData) ?? [])) }
}

/// Gives the item at an index a copy of some bytes in place of its own.
@_cdecl("ReplaceIndexedCollectionItem")
public func ReplaceIndexedCollectionItem(_ c: UnsafeMutableRawPointer?, _ itemIndex: Int32, _ itemSize: Int32, _ itemData: UnsafeRawPointer?) -> Int16 {
    guard itemSize >= 0 else { return MemoryStatus.parameter }
    return with(c) { collection in
        collection.with(collection.items.position(index: itemIndex), otherwise: CollectionStatus.badIndex) { collection.items.replace(at: $0, bytes: given(itemData, itemSize)) }
    }
}

/// Gives the item at an index a copy of a handle's bytes in place of its own.
@_cdecl("ReplaceIndexedCollectionItemHdl")
public func ReplaceIndexedCollectionItemHdl(_ aCollection: UnsafeMutableRawPointer?, _ itemIndex: Int32, _ itemData: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    with(aCollection) { collection in
        collection.with(collection.items.position(index: itemIndex), otherwise: CollectionStatus.badIndex) { collection.items.replace(at: $0, bytes: handleBytes(itemData) ?? []) }
    }
}

// MARK: - Getting

/// Copies the bytes of the item with a tag and an ID.
@_cdecl("GetCollectionItem")
public func GetCollectionItem(_ c: UnsafeMutableRawPointer?, _ tag: UInt32, _ id: Int32, _ itemSize: UnsafeMutablePointer<Int32>?, _ itemData: UnsafeMutableRawPointer?) -> Int16 {
    with(c) { collection in
        collection.with(collection.items.position(tag: tag, id: id), otherwise: CollectionStatus.notFound) { give(collection.items.items[$0], itemSize, itemData) }
    }
}

/// Makes a handle the bytes of the item with a tag and an ID.
@_cdecl("GetCollectionItemHdl")
public func GetCollectionItemHdl(_ aCollection: UnsafeMutableRawPointer?, _ tag: UInt32, _ id: Int32, _ itemData: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    with(aCollection) { collection in
        collection.with(collection.items.position(tag: tag, id: id), otherwise: CollectionStatus.notFound) { give(collection.items.items[$0], itemData) }
    }
}

/// Copies the bytes of the item at an index.
@_cdecl("GetIndexedCollectionItem")
public func GetIndexedCollectionItem(_ c: UnsafeMutableRawPointer?, _ itemIndex: Int32, _ itemSize: UnsafeMutablePointer<Int32>?, _ itemData: UnsafeMutableRawPointer?) -> Int16 {
    with(c) { collection in
        collection.with(collection.items.position(index: itemIndex), otherwise: CollectionStatus.badIndex) { give(collection.items.items[$0], itemSize, itemData) }
    }
}

/// Makes a handle the bytes of the item at an index.
@_cdecl("GetIndexedCollectionItemHdl")
public func GetIndexedCollectionItemHdl(_ aCollection: UnsafeMutableRawPointer?, _ itemIndex: Int32, _ itemData: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    with(aCollection) { collection in
        collection.with(collection.items.position(index: itemIndex), otherwise: CollectionStatus.badIndex) { give(collection.items.items[$0], itemData) }
    }
}

/// Copies the bytes of the item at a place, from 1, among a tag's.
@_cdecl("GetTaggedCollectionItem")
public func GetTaggedCollectionItem(_ c: UnsafeMutableRawPointer?, _ tag: UInt32, _ whichItem: Int32, _ itemSize: UnsafeMutablePointer<Int32>?, _ itemData: UnsafeMutableRawPointer?) -> Int16 {
    with(c) { collection in
        collection.with(collection.items.position(tag: tag, which: whichItem), otherwise: CollectionStatus.badIndex) { give(collection.items.items[$0], itemSize, itemData) }
    }
}

// MARK: - What is known of an item

/// The index, size and attributes of the item with a tag and an ID.
@_cdecl("GetCollectionItemInfo")
public func GetCollectionItemInfo(_ c: UnsafeMutableRawPointer?, _ tag: UInt32, _ id: Int32, _ itemIndex: UnsafeMutablePointer<Int32>?, _ itemSize: UnsafeMutablePointer<Int32>?, _ attributes: UnsafeMutablePointer<Int32>?) -> Int16 {
    with(c) { collection in
        collection.with(collection.items.position(tag: tag, id: id), otherwise: CollectionStatus.notFound) {
            describe(collection.items, $0, index: itemIndex, size: itemSize, attributes: attributes)
        }
    }
}

/// The tag, ID, size and attributes of the item at an index.
@_cdecl("GetIndexedCollectionItemInfo")
public func GetIndexedCollectionItemInfo(_ c: UnsafeMutableRawPointer?, _ itemIndex: Int32, _ tag: UnsafeMutablePointer<UInt32>?, _ id: UnsafeMutablePointer<Int32>?, _ itemSize: UnsafeMutablePointer<Int32>?, _ attributes: UnsafeMutablePointer<Int32>?) -> Int16 {
    with(c) { collection in
        collection.with(collection.items.position(index: itemIndex), otherwise: CollectionStatus.badIndex) {
            describe(collection.items, $0, tag: tag, id: id, size: itemSize, attributes: attributes)
        }
    }
}

/// The ID, index, size and attributes of the item at a place, from 1, among a tag's.
@_cdecl("GetTaggedCollectionItemInfo")
public func GetTaggedCollectionItemInfo(_ c: UnsafeMutableRawPointer?, _ tag: UInt32, _ whichItem: Int32, _ id: UnsafeMutablePointer<Int32>?, _ itemIndex: UnsafeMutablePointer<Int32>?, _ itemSize: UnsafeMutablePointer<Int32>?, _ attributes: UnsafeMutablePointer<Int32>?) -> Int16 {
    with(c) { collection in
        collection.with(collection.items.position(tag: tag, which: whichItem), otherwise: CollectionStatus.badIndex) {
            describe(collection.items, $0, id: id, index: itemIndex, size: itemSize, attributes: attributes)
        }
    }
}

private func describe(_ items: ItemCollection, _ position: Int, tag: UnsafeMutablePointer<UInt32>? = nil, id: UnsafeMutablePointer<Int32>? = nil, index: UnsafeMutablePointer<Int32>? = nil, size: UnsafeMutablePointer<Int32>?, attributes: UnsafeMutablePointer<Int32>?) -> Int16 {
    let item = items.items[position]
    tag?.pointee = item.tag
    id?.pointee = item.id
    index?.pointee = Int32(position + 1)
    size?.pointee = Int32(item.bytes.count)
    attributes?.pointee = Int32(bitPattern: item.attributes)
    return 0
}

/// Changes some of the attributes of the item with a tag and an ID.
@_cdecl("SetCollectionItemInfo")
public func SetCollectionItemInfo(_ c: UnsafeMutableRawPointer?, _ tag: UInt32, _ id: Int32, _ whichAttributes: Int32, _ newAttributes: Int32) -> Int16 {
    with(c) { collection in
        collection.with(collection.items.position(tag: tag, id: id), otherwise: CollectionStatus.notFound) {
            collection.items.setAttributes(at: $0, which: UInt32(bitPattern: whichAttributes), to: UInt32(bitPattern: newAttributes))
            return 0
        }
    }
}

/// Changes some of the attributes of the item at an index.
@_cdecl("SetIndexedCollectionItemInfo")
public func SetIndexedCollectionItemInfo(_ c: UnsafeMutableRawPointer?, _ itemIndex: Int32, _ whichAttributes: Int32, _ newAttributes: Int32) -> Int16 {
    with(c) { collection in
        collection.with(collection.items.position(index: itemIndex), otherwise: CollectionStatus.badIndex) {
            collection.items.setAttributes(at: $0, which: UInt32(bitPattern: whichAttributes), to: UInt32(bitPattern: newAttributes))
            return 0
        }
    }
}

// MARK: - Removing

/// Removes the item with a tag and an ID.
@_cdecl("RemoveCollectionItem")
public func RemoveCollectionItem(_ c: UnsafeMutableRawPointer?, _ tag: UInt32, _ id: Int32) -> Int16 {
    with(c) { collection in
        collection.with(collection.items.position(tag: tag, id: id), otherwise: CollectionStatus.notFound) { collection.items.remove(at: $0); return 0 }
    }
}

/// Removes the item at an index.
@_cdecl("RemoveIndexedCollectionItem")
public func RemoveIndexedCollectionItem(_ c: UnsafeMutableRawPointer?, _ itemIndex: Int32) -> Int16 {
    with(c) { collection in
        collection.with(collection.items.position(index: itemIndex), otherwise: CollectionStatus.badIndex) { collection.items.remove(at: $0); return 0 }
    }
}

/// Removes every item.
@_cdecl("EmptyCollection")
public func EmptyCollection(_ c: UnsafeMutableRawPointer?) { OwnedCollection.at(c)?.items.empty() }

/// Removes the items whose attributes, of those asked about, are the ones given.
@_cdecl("PurgeCollection")
public func PurgeCollection(_ c: UnsafeMutableRawPointer?, _ whichAttributes: Int32, _ matchingAttributes: Int32) {
    OwnedCollection.at(c)?.items.purge(which: UInt32(bitPattern: whichAttributes), matching: UInt32(bitPattern: matchingAttributes))
}

/// Removes the items with a tag.
@_cdecl("PurgeCollectionTag")
public func PurgeCollectionTag(_ c: UnsafeMutableRawPointer?, _ tag: UInt32) { OwnedCollection.at(c)?.items.purge(tag: tag) }

// MARK: - Flattening

/// Gives a procedure the persistent items of a collection as bytes that can be kept, a piece at a time.
@_cdecl("FlattenCollection")
public func FlattenCollection(_ c: UnsafeMutableRawPointer?, _ flattenProc: UnsafeRawPointer?, _ refCon: UnsafeMutableRawPointer?) -> Int16 {
    let persistent = Int32(bitPattern: ItemCollection.persistent)
    return FlattenPartialCollection(c, flattenProc, refCon, persistent, persistent)
}

/// Gives a procedure, as bytes that can be kept, the items whose attributes, of those asked about, are the ones given.
@_cdecl("FlattenPartialCollection")
public func FlattenPartialCollection(_ c: UnsafeMutableRawPointer?, _ flattenProc: UnsafeRawPointer?, _ refCon: UnsafeMutableRawPointer?, _ whichAttributes: Int32, _ matchingAttributes: Int32) -> Int16 {
    guard let flattenProc else { return MemoryStatus.parameter }
    let write = unsafeBitCast(flattenProc, to: FlattenProc.self)
    return with(c) { collection in
        for var piece in collection.items.flattened(which: UInt32(bitPattern: whichAttributes), matching: UInt32(bitPattern: matchingAttributes)) {
            let status = piece.withUnsafeMutableBytes { write(Int32($0.count), $0.baseAddress, refCon) }
            guard status == 0 else { return collection.finish(status) }
        }
        return 0
    }
}

/// Takes the items of a flattened collection, which a procedure reads a piece at a time, in place of its own.
@_cdecl("UnflattenCollection")
public func UnflattenCollection(_ c: UnsafeMutableRawPointer?, _ flattenProc: UnsafeRawPointer?, _ refCon: UnsafeMutableRawPointer?) -> Int16 {
    guard let flattenProc else { return MemoryStatus.parameter }
    let read = unsafeBitCast(flattenProc, to: FlattenProc.self)
    return with(c) { collection in
        collection.finish(collection.items.unflatten { size in
            var bytes = [UInt8](repeating: 0, count: size)
            let status = bytes.withUnsafeMutableBytes { read(Int32(size), $0.baseAddress, refCon) }
            return (status, bytes)
        })
    }
}

/// Makes a handle the flattened form of a collection's persistent items.
@_cdecl("FlattenCollectionToHdl")
public func FlattenCollectionToHdl(_ aCollection: UnsafeMutableRawPointer?, _ flattened: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    with(aCollection) { $0.finish(setHandleBytes(flattened, Array($0.items.flattened().joined()))) }
}

/// Takes the items of the flattened collection in a handle in place of its own.
@_cdecl("UnflattenCollectionFromHdl")
public func UnflattenCollectionFromHdl(_ aCollection: UnsafeMutableRawPointer?, _ flattened: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    with(aCollection) { collection in
        guard let bytes = handleBytes(flattened) else { return collection.finish(MemError()) }
        return collection.finish(collection.items.unflatten(from: bytes))
    }
}

/// A new collection with the items of a 'cltn' resource; nil when there is no such resource.
@_cdecl("GetNewCollection")
public func GetNewCollection(_ collectionID: Int16) -> UnsafeMutableRawPointer? {
    guard let bytes = handleBytes(GetResource(0x636C_746E, collectionID)) else { return nil }
    let made = OwnedCollection()
    guard made.items.unflatten(from: bytes) == 0 else { return nil }
    return Unmanaged.passRetained(made).toOpaque()
}
