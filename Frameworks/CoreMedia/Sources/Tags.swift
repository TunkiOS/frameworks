import CoreMedia
import CoreMediaPrivate
import Foundation

// The values of the constants, which Swift isn't shown.
private let categoryKey = "category", dataTypeKey = "flags", valueKey = "value"
let tagsKey = "tags"

extension MediaTag {
    init(_ tag: __CMTag) { self.init(category: tag.category.rawValue, kind: Kind(rawValue: tag.dataType.rawValue), bits: tag.value) }

    var native: __CMTag {
        // Programs may use categories and kinds that have no name.
        __CMTag(category: unsafeBitCast(category, to: __CMTagCategory.self), dataType: unsafeBitCast(kind.rawValue, to: __CMTagDataType.self),
                value: bits)
    }

    /// The parts of a tag. All must be there, or there is none.
    init?(_ dictionary: NSDictionary?) {
        guard let category = dictionary?[categoryKey] as? NSNumber, let kind = dictionary?[dataTypeKey] as? NSNumber,
              let value = dictionary?[valueKey] as? NSNumber else { return nil }
        self.init(category: category.uint32Value, kind: Kind(rawValue: kind.uint32Value), bits: UInt64(bitPattern: value.int64Value))
    }

    var dictionary: NSDictionary {
        [categoryKey: category, dataTypeKey: kind.rawValue, valueKey: Int64(bitPattern: bits)] as NSDictionary
    }
}

private func makeTag(_ category: __CMTagCategory, _ kind: MediaTag.Kind, _ bits: UInt64) -> __CMTag {
    MediaTag(category: category.rawValue, kind: kind, bits: bits).native
}

@_cdecl("CMTagGetValueDataType") @implementation
public func __CMTagGetValueDataType(_ tag: __CMTag) -> __CMTagDataType { tag.dataType }

@_cdecl("CMTagMakeWithSInt64Value") @implementation
public func __CMTagMakeWithSInt64Value(_ category: __CMTagCategory, _ value: Int64) -> __CMTag {
    makeTag(category, .integer, UInt64(bitPattern: value))
}

@_cdecl("CMTagMakeWithFloat64Value") @implementation
public func __CMTagMakeWithFloat64Value(_ category: __CMTagCategory, _ value: Float64) -> __CMTag { makeTag(category, .float, value.bitPattern) }

@_cdecl("CMTagMakeWithOSTypeValue") @implementation
public func __CMTagMakeWithOSTypeValue(_ category: __CMTagCategory, _ value: OSType) -> __CMTag { makeTag(category, .code, UInt64(value)) }

@_cdecl("CMTagMakeWithFlagsValue") @implementation
public func __CMTagMakeWithFlagsValue(_ category: __CMTagCategory, _ flagsForTag: UInt64) -> __CMTag { makeTag(category, .flags, flagsForTag) }

@_cdecl("CMTagHasSInt64Value")
public func CMTagHasSInt64Value(_ tag: __CMTag) -> Bool { MediaTag(tag).kind == .integer }

@_cdecl("CMTagHasFloat64Value")
public func CMTagHasFloat64Value(_ tag: __CMTag) -> Bool { MediaTag(tag).kind == .float }

@_cdecl("CMTagHasOSTypeValue")
public func CMTagHasOSTypeValue(_ tag: __CMTag) -> Bool { MediaTag(tag).kind == .code }

@_cdecl("CMTagHasFlagsValue")
public func CMTagHasFlagsValue(_ tag: __CMTag) -> Bool { MediaTag(tag).kind == .flags }

// QUIRK: the value of another kind is its bits. Observed on macOS 27.0; Tests/main.m pins it.

@_cdecl("CMTagGetSInt64Value") @implementation
public func __CMTagGetSInt64Value(_ tag: __CMTag) -> Int64 { Int64(bitPattern: tag.value) }

@_cdecl("CMTagGetFloat64Value") @implementation
public func __CMTagGetFloat64Value(_ tag: __CMTag) -> Float64 { MediaTag(tag).float }

@_cdecl("CMTagGetOSTypeValue") @implementation
public func __CMTagGetOSTypeValue(_ tag: __CMTag) -> OSType { OSType(truncatingIfNeeded: tag.value) }

@_cdecl("CMTagGetFlagsValue") @implementation
public func __CMTagGetFlagsValue(_ tag: __CMTag) -> UInt64 { tag.value }

@_cdecl("CMTagEqualToTag") @implementation
public func __CMTagEqualToTag(_ tag1: __CMTag, _ tag2: __CMTag) -> Bool { MediaTag(tag1) == MediaTag(tag2) }

@_cdecl("CMTagCompare")
public func CMTagCompare(_ tag1: __CMTag, _ tag2: __CMTag) -> CFComparisonResult {
    CFComparisonResult(rawValue: MediaTag(tag1).compare(MediaTag(tag2)).signum())!
}

@_cdecl("CMTagHash")
public func CMTagHash(_ tag: __CMTag) -> CFHashCode { CFHashCode(bitPattern: MediaTag(tag).hashValue) }

@_cdecl("CMTagCopyDescription") @implementation
public func __CMTagCopyDescription(_ allocator: CFAllocator?, _ tag: __CMTag) -> Unmanaged<CFString>? { copied(MediaTag(tag).description) }

@_cdecl("CMTagCopyAsDictionary")
public func CMTagCopyAsDictionary(_ tag: __CMTag, _ allocator: CFAllocator?) -> Unmanaged<CFDictionary>? { copied(MediaTag(tag).dictionary) }

@_cdecl("CMTagMakeFromDictionary")
public func CMTagMakeFromDictionary(_ dict: CFDictionary) -> __CMTag { (MediaTag(object(dict, as: NSDictionary.self)) ?? .invalid).native }
