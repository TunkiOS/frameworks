#if os(macOS)
import AppKitPrivate
import Foundation
import UniformTypeIdentifiers

private final class ItemState {
    var item = PasteboardContents.Item()
    /// The types as listed: a type set again is listed again.
    var typeList: [String] = []
    var provider: (any NSPasteboardItemDataProvider)?
    var providedTypes: Set<String> = []
}

@objc @implementation
extension NSPasteboardItem {
    @nonobjc private var state = ItemState()

    /// Makes an item with no types.
    @objc override init() { super.init() }

    /// The types in the order they were set.
    /// QUIRK: setting a type the item already has lists it a second time, though the data is replaced; observed on macOS 27.0.1, pinned by ServicesTests.
    @objc var types: [NSPasteboard.PasteboardType] { state.typeList.map { NSPasteboard.PasteboardType(rawValue: $0) } }

    /// The first of the given types the item has.
    @objc(availableTypeFromArray:) func availableType(from types: [NSPasteboard.PasteboardType]) -> NSPasteboard.PasteboardType? {
        types.first { state.typeList.contains($0.rawValue) }
    }

    /// Has the provider supply the data of the types when it is first asked for.
    @objc(setDataProvider:forTypes:) func setDataProvider(_ dataProvider: any NSPasteboardItemDataProvider, forTypes types: [NSPasteboard.PasteboardType]) -> Bool {
        state.provider = dataProvider
        for type in types {
            state.typeList.append(type.rawValue)
            state.item.set(nil, forType: type.rawValue)
            state.providedTypes.insert(type.rawValue)
        }
        return true
    }

    /// Sets the data of a type.
    @objc(setData:forType:) func setData(_ data: Data, forType type: NSPasteboard.PasteboardType) -> Bool {
        state.typeList.append(type.rawValue)
        state.item.set(data, forType: type.rawValue)
        state.providedTypes.remove(type.rawValue)
        return true
    }

    /// Sets a string as the data of a type.
    @objc(setString:forType:) func setString(_ string: String, forType type: NSPasteboard.PasteboardType) -> Bool {
        setData(Data(string.utf8), forType: type)
    }

    /// Sets a property list, in binary form, as the data of a type.
    @objc(setPropertyList:forType:) func setPropertyList(_ propertyList: Any, forType type: NSPasteboard.PasteboardType) -> Bool {
        guard let data = try? PropertyListSerialization.data(fromPropertyList: propertyList, format: .binary, options: 0) else { return false }
        return setData(data, forType: type)
    }

    /// The data of a type, asking the provider for promised data.
    @objc(dataForType:) func data(forType type: NSPasteboard.PasteboardType) -> Data? {
        if state.providedTypes.contains(type.rawValue), let provider = state.provider {
            state.providedTypes.remove(type.rawValue)
            provider.pasteboard(nil, item: self, provideDataForType: type)
        }
        return state.item.data(forType: type.rawValue)
    }

    /// The data of a type as a string.
    @objc(stringForType:) func string(forType type: NSPasteboard.PasteboardType) -> String? {
        data(forType: type).flatMap { String(data: $0, encoding: .utf8) }
    }

    /// The data of a type as a property list.
    @objc(propertyListForType:) func propertyList(forType type: NSPasteboard.PasteboardType) -> Any? {
        data(forType: type).flatMap { try? PropertyListSerialization.propertyList(from: $0, options: [], format: nil) }
    }

    /// The types an item writes: its own.
    @objc(writableTypesForPasteboard:) func writableTypes(for pasteboard: NSPasteboard) -> [NSPasteboard.PasteboardType] { types }

    /// The data of a type.
    @objc(pasteboardPropertyListForType:) func pasteboardPropertyList(forType type: NSPasteboard.PasteboardType) -> Any? { data(forType: type) }

    /// An item is made from no type in particular.
    @objc(readableTypesForPasteboard:) class func readableTypes(for pasteboard: NSPasteboard) -> [NSPasteboard.PasteboardType] { [] }

    /// Makes an item of one type's data or string.
    @objc(initWithPasteboardPropertyList:ofType:) public required convenience init?(pasteboardPropertyList propertyList: Any, ofType type: NSPasteboard.PasteboardType) {
        self.init()
        if let data = propertyList as? Data { _ = setData(data, forType: type) }
        else if let string = propertyList as? String { _ = setString(string, forType: type) }
        else { return nil }
    }

    /// The item as the pasteboard keeps it.
    @nonobjc fileprivate final var contentsItem: PasteboardContents.Item {
        get { state.item }
        set { state.item = newValue; state.typeList = newValue.types }
    }
}

private final class PasteboardState {
    var contents = PasteboardContents(name: "")
    var wrappers: [ObjectIdentifier: NSPasteboardItem] = [:]
    weak var owner: AnyObject?
}

nonisolated(unsafe) private var pasteboardObjects: [String: NSPasteboard] = [:]
private let pasteboardLock = NSLock()

@objc @implementation
extension NSPasteboard {
    @nonobjc private var state = PasteboardState()

    @nonobjc private static func pasteboard(for contents: PasteboardContents) -> NSPasteboard {
        pasteboardLock.lock(); defer { pasteboardLock.unlock() }
        if let found = pasteboardObjects[contents.name] { return found }
        let made = NSPasteboard()
        made.state.contents = contents
        pasteboardObjects[contents.name] = made
        return made
    }

    /// The pasteboard of copy and paste.
    @objc(generalPasteboard) class var general: NSPasteboard { pasteboard(for: PasteboardContents.contents(named: "Apple CFPasteboard general")) }

    /// The pasteboard of the name.
    @objc(pasteboardWithName:) class func pasteboard(withName name: NSPasteboard.Name) -> NSPasteboard {
        pasteboard(for: PasteboardContents.contents(named: name.rawValue))
    }

    /// A pasteboard no other has the name of.
    @objc(pasteboardWithUniqueName) class func withUniqueName() -> NSPasteboard { pasteboard(for: PasteboardContents.uniqueContents()) }

    /// The name.
    @objc var name: NSPasteboard.Name { NSPasteboard.Name(rawValue: state.contents.name) }

    /// How many times the contents were replaced.
    @objc var changeCount: Int { state.contents.changeCount }

    /// Empties the pasteboard and forgets it.
    @objc func releaseGlobally() {
        state.contents.items = []
        state.wrappers = [:]
        pasteboardLock.lock()
        if pasteboardObjects[state.contents.name] === self { pasteboardObjects[state.contents.name] = nil }
        pasteboardLock.unlock()
        PasteboardContents.discard(named: state.contents.name)
    }

    /// Clears the contents.
    @objc(prepareForNewContentsWithOptions:) func prepareForNewContents(with options: NSPasteboard.ContentsOptions) -> Int { clearContents() }

    /// Clears the contents: no items, and a change counted.
    @objc func clearContents() -> Int {
        state.wrappers = [:]
        state.owner = nil
        return state.contents.clear()
    }

    @nonobjc private final func wrapper(for item: PasteboardContents.Item) -> NSPasteboardItem {
        if let found = state.wrappers[ObjectIdentifier(item)] { return found }
        let made = NSPasteboardItem()
        made.contentsItem = item
        state.wrappers[ObjectIdentifier(item)] = made
        return made
    }

    /// The items.
    @objc var pasteboardItems: [NSPasteboardItem]? { state.contents.items.map { wrapper(for: $0) } }

    /// The index of an item, or NSNotFound.
    @objc(indexOfPasteboardItem:) func index(of pasteboardItem: NSPasteboardItem) -> UInt {
        state.contents.items.firstIndex { state.wrappers[ObjectIdentifier($0)] === pasteboardItem }.map { UInt($0) } ?? UInt(NSNotFound)
    }

    /// Writes one item for each object.
    /// QUIRK: writing adds items to those already there and does not count a change, and a pasteboard item written is the same object that is read back; observed on macOS 27.0.1, pinned by ServicesTests.
    @objc(writeObjects:) func writeObjects(_ objects: [any NSPasteboardWriting]) -> Bool {
        var all = true
        for object in objects {
            var item = PasteboardContents.Item()
            if let source = object as? NSPasteboardItem {
                // The item itself goes on the pasteboard, not a copy.
                item = source.contentsItem
                state.wrappers[ObjectIdentifier(item)] = source
            } else if let string = object as? NSString {
                item.set(Data((string as String).utf8), forType: "public.utf8-plain-text")
            } else if let url = object as? NSURL {
                item.set(Data((url.absoluteString ?? "").utf8), forType: url.isFileURL ? "public.file-url" : "public.url")
            } else {
                for type in object.writableTypes(for: self) {
                    guard let list = object.pasteboardPropertyList(forType: type) else { all = false; continue }
                    if let data = list as? Data { item.set(data, forType: type.rawValue) }
                    else if let string = list as? String { item.set(Data(string.utf8), forType: type.rawValue) }
                    else if let data = try? PropertyListSerialization.data(fromPropertyList: list, format: .binary, options: 0) { item.set(data, forType: type.rawValue) }
                    else { all = false }
                }
            }
            state.contents.items.append(item)
        }
        return all
    }

    @nonobjc private final func url(of item: PasteboardContents.Item) -> URL? {
        for type in ["public.file-url", "public.url"] {
            if let data = item.data(forType: type), let text = String(data: data, encoding: .utf8), let url = URL(string: text) { return url }
        }
        return nil
    }

    /// Makes an object of each class that an item can give; nil if none.
    @objc(readObjectsForClasses:options:)
    func readObjects(forClasses classArray: [AnyClass], options: [NSPasteboard.ReadingOptionKey: Any]?) -> [Any]? {
        var result: [Any] = []
        for item in state.contents.items {
            for cls in classArray {
                if cls == NSString.self {
                    if let data = item.data(forType: "public.utf8-plain-text"), let text = String(data: data, encoding: .utf8) { result.append(text as NSString) }
                } else if cls == NSURL.self {
                    if let found = url(of: item) {
                        if options?[NSPasteboard.ReadingOptionKey(rawValue: "NSPasteboardURLReadingFileURLsOnlyKey")] as? Bool == true, !found.isFileURL { continue }
                        result.append(found as NSURL)
                    }
                } else if cls == NSPasteboardItem.self {
                    result.append(wrapper(for: item))
                } else if let reading = cls as? NSPasteboardReading.Type, let object = readObject(of: reading, from: item) {
                    result.append(object)
                }
            }
        }
        return result.isEmpty ? nil : result
    }

    /// An object of a reading class made from the first of its types the item
    /// has, the data passed as its reading options ask; nil if none.
    @nonobjc private final func readObject(of reading: NSPasteboardReading.Type, from item: PasteboardContents.Item) -> AnyObject? {
        let initializer = NSSelectorFromString("initWithPasteboardPropertyList:ofType:")
        guard let readingClass = reading as? NSObject.Type, readingClass.instancesRespond(to: initializer) else { return nil }
        for type in reading.readableTypes(for: self) {
            guard let data = item.data(forType: type.rawValue) else { continue }
            let options = reading.readingOptions?(forType: type, pasteboard: self) ?? []
            let value: Any?
            if options.contains(.asString) {
                value = String(data: data, encoding: .utf8)
            } else if options.contains(.asPropertyList) {
                value = try? PropertyListSerialization.propertyList(from: data, format: nil)
            } else if options.contains(.asKeyedArchive) {
                let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: data)
                unarchiver?.requiresSecureCoding = false
                value = unarchiver?.decodeObject(forKey: NSKeyedArchiveRootObjectKey)
            } else {
                value = data
            }
            guard let value, let allocated = (readingClass as AnyObject).perform(NSSelectorFromString("alloc")) else { continue }
            // The initializer takes over the allocated object and returns one it owns.
            typealias Initializer = @convention(c) (UnsafeMutableRawPointer, Selector, AnyObject, NSString) -> UnsafeMutableRawPointer?
            let implementation = unsafeBitCast(readingClass.instanceMethod(for: initializer), to: Initializer.self)
            if let made = implementation(allocated.toOpaque(), initializer, value as AnyObject, type.rawValue as NSString) {
                return Unmanaged<AnyObject>.fromOpaque(made).takeRetainedValue()
            }
        }
        return nil
    }

    /// Whether an item has a type that is, or conforms to, one of the types.
    @objc(canReadItemWithDataConformingToTypes:) func canReadItem(withDataConformingToTypes types: [String]) -> Bool {
        let wanted = types.compactMap { UTType($0) }
        return state.contents.items.contains { item in
            item.types.contains { own in
                types.contains(own) || (UTType(own).map { type in wanted.contains { type.conforms(to: $0) } } ?? false)
            }
        }
    }

    /// Whether objects of the classes can be read.
    @objc(canReadObjectForClasses:options:) func canReadObject(forClasses classArray: [AnyClass], options: [NSPasteboard.ReadingOptionKey: Any]?) -> Bool {
        readObjects(forClasses: classArray, options: options) != nil
    }

    /// Clears the contents and declares an item of the types, the data to come from the owner.
    @objc(declareTypes:owner:) func declareTypes(_ newTypes: [NSPasteboard.PasteboardType], owner newOwner: Any?) -> Int {
        let count = clearContents()
        _ = addTypes(newTypes, owner: newOwner)
        return count
    }

    /// Adds types, with no data yet, to the first item, each under the name its data is kept by.
    @objc(addTypes:owner:) func addTypes(_ newTypes: [NSPasteboard.PasteboardType], owner newOwner: Any?) -> Int {
        if state.contents.items.isEmpty { state.contents.items.append(PasteboardContents.Item()) }
        let item = state.contents.items[0]
        if let newOwner { state.owner = newOwner as AnyObject }
        for type in newTypes {
            let name = PasteboardContents.canonical(type.rawValue)
            if !item.types.contains(name) { item.set(nil, forType: name) }
        }
        state.wrappers[ObjectIdentifier(item)]?.contentsItem = item
        return state.contents.changeCount
    }

    /// The types of every item, each with its older names.
    @objc var types: [NSPasteboard.PasteboardType]? { state.contents.expandedTypes.map { NSPasteboard.PasteboardType(rawValue: $0) } }

    /// The first of the given types the pasteboard has.
    @objc(availableTypeFromArray:) func availableType(from types: [NSPasteboard.PasteboardType]) -> NSPasteboard.PasteboardType? {
        let own = Set(state.contents.expandedTypes)
        return types.first { own.contains($0.rawValue) }
    }

    @nonobjc private final func flavorItem(_ type: String) -> (PasteboardContents.Item, String)? {
        let canonical = PasteboardContents.canonical(type)
        for item in state.contents.items {
            if item.types.contains(type) { return (item, type) }
            if item.types.contains(canonical) { return (item, canonical) }
        }
        return nil
    }

    /// Sets the data of a type in the first item, making one if need be.
    @objc(setData:forType:) func setData(_ data: Data?, forType dataType: NSPasteboard.PasteboardType) -> Bool {
        if state.contents.items.isEmpty { state.contents.items.append(PasteboardContents.Item()) }
        let item = state.contents.items[0]
        item.set(data, forType: PasteboardContents.canonical(dataType.rawValue))
        state.wrappers[ObjectIdentifier(item)]?.contentsItem = item
        return true
    }

    /// Sets a property list, in binary form.
    @objc(setPropertyList:forType:) func setPropertyList(_ plist: Any, forType dataType: NSPasteboard.PasteboardType) -> Bool {
        guard let data = try? PropertyListSerialization.data(fromPropertyList: plist, format: .binary, options: 0) else { return false }
        return setData(data, forType: dataType)
    }

    /// Sets a string, as UTF-8.
    @objc(setString:forType:) func setString(_ string: String, forType dataType: NSPasteboard.PasteboardType) -> Bool {
        setData(Data(string.utf8), forType: dataType)
    }

    /// The data of a type; promised data is asked of the owner first.
    @objc(dataForType:) func data(forType dataType: NSPasteboard.PasteboardType) -> Data? {
        guard let (item, name) = flavorItem(dataType.rawValue) else { return nil }
        if item.data(forType: name) == nil, let owner = state.owner {
            let selector = NSSelectorFromString("pasteboard:provideDataForType:")
            if owner.responds(to: selector) { _ = owner.perform(selector, with: self, with: NSPasteboard.PasteboardType(rawValue: name)) }
        }
        return item.data(forType: name)
    }

    /// The data of a type as a property list.
    @objc(propertyListForType:) func propertyList(forType dataType: NSPasteboard.PasteboardType) -> Any? {
        data(forType: dataType).flatMap { try? PropertyListSerialization.propertyList(from: $0, options: [], format: nil) }
    }

    /// The data of a type as a string.
    @objc(stringForType:) func string(forType dataType: NSPasteboard.PasteboardType) -> String? {
        data(forType: dataType).flatMap { String(data: $0, encoding: .utf8) }
    }
}
#endif

#if os(macOS)
/// Whether an item has been written to a pasteboard, for the Objective-C parts that detect patterns in it.
extension NSPasteboardItem {
    @objc(_appKitIsOnPasteboard) var _appKitIsOnPasteboard: Bool {
        pasteboardLock.lock()
        let pasteboards = Array(pasteboardObjects.values)
        pasteboardLock.unlock()
        return pasteboards.contains { $0.index(of: self) != UInt(NSNotFound) }
    }
}
#endif
