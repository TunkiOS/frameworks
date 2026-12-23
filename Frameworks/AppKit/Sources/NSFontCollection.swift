#if os(macOS)
import AppKitPrivate
import CoreText
import Foundation

// A font collection is a list of query descriptors and exclusion
// descriptors; its fonts are found in CoreText's catalog. Named
// collections are kept for the process: the four standard ones always, and
// those shown, by name and visibility. The standard collections hold, as the
// system's do (macOS 27.0.1): all fonts one empty query, the user fonts the
// user's font and fixed-pitch font, favorites and recents no query.

private let nameKey = NSFontDescriptor.AttributeName(rawValue: "NSFontNameAttribute")
private let familyKey = NSFontDescriptor.AttributeName(rawValue: "NSFontFamilyAttribute")
private let languagesKey = NSFontDescriptor.AttributeName(rawValue: "NSCTFontDesignLanguagesAttribute")

/// The collections shown, newest last.
nonisolated(unsafe) private var shownCollections: [(name: String, visibility: UInt, collection: NSFontCollection)] = []

/// CoreText's descriptor for one of ours.
private func coreTextDescriptor(_ descriptor: NSFontDescriptor) -> CTFontDescriptor { CoreTextBridge.descriptor(descriptor._coreTextFontDescriptor) }

/// Our descriptor for a font CoreText found: its PostScript name.
private func fontDescriptor(_ descriptor: CTFontDescriptor) -> NSFontDescriptor? {
    guard let name = CTFontDescriptorCopyAttribute(descriptor, kCTFontNameAttribute) as? String else { return nil }
    return NSFontDescriptor(fontAttributes: [nameKey: name])
}

/// The family of a font CoreText found.
private func family(of descriptor: CTFontDescriptor) -> String? { CTFontDescriptorCopyAttribute(descriptor, kCTFontFamilyNameAttribute) as? String }

/// An immutable collection of the queries and exclusions.
private func makeCollection(_ queries: [NSFontDescriptor]?, excluding exclusions: [NSFontDescriptor]? = nil) -> NSFontCollection {
    let collection = NSFontCollection()
    collection.queries = queries
    collection.exclusions = exclusions
    return collection
}

/// A mutable collection of the queries and exclusions.
private func makeMutableCollection(_ queries: [NSFontDescriptor]?, excluding exclusions: [NSFontDescriptor]? = nil) -> NSMutableFontCollection {
    let collection = NSMutableFontCollection()
    collection.queries = queries
    collection.exclusions = exclusions
    return collection
}

@objc @implementation
extension NSFontCollection {
    @nonobjc final var queries: [NSFontDescriptor]?
    @nonobjc final var exclusions: [NSFontDescriptor]?
    /// What Core Text was told about finding the fonts, for a collection it made.
    @nonobjc final var coreTextOptions: NSDictionary?

    /// An empty collection for the factories.
    @objc override init() { super.init() }


    /// A collection of the queries; behind fontCollectionWithDescriptors:.
    @objc(_compatFontCollectionWithDescriptors:) private class func fontCollection(descriptors queryDescriptors: [NSFontDescriptor]) -> NSFontCollection {
        makeCollection(queryDescriptors)
    }

    @objc(fontCollectionWithAllAvailableDescriptors) class var withAllAvailableDescriptors: NSFontCollection { makeCollection([NSFontDescriptor(fontAttributes: [:])]) }

    /// One query for the fonts designed for the locale's language; nil when the locale names none.
    @objc(_compatFontCollectionWithLocale:) private class func fontCollection(locale: Locale) -> NSFontCollection? {
        guard let language = locale.language.languageCode?.identifier else { return nil }
        return makeCollection([NSFontDescriptor(fontAttributes: [languagesKey: language])])
    }

    @objc(showFontCollection:withName:visibility:error:) class func show(_ collection: NSFontCollection, withName name: NSFontCollection.Name,
                                                                                     visibility: NSFontCollection.Visibility) throws {
        shownCollections.removeAll { $0.name == name.rawValue && $0.visibility & visibility.rawValue != 0 }
        shownCollections.append((name.rawValue, visibility.rawValue, collection.copy() as! NSFontCollection))
        announce("NSFontCollectionWasShown", name: name, visibility: visibility)
    }

    @objc(hideFontCollectionWithName:visibility:error:) class func hide(withName name: NSFontCollection.Name, visibility: NSFontCollection.Visibility) throws {
        guard shownCollections.contains(where: { $0.name == name.rawValue && $0.visibility & visibility.rawValue != 0 }) else { throw missing(name) }
        shownCollections.removeAll { $0.name == name.rawValue && $0.visibility & visibility.rawValue != 0 }
        announce("NSFontCollectionWasHidden", name: name, visibility: visibility)
    }

    @objc(renameFontCollectionWithName:visibility:toName:error:) class func rename(fromName oldName: NSFontCollection.Name, visibility: NSFontCollection.Visibility,
                                                                                  toName newName: NSFontCollection.Name) throws {
        guard let index = shownCollections.firstIndex(where: { $0.name == oldName.rawValue && $0.visibility & visibility.rawValue != 0 }) else { throw missing(oldName) }
        shownCollections[index].name = newName.rawValue
        announce("NSFontCollectionWasRenamed", name: newName, visibility: visibility, old: oldName)
    }

    /// The error for a name nothing is shown under: a file that does not exist.
    @nonobjc private static func missing(_ name: NSFontCollection.Name) -> Error {
        NSError(domain: NSCocoaErrorDomain, code: NSFileNoSuchFileError, userInfo: [NSLocalizedDescriptionKey: "No font collection is named \(name.rawValue)."])
    }

    /// Posts the change notification.
    @nonobjc private static func announce(_ action: String, name: NSFontCollection.Name, visibility: NSFontCollection.Visibility, old: NSFontCollection.Name? = nil) {
        var info: [String: Any] = ["NSFontCollectionAction": action, "NSFontCollectionName": name.rawValue, "NSFontCollectionVisibility": NSNumber(value: visibility.rawValue)]
        if let old { info["NSFontCollectionOldName"] = old.rawValue }
        NotificationCenter.default.post(name: NSNotification.Name("NSFontCollectionDidChangeNotification"), object: nil, userInfo: info)
    }

    /// The standard names, then those shown.
    @objc class var allFontCollectionNames: [NSFontCollection.Name] {
        var names: [NSFontCollection.Name] = [.allFonts, .user, .favorites, .recentlyUsed]
        for shown in shownCollections where !names.contains(NSFontCollection.Name(shown.name)) { names.append(NSFontCollection.Name(shown.name)) }
        return names
    }

    /// The collection with the name, at any visibility.
    @objc(_compatFontCollectionWithName:) private class func fontCollection(withName name: NSFontCollection.Name) -> NSFontCollection? {
        fontCollection(withName: name, visibility: [.process, .user, .computer])
    }

    /// The standard collections, or one shown with the visibility.
    @objc(_compatFontCollectionWithName:visibility:) private class func fontCollection(withName name: NSFontCollection.Name, visibility: NSFontCollection.Visibility) -> NSFontCollection? {
        named(name, visibility: visibility).map { makeCollection($0.queries, excluding: $0.exclusions) }
    }

    @nonobjc final class func named(_ name: NSFontCollection.Name, visibility: NSFontCollection.Visibility) -> NSFontCollection? {
        switch name {
        case .allFonts: return withAllAvailableDescriptors
        case .user:
            let fonts = [NSFont.userFont(ofSize: 0), NSFont.userFixedPitchFont(ofSize: 0)].compactMap { $0?.fontDescriptor }
            return makeCollection(fonts)
        case .favorites, .recentlyUsed: return makeCollection([])
        default:
            return shownCollections.last { $0.name == name.rawValue && $0.visibility & visibility.rawValue != 0 }?.collection
        }
    }

    @objc var queryDescriptors: [NSFontDescriptor]? { queries }
    @objc var exclusionDescriptors: [NSFontDescriptor]? { exclusions }
    @objc var matchingDescriptors: [NSFontDescriptor]? { matchingDescriptors(options: nil) }

    /// Asks CoreText for the fonts of the queries, less those of the exclusions.
    @objc(matchingDescriptorsWithOptions:) func matchingDescriptors(options: [NSFontCollection.MatchingOptionKey: NSNumber]?) -> [NSFontDescriptor]? {
        matches(family: nil, options: options)
    }

    @objc(matchingDescriptorsForFamily:) func matchingDescriptors(forFamily family: String) -> [NSFontDescriptor]? { matches(family: family, options: nil) }

    @objc(matchingDescriptorsForFamily:options:) func matchingDescriptors(forFamily family: String, options: [NSFontCollection.MatchingOptionKey: NSNumber]?) -> [NSFontDescriptor]? {
        matches(family: family, options: options)
    }

    @nonobjc private final func matches(family wanted: String?, options: [NSFontCollection.MatchingOptionKey: NSNumber]?) -> [NSFontDescriptor]? {
        guard let queries, !queries.isEmpty else { return nil }
        var ctOptions = coreTextOptions as? [String: Any] ?? [:]
        for (key, value) in options ?? [:] { ctOptions[key.rawValue] = value }
        let collection = CTFontCollectionCreateWithFontDescriptors(queries.map(coreTextDescriptor) as CFArray, ctOptions as CFDictionary)
        var found = CTFontCollectionCreateMatchingFontDescriptors(collection) as? [CTFontDescriptor] ?? []
        if let exclusions, !exclusions.isEmpty {
            let excluded = CTFontCollectionCreateWithFontDescriptors(exclusions.map(coreTextDescriptor) as CFArray, nil)
            let names = Set((CTFontCollectionCreateMatchingFontDescriptors(excluded) as? [CTFontDescriptor] ?? []).compactMap {
                CTFontDescriptorCopyAttribute($0, kCTFontNameAttribute) as? String
            })
            found.removeAll { names.contains(CTFontDescriptorCopyAttribute($0, kCTFontNameAttribute) as? String ?? "") }
        }
        if let wanted { found.removeAll { family(of: $0) != wanted } }
        let result = found.compactMap(fontDescriptor)
        return result.isEmpty ? nil : result
    }

    /// A collection is immutable: a copy is the collection itself, unless it is mutable.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        if type(of: self) == NSFontCollection.self { return self }
        let copy = makeCollection(queries, excluding: exclusions)
        copy.coreTextOptions = coreTextOptions
        return copy
    }

    /// A mutable collection with the same queries and exclusions.
    @objc(mutableCopyWithZone:) func mutableCopy(with zone: NSZone?) -> Any {
        let copy = makeMutableCollection(queries, excluding: exclusions)
        copy.coreTextOptions = coreTextOptions
        return copy
    }

    /// Writes the queries and exclusions.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        if let queries { coder.encode(queries as NSArray, forKey: "NSFontCollectionQueryDescriptors") }
        if let exclusions { coder.encode(exclusions as NSArray, forKey: "NSFontCollectionExclusionDescriptors") }
    }

    /// Reads them back.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        queries = coder.decodeObject(of: [NSArray.self, NSFontDescriptor.self], forKey: "NSFontCollectionQueryDescriptors") as? [NSFontDescriptor]
        exclusions = coder.decodeObject(of: [NSArray.self, NSFontDescriptor.self], forKey: "NSFontCollectionExclusionDescriptors") as? [NSFontDescriptor]
        super.init()
    }
}

@objc @implementation
extension NSMutableFontCollection {
    /// A mutable collection of the queries; behind fontCollectionWithDescriptors:.
    @objc(_compatMutableFontCollectionWithDescriptors:) private class func mutableCollection(descriptors queryDescriptors: [NSFontDescriptor]) -> NSMutableFontCollection {
        makeMutableCollection(queryDescriptors)
    }

    @objc(fontCollectionWithAllAvailableDescriptors) public override class var withAllAvailableDescriptors: NSMutableFontCollection {
        makeMutableCollection([NSFontDescriptor(fontAttributes: [:])])
    }

    @objc(_compatMutableFontCollectionWithLocale:) private class func mutableCollection(locale: Locale) -> NSMutableFontCollection {
        let language = locale.language.languageCode?.identifier ?? locale.identifier
        return makeMutableCollection([NSFontDescriptor(fontAttributes: [languagesKey: language])])
    }

    @objc(_compatMutableFontCollectionWithName:visibility:) private class func mutableCollection(withName name: NSFontCollection.Name, visibility: NSFontCollection.Visibility) -> NSMutableFontCollection? {
        named(name, visibility: visibility).map { makeMutableCollection($0.queries, excluding: $0.exclusions) }
    }

    /// The queries, which may be changed.
    @objc public override var queryDescriptors: [NSFontDescriptor]? {
        get { queries }
        set { queries = newValue }
    }

    /// The exclusions, which may be changed.
    @objc public override var exclusionDescriptors: [NSFontDescriptor]? {
        get { exclusions }
        set { exclusions = newValue }
    }

    @objc(addQueryForDescriptors:) func addQuery(for descriptors: [NSFontDescriptor]) {
        queries = (queries ?? []) + descriptors.filter { new in !(queries ?? []).contains { $0.isEqual(new) } }
    }

    @objc(removeQueryForDescriptors:) func removeQuery(for descriptors: [NSFontDescriptor]) {
        queries?.removeAll { query in descriptors.contains { $0.isEqual(query) } }
    }
}

@objc @implementation
extension NSFontAssetRequest {
    private var wanted: [NSFontDescriptor] = []
    private var fetched: [NSFontDescriptor] = []
    private var tracker = Progress(totalUnitCount: 1)

    /// A request for the fonts.
    @objc(initWithFontDescriptors:options:) init(fontDescriptors: [NSFontDescriptor], options: NSFontAssetRequest.Options = []) {
        wanted = fontDescriptors
        super.init()
    }

    @objc var downloadedFontDescriptors: [NSFontDescriptor] { fetched }
    @objc var progress: Progress { tracker }

    /// Counts installed fonts as fetched, asks the font source for the rest, and reports each that could not be had.
    @objc(downloadFontAssetsWithCompletionHandler:) func download(withCompletionHandler completionHandler: @escaping (Error?) -> Bool) {
        tracker.totalUnitCount = Int64(wanted.count)
        var missing: [NSFontDescriptor] = []
        for descriptor in wanted {
            if descriptor.matchingFontDescriptor(withMandatoryKeys: nil) != nil { fetched.append(descriptor) } else { missing.append(descriptor) }
        }
        tracker.completedUnitCount = Int64(fetched.count)
        let names = missing.compactMap { $0.fontAttributes[nameKey] as? String }
        let installed = Set(TextServices.fontAssets.download(postScriptNames: names))
        for descriptor in missing {
            if let name = descriptor.fontAttributes[nameKey] as? String, installed.contains(name) {
                fetched.append(descriptor)
                tracker.completedUnitCount += 1
                continue
            }
            let error = NSError(domain: NSCocoaErrorDomain, code: NSFileNoSuchFileError,
                                userInfo: [NSLocalizedDescriptionKey: "The font could not be downloaded.", "NSFontDescriptor": descriptor])
            if !completionHandler(error) { return }
        }
        _ = completionHandler(nil)
    }
}

extension NSFontCollection {
    // MARK: Bridging with Core Text

    /// A collection that says what one of Core Text's does; Core Text's can be changed, and so can this.
    @nonobjc class func _fontCollection(coreTextState state: NSDictionary) -> NSMutableFontCollection {
        // Each is cast by itself: a cast of the array finds the class by its name, which the system's may have too.
        func descriptors(_ key: String) -> [NSFontDescriptor]? { (state[key] as? NSArray)?.compactMap { $0 as? NSFontDescriptor } }
        let collection = makeMutableCollection(descriptors("queries"), excluding: descriptors("exclusions"))
        collection.coreTextOptions = state["options"] as? NSDictionary
        return collection
    }

    /// What the collection says, for Core Text.
    @objc(_coreTextState) var _coreTextState: NSDictionary {
        var state: [String: Any] = ["queries": queries ?? []]
        if let exclusions { state["exclusions"] = exclusions }
        if let coreTextOptions { state["options"] = coreTextOptions }
        return state as NSDictionary
    }
}
#endif
