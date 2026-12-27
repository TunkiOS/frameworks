import CoreGraphics
@_exported import CoreText
internal import CoreTextPrivate
import Foundation

/// What a CTFontCollectionRef is to: the fonts some descriptors match, or all there are, but for those others match.
final class NativeFontCollection: NSObject {
    /// None for every font there is.
    var queries: [NativeFontDescriptor]?
    var exclusions: [NativeFontDescriptor]?
    private(set) var removesDuplicates = false, includesDisabled = false

    /// Its options, as they are given.
    var options: NSDictionary {
        var options: [CFString: Any] = [kCTFontCollectionRemoveDuplicatesOption: removesDuplicates]
        #if os(macOS)
        options[kCTFontCollectionIncludeDisabledFontsOption] = includesDisabled
        #endif
        return options as NSDictionary
    }

    init(_ queries: [NativeFontDescriptor]?, options: NSDictionary? = nil) {
        self.queries = queries
        super.init()
        apply(options)
    }

    @objc(_cfTypeID) func cfTypeID() -> UInt { NativeTextTypeID.fontCollection }

    override func isEqual(_ object: Any?) -> Bool {
        guard let other = (object as AnyObject?).flatMap(NativeFontCollection.of) else { return false }
        return queries == other.queries && exclusions == other.exclusions && removesDuplicates == other.removesDuplicates && includesDisabled == other.includesDisabled
    }
    override var hash: Int { queries?.count ?? -1 }

    func duplicate(options: NSDictionary? = nil) -> NativeFontCollection {
        let copy = NativeFontCollection(queries)
        (copy.exclusions, copy.removesDuplicates, copy.includesDisabled) = (exclusions, removesDuplicates, includesDisabled)
        copy.apply(options)
        return copy
    }

    func apply(_ options: NSDictionary?) {
        if let removes = options?.number(kCTFontCollectionRemoveDuplicatesOption) { removesDuplicates = removes != 0 }
        #if os(macOS)
        if let includes = options?.number(kCTFontCollectionIncludeDisabledFontsOption) { includesDisabled = includes != 0 }
        #endif
    }

    /// The descriptors of its fonts.
    var descriptors: [NativeFontDescriptor] {
        var found = queries?.flatMap { $0.fonts } ?? FontCatalog.shared.entries.filter { !$0.isHidden && (includesDisabled || FontCatalog.shared.isEnabled($0.name)) }.map { NativeFontDescriptor($0) }
        if let exclusions, !exclusions.isEmpty {
            let left = Set(exclusions.flatMap { $0.fonts }.compactMap(\.fontName))
            found.removeAll { $0.fontName.map(left.contains) ?? false }
        }
        guard removesDuplicates else { return found }
        // QUIRK: of fonts that are the same, the last is kept. Observed on macOS 27.0.1 with a font asked for twice
        // before its family; checkCollections pins it.
        var seen: Set<String> = []
        return found.reversed().filter { $0.fontName.map { seen.insert($0).inserted } ?? true }.reversed()
    }
}

private extension NativeFontDescriptor {
    var fontName: String? { self[kCTFontNameAttribute] as? String }

    /// Those it matches exactly: a collection has no stand-ins.
    var fonts: [NativeFontDescriptor] {
        let request = request()
        return request.isEmpty || self[kCTFontURLAttribute] != nil ? matches() : FontCatalog.shared.matches(request).map { NativeFontDescriptor($0) }
    }
}

private func collection(_ reference: OpaquePointer?) -> NativeFontCollection? { object(reference, as: NSObject.self).flatMap(NativeFontCollection.of) }

private func descriptors(_ array: OpaquePointer?) -> [NativeFontDescriptor]? { object(array, as: NSArray.self).map { $0.compactMap(NativeFontDescriptor.of) } }

/// Descriptors for the caller to release; none if there are none of them.
private func retained(_ descriptors: [NativeFontDescriptor]?) -> OpaquePointer? {
    guard let descriptors, !descriptors.isEmpty else { return nil }
    return retained(bridged(descriptors))
}

/// The type of font collections.
@c(CTFontCollectionGetTypeID)
public func collectionTypeID() -> UInt { NativeTextTypeID.fontCollection }

/// Makes a collection of every font there is.
@c(CTFontCollectionCreateFromAvailableFonts)
public func createCollection(_ options: OpaquePointer?) -> OpaquePointer? { retained(NativeFontCollection(nil, options: object(options))) }

/// Makes a collection of the fonts that some descriptors match.
@c(CTFontCollectionCreateWithFontDescriptors)
public func createCollection(_ queries: OpaquePointer?, _ options: OpaquePointer?) -> OpaquePointer? {
    retained(NativeFontCollection(descriptors(queries) ?? [], options: object(options)))
}

/// Copies a collection, and adds the fonts more descriptors match.
@c(CTFontCollectionCreateCopyWithFontDescriptors)
public func copyCollection(_ original: OpaquePointer?, _ queries: OpaquePointer?, _ options: OpaquePointer?) -> OpaquePointer? {
    guard let copy = collection(original)?.duplicate(options: object(options)) else { return nil }
    if let old = copy.queries { copy.queries = old + (descriptors(queries) ?? []) }
    return retained(copy)
}

/// The descriptors of a collection's fonts; none if it has none.
@c(CTFontCollectionCreateMatchingFontDescriptors)
public func collectionMatches(_ reference: OpaquePointer?) -> OpaquePointer? { retained(collection(reference)?.descriptors) }

/// The descriptors of a collection's fonts, found with other options than its own.
@c(CTFontCollectionCreateMatchingFontDescriptorsWithOptions)
public func collectionMatches(_ reference: OpaquePointer?, options: OpaquePointer?) -> OpaquePointer? {
    retained(collection(reference)?.duplicate(options: object(options)).descriptors)
}

/// The descriptors of a collection's fonts, in the order a function puts them in.
@c(CTFontCollectionCreateMatchingFontDescriptorsSortedWithCallback)
public func collectionMatches(_ reference: OpaquePointer?, sortedBy compare: (@convention(c) (OpaquePointer?, OpaquePointer?, UnsafeMutableRawPointer?) -> Int)?,
                              _ context: UnsafeMutableRawPointer?) -> OpaquePointer? {
    guard let found = collection(reference)?.descriptors else { return nil }
    guard let compare else { return retained(found) }
    guard !found.isEmpty else { return nil }
    let given = found.map { bridged($0) }
    return retained(given.sorted { compare(unretained($0), unretained($1), context) < 0 } as NSArray)
}

// MARK: Attributes

/// Values without those that are there already, if the options say so.
private func values(_ values: [NSObject], options: UInt32) -> NSArray {
    // QUIRK: sorting changes nothing. Observed on macOS 27.0.1 with the families, styles and names of two families;
    // checkCollections pins it.
    guard options & CTFontCollectionCopyOptions.unique.rawValue != 0 else { return values as NSArray }
    var seen: Set<NSObject> = []
    return values.filter { seen.insert($0).inserted } as NSArray
}

/// The fonts' values of an attribute, with a null for each that has none.
@c(CTFontCollectionCopyFontAttribute)
public func collectionAttribute(_ reference: OpaquePointer?, _ key: OpaquePointer?, _ options: UInt32) -> OpaquePointer? {
    guard let found = collection(reference)?.descriptors, let key = string(key) else { return nil }
    return retained(values(found.map { $0.attribute(key) as? NSObject ?? NSNull() }, options: options))
}

/// A dictionary for each font of its values of some attributes.
@c(CTFontCollectionCopyFontAttributes)
public func collectionAttributes(_ reference: OpaquePointer?, _ keys: OpaquePointer?, _ options: UInt32) -> OpaquePointer? {
    guard let found = collection(reference)?.descriptors, let keys = object(keys, as: NSSet.self) as? Set<String> else { return nil }
    return retained(values(found.map { descriptor in
        var attributes: [String: Any] = [:]
        for key in keys { attributes[key] = descriptor.attribute(key) }
        return attributes as NSDictionary
    }, options: options))
}

#if os(macOS)
/// Copies a collection, to be changed.
@c(CTFontCollectionCreateMutableCopy)
public func mutableCollection(_ original: OpaquePointer?) -> OpaquePointer? { retained(collection(original)?.duplicate()) }

/// The descriptors whose fonts a collection has.
@c(CTFontCollectionCopyQueryDescriptors)
public func collectionQueries(_ reference: OpaquePointer?) -> OpaquePointer? {
    guard let collection = collection(reference) else { return nil }
    // QUIRK: a collection of every font was asked for by one descriptor, of nothing. Observed on macOS 27.0.1;
    // checkCollections pins it.
    return retained(collection.queries ?? [NativeFontDescriptor([:])])
}

/// Changes the descriptors whose fonts a collection has.
@c(CTFontCollectionSetQueryDescriptors)
public func setCollectionQueries(_ reference: OpaquePointer?, _ queries: OpaquePointer?) {
    NativeFontCollection.change(reference, \.queries, named: "queryDescriptors", to: descriptors(queries))
}

/// The descriptors whose fonts a collection leaves out.
@c(CTFontCollectionCopyExclusionDescriptors)
public func collectionExclusions(_ reference: OpaquePointer?) -> OpaquePointer? { retained(collection(reference)?.exclusions) }

/// Changes the descriptors whose fonts a collection leaves out.
@c(CTFontCollectionSetExclusionDescriptors)
public func setCollectionExclusions(_ reference: OpaquePointer?, _ exclusions: OpaquePointer?) {
    NativeFontCollection.change(reference, \.exclusions, named: "exclusionDescriptors", to: descriptors(exclusions))
}

/// The descriptors of a collection's fonts of one family; none if it has none.
@c(CTFontCollectionCreateMatchingFontDescriptorsForFamily)
public func collectionMatches(_ reference: OpaquePointer?, family: OpaquePointer?, _ options: OpaquePointer?) -> OpaquePointer? {
    guard let collection = collection(reference)?.duplicate(options: object(options)), let family = string(family) else { return nil }
    let names = Set(FontCatalog.shared.matches(FontRequest(family: family)).map(\.name))
    // A family that is a query of its own order keeps it.
    let found = collection.descriptors.filter { $0.fontName.map(names.contains) ?? false }
    guard collection.queries == nil else { return retained(found) }
    let there = Set(found.compactMap(\.fontName))
    return retained(FontCatalog.shared.matches(FontRequest(family: family)).filter { there.contains($0.name) }.map { NativeFontDescriptor($0) })
}
#endif
