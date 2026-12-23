import CoreMedia
import CoreMediaPrivate
import Foundation

// The errors, whose names Swift doesn't get to see.
private let badArgument = MediaError(-15740), badDictionary = MediaError(-15744), notFound = MediaError(-15746), bufferTooSmall = MediaError(-15748)

/// The object behind CMTagCollectionRef and CMMutableTagCollectionRef.
final class TagCollectionObject: MediaObject {
    var tags: MediaTagSet
    let isMutable: Bool

    init(_ tags: MediaTagSet, isMutable: Bool = false) { (self.tags, self.isMutable) = (tags, isMutable) }

    override class var type: CFTypeID { MediaType.tagCollection }
    override func isEqual(_ other: Any?) -> Bool { (other as? TagCollectionObject)?.tags == tags }
    override var hash: Int { tags.hashValue }
    override var description: String { tags.description }
}

private typealias Out = UnsafeMutablePointer<__CMTagCollection?>
private typealias Test = @convention(c) (__CMTag, UnsafeMutableRawPointer?) -> DarwinBoolean

private func tags(_ collection: AnyObject?) throws(MediaError) -> MediaTagSet {
    guard let collection = object(collection, as: TagCollectionObject.self) else { throw badArgument }
    return collection.tags
}

private func tags(_ first: UnsafePointer<__CMTag>?, _ count: Int) throws(MediaError) -> [MediaTag] {
    if count == 0 { return [] }
    guard let first, count > 0 else { throw badArgument }
    return UnsafeBufferPointer(start: first, count: count).map { MediaTag($0) }
}

private func change(_ collection: AnyObject?, _ body: (inout MediaTagSet) throws(MediaError) -> Void) -> OSStatus {
    guard let collection = object(collection, as: TagCollectionObject.self), collection.isMutable else { return badArgument.code }
    return status { () throws(MediaError) in try body(&collection.tags) }
}

/// Makes a collection of two others, either of which can be missing.
private func combine(_ first: AnyObject?, _ second: AnyObject?, _ out: Out, _ body: (MediaTagSet, MediaTagSet) -> MediaTagSet) -> OSStatus {
    create(out, missing: badArgument) { () throws(MediaError) in
        TagCollectionObject(body((try? tags(first)) ?? MediaTagSet(), (try? tags(second)) ?? MediaTagSet()))
    }
}

/// Writes tags as far as there is room.
private func write(_ tags: [MediaTag], to buffer: UnsafeMutablePointer<__CMTag>, _ size: Int, _ count: UnsafeMutablePointer<Int>?) -> OSStatus {
    count?.pointee = 0
    if isMissing(buffer) || size < 0 { return badArgument.code }
    for (index, tag) in tags.prefix(size).enumerated() { buffer[index] = tag.native }
    count?.pointee = min(tags.count, size)
    return size < tags.count ? bufferTooSmall.code : noError
}

@_cdecl("CMTagCollectionGetTypeID")
public func CMTagCollectionGetTypeID() -> CFTypeID { MediaType.tagCollection }

// MARK: - Making collections

@_cdecl("CMTagCollectionCreate") @implementation
public func __CMTagCollectionCreate(_ allocator: CFAllocator?, _ tagList: UnsafePointer<__CMTag>?, _ tagCount: CMItemCount,
                                    _ newCollectionOut: UnsafeMutablePointer<__CMTagCollection?>) -> OSStatus {
    create(newCollectionOut, missing: badArgument) { () throws(MediaError) in TagCollectionObject(MediaTagSet(try tags(tagList, tagCount))) }
}

@_cdecl("CMTagCollectionCreateMutable")
public func CMTagCollectionCreateMutable(_ allocator: CFAllocator?, _ capacity: CFIndex,
                                           _ newMutableCollectionOut: UnsafeMutablePointer<AnyObject?>) -> OSStatus {
    create(newMutableCollectionOut, missing: badArgument) { () throws(MediaError) in TagCollectionObject(MediaTagSet(), isMutable: true) }
}

@_cdecl("CMTagCollectionCreateCopy") @implementation
public func __CMTagCollectionCreateCopy(_ tagCollection: __CMTagCollection, _ allocator: CFAllocator?,
                                        _ newCollectionCopyOut: UnsafeMutablePointer<__CMTagCollection?>) -> OSStatus {
    create(newCollectionCopyOut, missing: badArgument) { () throws(MediaError) in TagCollectionObject(try tags(tagCollection)) }
}

@_cdecl("CMTagCollectionCreateMutableCopy")
public func CMTagCollectionCreateMutableCopy(_ tagCollection: __CMTagCollection, _ allocator: CFAllocator?,
                                               _ newMutableCollectionCopyOut: UnsafeMutablePointer<AnyObject?>) -> OSStatus {
    create(newMutableCollectionCopyOut, missing: badArgument) { () throws(MediaError) in
        TagCollectionObject(try tags(tagCollection), isMutable: true)
    }
}

@_cdecl("CMTagCollectionCopyTagsOfCategories")
public func CMTagCollectionCopyTagsOfCategories(_ allocator: CFAllocator?, _ tagCollection: __CMTagCollection,
                                                _ categories: UnsafePointer<__CMTagCategory>, _ categoriesCount: CMItemCount,
                                                _ collectionWithTagsOfCategories: UnsafeMutablePointer<__CMTagCollection?>) -> OSStatus {
    create(collectionWithTagsOfCategories, missing: badArgument) { () throws(MediaError) in
        let wanted = categoriesCount > 0 ? UnsafeBufferPointer(start: categories, count: categoriesCount).map(\.rawValue) : []
        return TagCollectionObject(MediaTagSet(try tags(tagCollection).tags.filter { wanted.contains($0.category) }))
    }
}

@_cdecl("CMTagCollectionCreateIntersection")
public func CMTagCollectionCreateIntersection(_ tagCollection1: __CMTagCollection?, _ tagCollection2: __CMTagCollection?,
                                              _ tagCollectionOut: UnsafeMutablePointer<__CMTagCollection?>) -> OSStatus {
    combine(tagCollection1, tagCollection2, tagCollectionOut) { $0.intersection($1) }
}

@_cdecl("CMTagCollectionCreateUnion")
public func CMTagCollectionCreateUnion(_ tagCollection1: __CMTagCollection?, _ tagCollection2: __CMTagCollection?,
                                       _ tagCollectionOut: UnsafeMutablePointer<__CMTagCollection?>) -> OSStatus {
    combine(tagCollection1, tagCollection2, tagCollectionOut) { $0.union($1) }
}

@_cdecl("CMTagCollectionCreateDifference")
public func CMTagCollectionCreateDifference(_ tagCollectionMinuend: __CMTagCollection?, _ tagCollectionSubtrahend: __CMTagCollection?,
                                            _ tagCollectionOut: UnsafeMutablePointer<__CMTagCollection?>) -> OSStatus {
    combine(tagCollectionMinuend, tagCollectionSubtrahend, tagCollectionOut) { $0.subtracting($1) }
}

@_cdecl("CMTagCollectionCreateExclusiveOr")
public func CMTagCollectionCreateExclusiveOr(_ tagCollection1: __CMTagCollection?, _ tagCollection2: __CMTagCollection?,
                                             _ tagCollectionOut: UnsafeMutablePointer<__CMTagCollection?>) -> OSStatus {
    combine(tagCollection1, tagCollection2, tagCollectionOut) { $0.symmetricDifference($1) }
}

// MARK: - Other forms

// An object that Swift returns as it is would be autoreleased, and the caller owns this one.
@_cdecl("CMTagCollectionCopyDescription")
public func copyDescription(_ allocator: CFAllocator?, _ tagCollection: AnyObject?) -> Unmanaged<CFString>? {
    (try? tags(tagCollection)).map { copied($0.description) }
}

@_cdecl("CMTagCollectionCopyAsDictionary")
public func CMTagCollectionCopyAsDictionary(_ tagCollection: __CMTagCollection?, _ allocator: CFAllocator?) -> Unmanaged<CFDictionary>? {
    (try? tags(tagCollection)).map { copied([tagsKey: $0.tags.map(\.dictionary)] as NSDictionary) }
}

@_cdecl("CMTagCollectionCreateFromDictionary")
public func CMTagCollectionCreateFromDictionary(_ dict: CFDictionary, _ allocator: CFAllocator?,
                                                _ newCollectionOut: UnsafeMutablePointer<__CMTagCollection?>) -> OSStatus {
    create(newCollectionOut, missing: badArgument) { () throws(MediaError) in
        guard let list = object(dict, as: NSDictionary.self)?[tagsKey] as? NSArray else { throw badDictionary }
        let found = list.compactMap { MediaTag($0 as? NSDictionary) }
        guard found.count == list.count else { throw badDictionary }
        return TagCollectionObject(MediaTagSet(found))
    }
}

@_cdecl("CMTagCollectionCopyAsData")
public func CMTagCollectionCopyAsData(_ tagCollection: __CMTagCollection?, _ allocator: CFAllocator?) -> Unmanaged<CFData>? {
    (try? tags(tagCollection)).map { copied(Data($0.bytes) as NSData) }
}

@_cdecl("CMTagCollectionCreateFromData")
public func CMTagCollectionCreateFromData(_ data: CFData, _ allocator: CFAllocator?,
                                          _ newCollectionOut: UnsafeMutablePointer<__CMTagCollection?>) -> OSStatus {
    create(newCollectionOut, missing: badArgument) { () throws(MediaError) in
        guard let data = object(data, as: NSData.self), let found = MediaTagSet(bytes: Data(referencing: data)) else { throw badArgument }
        return TagCollectionObject(found)
    }
}

// MARK: - Looking at tags

@_cdecl("CMTagCollectionGetCount") @implementation
public func __CMTagCollectionGetCount(_ tagCollection: __CMTagCollection) -> CMItemCount { (try? tags(tagCollection))?.tags.count ?? 0 }

@_cdecl("CMTagCollectionIsEmpty")
public func CMTagCollectionIsEmpty(_ tagCollection: __CMTagCollection) -> Bool { (try? tags(tagCollection))?.tags.isEmpty ?? true }

@_cdecl("CMTagCollectionContainsTag") @implementation
public func __CMTagCollectionContainsTag(_ tagCollection: __CMTagCollection, _ tag: __CMTag) -> Bool {
    (try? tags(tagCollection))?.contains(MediaTag(tag)) ?? false
}

@_cdecl("CMTagCollectionContainsTagsOfCollection") @implementation
public func __CMTagCollectionContainsTagsOfCollection(_ tagCollection: __CMTagCollection, _ containedTagCollection: __CMTagCollection) -> Bool {
    guard let all = try? tags(tagCollection), let others = try? tags(containedTagCollection) else { return false }
    return all.contains(others.tags)
}

@_cdecl("CMTagCollectionContainsSpecifiedTags") @implementation
public func __CMTagCollectionContainsSpecifiedTags(_ tagCollection: __CMTagCollection, _ containedTags: UnsafePointer<__CMTag>,
                                                   _ containedTagCount: CMItemCount) -> Bool {
    // Without a pointer the answer is no, though no tags at all are contained.
    guard UInt(bitPattern: containedTags) != 0, let all = try? tags(tagCollection), let others = try? tags(containedTags, containedTagCount) else { return false }
    return all.contains(others)
}

@_cdecl("CMTagCollectionContainsCategory") @implementation
public func __CMTagCollectionContainsCategory(_ tagCollection: __CMTagCollection, _ category: __CMTagCategory) -> Bool {
    __CMTagCollectionGetCountOfCategory(tagCollection, category) > 0
}

@_cdecl("CMTagCollectionGetCountOfCategory") @implementation
public func __CMTagCollectionGetCountOfCategory(_ tagCollection: __CMTagCollection, _ category: __CMTagCategory) -> CMItemCount {
    (try? tags(tagCollection))?.tags(in: category.rawValue).count ?? 0
}

@_cdecl("CMTagCollectionGetTags") @implementation
public func __CMTagCollectionGetTags(_ tagCollection: __CMTagCollection, _ tagBuffer: UnsafeMutablePointer<__CMTag>, _ tagBufferCount: CMItemCount,
                                     _ numberOfTagsCopied: UnsafeMutablePointer<CMItemCount>?) -> OSStatus {
    guard let found = try? tags(tagCollection) else { return badArgument.code }
    return write(found.tags, to: tagBuffer, tagBufferCount, numberOfTagsCopied)
}

@_cdecl("CMTagCollectionGetTagsWithCategory") @implementation
public func __CMTagCollectionGetTagsWithCategory(_ tagCollection: __CMTagCollection, _ category: __CMTagCategory,
                                                 _ tagBuffer: UnsafeMutablePointer<__CMTag>, _ tagBufferCount: CMItemCount,
                                                 _ numberOfTagsCopied: UnsafeMutablePointer<CMItemCount>?) -> OSStatus {
    guard let found = try? tags(tagCollection) else { return badArgument.code }
    return write(found.tags(in: category.rawValue), to: tagBuffer, tagBufferCount, numberOfTagsCopied)
}

// The functions below take one that Swift isn't shown, so the compiler can't hold them against the header.

private func filtered(_ collection: AnyObject?, _ test: Test, _ context: UnsafeMutableRawPointer?) -> [MediaTag] {
    ((try? tags(collection))?.tags ?? []).filter { test($0.native, context).boolValue }
}

@_cdecl("CMTagCollectionCountTagsWithFilterFunction")
public func countTags(_ collection: AnyObject?, _ filter: @convention(c) (__CMTag, UnsafeMutableRawPointer?) -> DarwinBoolean,
                      _ context: UnsafeMutableRawPointer?) -> CMItemCount { filtered(collection, filter, context).count }

@_cdecl("CMTagCollectionGetTagsWithFilterFunction")
public func getTags(_ collection: AnyObject?, _ buffer: UnsafeMutablePointer<__CMTag>, _ size: CMItemCount, _ count: UnsafeMutablePointer<CMItemCount>?,
                    _ filter: @convention(c) (__CMTag, UnsafeMutableRawPointer?) -> DarwinBoolean, _ context: UnsafeMutableRawPointer?) -> OSStatus {
    write(filtered(collection, filter, context), to: buffer, size, count)
}

@_cdecl("CMTagCollectionApply")
public func apply(_ collection: AnyObject?, _ body: @convention(c) (__CMTag, UnsafeMutableRawPointer?) -> Void, _ context: UnsafeMutableRawPointer?) {
    for tag in (try? tags(collection))?.tags ?? [] { body(tag.native, context) }
}

@_cdecl("CMTagCollectionApplyUntil")
public func applyUntil(_ collection: AnyObject?, _ test: @convention(c) (__CMTag, UnsafeMutableRawPointer?) -> DarwinBoolean,
                       _ context: UnsafeMutableRawPointer?) -> __CMTag {
    ((try? tags(collection))?.tags.first { test($0.native, context).boolValue } ?? .invalid).native
}

// MARK: - Changing collections

@_cdecl("CMTagCollectionAddTag")
public func CMTagCollectionAddTag(_ tagCollection: AnyObject?, _ tagToAdd: __CMTag) -> OSStatus {
    change(tagCollection) { $0.insert(MediaTag(tagToAdd)) }
}

@_cdecl("CMTagCollectionRemoveTag")
public func CMTagCollectionRemoveTag(_ tagCollection: AnyObject?, _ tagToRemove: __CMTag) -> OSStatus {
    change(tagCollection) { (tags) throws(MediaError) in if !tags.remove(MediaTag(tagToRemove)) { throw notFound } }
}

@_cdecl("CMTagCollectionRemoveAllTags")
public func CMTagCollectionRemoveAllTags(_ tagCollection: AnyObject?) -> OSStatus { change(tagCollection) { $0.removeAll() } }

@_cdecl("CMTagCollectionRemoveAllTagsOfCategory")
public func CMTagCollectionRemoveAllTagsOfCategory(_ tagCollection: AnyObject?, _ category: __CMTagCategory) -> OSStatus {
    change(tagCollection) { $0.removeAll { $0.category == category.rawValue } }
}

@_cdecl("CMTagCollectionAddTagsFromCollection")
public func CMTagCollectionAddTagsFromCollection(_ tagCollection: AnyObject?, _ collectionWithTagsToAdd: __CMTagCollection) -> OSStatus {
    change(tagCollection) { (all) throws(MediaError) in all = all.union(try tags(collectionWithTagsToAdd)) }
}

@_cdecl("CMTagCollectionAddTagsFromArray")
public func CMTagCollectionAddTagsFromArray(_ tagCollection: AnyObject?, _ tagList: UnsafeMutablePointer<__CMTag>,
                                            _ tagCount: CMItemCount) -> OSStatus {
    change(tagCollection) { (all) throws(MediaError) in all = all.union(MediaTagSet(try tags(tagList, tagCount))) }
}
