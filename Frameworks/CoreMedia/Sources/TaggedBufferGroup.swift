import CoreMedia
import CoreMediaPrivate
import CoreVideo
import Foundation

private let badArgument = MediaError(-15780)

/// The object behind CMTaggedBufferGroupRef: buffers, each with a collection of tags.
final class TaggedBufferGroupObject: MediaObject {
    let collections: [AnyObject]
    let buffers: [AnyObject]

    init(collections: [AnyObject], buffers: [AnyObject]) { (self.collections, self.buffers) = (collections, buffers) }
    override class var type: CFTypeID { MediaType.taggedBufferGroup }

    var tags: [MediaTagSet] { collections.map { object($0, as: TagCollectionObject.self)?.tags ?? MediaTagSet() } }

    func buffer(at index: Int, type: CFTypeID) -> AnyObject? {
        guard buffers.indices.contains(index), CFGetTypeID(buffers[index]) == type else { return nil }
        return buffers[index]
    }

    /// The buffer whose collection is the only one with some tags. The index stays as it is if there is none.
    func buffer(for tags: MediaTagSet, type: CFTypeID, _ indexOut: UnsafeMutablePointer<CFIndex>?) -> AnyObject? {
        guard let index = self.tags.onlyMatch(for: tags), let buffer = buffer(at: index, type: type) else { return nil }
        indexOut?.pointee = index
        return buffer
    }
}

private func find(_ group: AnyObject?, _ collection: AnyObject?, _ type: CFTypeID, _ indexOut: UnsafeMutablePointer<CFIndex>?) -> AnyObject? {
    guard let tags = object(collection, as: TagCollectionObject.self)?.tags else { return nil }
    return object(group, as: TaggedBufferGroupObject.self)?.buffer(for: tags, type: type, indexOut)
}

private func find(_ group: AnyObject?, _ tag: __CMTag, _ type: CFTypeID, _ indexOut: UnsafeMutablePointer<CFIndex>?) -> AnyObject? {
    object(group, as: TaggedBufferGroupObject.self)?.buffer(for: MediaTagSet([MediaTag(tag)]), type: type, indexOut)
}

@_cdecl("CMTaggedBufferGroupGetTypeID")
public func CMTaggedBufferGroupGetTypeID() -> CFTypeID { MediaType.taggedBufferGroup }

@_cdecl("CMTaggedBufferGroupCreate") @implementation
public func __CMTaggedBufferGroupCreate(_ allocator: CFAllocator?, _ tagCollections: CFArray, _ buffers: CFArray,
                                        _ groupOut: UnsafeMutablePointer<__CMTaggedBufferGroup?>) -> OSStatus {
    create(groupOut, missing: badArgument) { () throws(MediaError) in
        guard let collections = object(tagCollections, as: NSArray.self), let buffers = object(buffers, as: NSArray.self),
              collections.count == buffers.count else { throw badArgument }
        return TaggedBufferGroupObject(collections: collections.map { $0 as AnyObject }, buffers: buffers.map { $0 as AnyObject })
    }
}

@_cdecl("CMTaggedBufferGroupCreateCombined") @implementation
public func __CMTaggedBufferGroupCreateCombined(_ allocator: CFAllocator?, _ taggedBufferGroups: CFArray,
                                                _ groupOut: UnsafeMutablePointer<__CMTaggedBufferGroup?>) -> OSStatus {
    create(groupOut, missing: badArgument) { () throws(MediaError) in
        guard let groups = object(taggedBufferGroups, as: NSArray.self) as? [TaggedBufferGroupObject] else { throw badArgument }
        return TaggedBufferGroupObject(collections: groups.flatMap(\.collections), buffers: groups.flatMap(\.buffers))
    }
}

@_cdecl("CMTaggedBufferGroupGetCount") @implementation
public func __CMTaggedBufferGroupGetCount(_ group: __CMTaggedBufferGroup) -> CMItemCount {
    object(group, as: TaggedBufferGroupObject.self)?.buffers.count ?? 0
}

@_cdecl("CMTaggedBufferGroupGetTagCollectionAtIndex") @implementation
public func __CMTaggedBufferGroupGetTagCollectionAtIndex(_ group: __CMTaggedBufferGroup, _ index: CFIndex) -> __CMTagCollection? {
    guard let group = object(group, as: TaggedBufferGroupObject.self), group.collections.indices.contains(index) else { return nil }
    return reference(group.collections[index])
}

@_cdecl("CMTaggedBufferGroupGetCVPixelBufferAtIndex") @implementation
public func __CMTaggedBufferGroupGetCVPixelBufferAtIndex(_ group: __CMTaggedBufferGroup, _ index: CFIndex) -> CVPixelBuffer? {
    object(group, as: TaggedBufferGroupObject.self)?.buffer(at: index, type: CVPixelBufferGetTypeID()).map { reference($0) }
}

@_cdecl("CMTaggedBufferGroupGetCVPixelBufferForTag")
public func CMTaggedBufferGroupGetCVPixelBufferForTag(_ group: __CMTaggedBufferGroup, _ tag: __CMTag,
                                                        _ indexOut: UnsafeMutablePointer<CFIndex>?) -> Unmanaged<CVPixelBuffer>? {
    find(group, tag, CVPixelBufferGetTypeID(), indexOut).map(borrowed)
}

@_cdecl("CMTaggedBufferGroupGetCVPixelBufferForTagCollection")
public func CMTaggedBufferGroupGetCVPixelBufferForTagCollection(_ group: __CMTaggedBufferGroup, _ tagCollection: __CMTagCollection,
                                                                  _ indexOut: UnsafeMutablePointer<CFIndex>?) -> Unmanaged<CVPixelBuffer>? {
    find(group, tagCollection, CVPixelBufferGetTypeID(), indexOut).map(borrowed)
}

@_cdecl("CMTaggedBufferGroupGetCMSampleBufferAtIndex") @implementation
public func __CMTaggedBufferGroupGetCMSampleBufferAtIndex(_ group: __CMTaggedBufferGroup, _ index: CFIndex) -> CMSampleBuffer? {
    object(group, as: TaggedBufferGroupObject.self)?.buffer(at: index, type: MediaType.sampleBuffer).map { reference($0) }
}

@_cdecl("CMTaggedBufferGroupGetCMSampleBufferForTag")
public func CMTaggedBufferGroupGetCMSampleBufferForTag(_ group: __CMTaggedBufferGroup, _ tag: __CMTag,
                                                         _ indexOut: UnsafeMutablePointer<CFIndex>?) -> Unmanaged<CMSampleBuffer>? {
    find(group, tag, MediaType.sampleBuffer, indexOut).map(borrowed)
}

@_cdecl("CMTaggedBufferGroupGetCMSampleBufferForTagCollection")
public func CMTaggedBufferGroupGetCMSampleBufferForTagCollection(_ group: __CMTaggedBufferGroup, _ tagCollection: __CMTagCollection,
                                                                   _ indexOut: UnsafeMutablePointer<CFIndex>?) -> Unmanaged<CMSampleBuffer>? {
    find(group, tagCollection, MediaType.sampleBuffer, indexOut).map(borrowed)
}

@_cdecl("CMTaggedBufferGroupGetNumberOfMatchesForTagCollection")
public func CMTaggedBufferGroupGetNumberOfMatchesForTagCollection(_ group: __CMTaggedBufferGroup, _ tagCollection: __CMTagCollection) -> CMItemCount {
    guard let tags = object(tagCollection, as: TagCollectionObject.self)?.tags else { return 0 }
    return object(group, as: TaggedBufferGroupObject.self)?.tags.countOfMatches(for: tags) ?? 0
}

// MARK: - Format descriptions

@_cdecl("CMTaggedBufferGroupFormatDescriptionCreateForTaggedBufferGroup") @implementation
public func __CMTaggedBufferGroupFormatDescriptionCreateForTaggedBufferGroup(
    _ allocator: CFAllocator?, _ taggedBufferGroup: __CMTaggedBufferGroup,
    _ formatDescriptionOut: UnsafeMutablePointer<CMTaggedBufferGroupFormatDescription?>) -> OSStatus {
    CMFormatDescriptionCreate(allocator, kCMMediaType_TaggedBufferGroup, kCMMediaType_TaggedBufferGroup, nil, formatDescriptionOut)
}

@_cdecl("CMTaggedBufferGroupFormatDescriptionCreateForTaggedBufferGroupWithExtensions") @implementation
public func __CMTaggedBufferGroupFormatDescriptionCreateForTaggedBufferGroupWithExtensions(
    _ allocator: CFAllocator?, _ taggedBufferGroup: __CMTaggedBufferGroup, _ extensions: CFDictionary?,
    _ formatDescriptionOut: UnsafeMutablePointer<CMTaggedBufferGroupFormatDescription?>) -> OSStatus {
    CMFormatDescriptionCreate(allocator, kCMMediaType_TaggedBufferGroup, kCMMediaType_TaggedBufferGroup, extensions,
                              formatDescriptionOut)
}

@_cdecl("CMTaggedBufferGroupFormatDescriptionMatchesTaggedBufferGroup") @implementation
public func __CMTaggedBufferGroupFormatDescriptionMatchesTaggedBufferGroup(_ desc: CMTaggedBufferGroupFormatDescription,
                                                                           _ taggedBufferGroup: __CMTaggedBufferGroup) -> Bool {
    // The description says nothing of the buffers, so it fits every group.
    object(desc, as: FormatDescriptionObject.self)?.mediaType == kCMMediaType_TaggedBufferGroup
        && object(taggedBufferGroup, as: TaggedBufferGroupObject.self) != nil
}
