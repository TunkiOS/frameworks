import Foundation
import ObjectiveC
import UIKitPrivate

// Making a nib's objects. The archive (UIKitPrivate's NibArchive) lists the
// objects as classes and keyed values; each is made once, the first time
// something refers to it, by sending its class +alloc and then
// -initWithCoder: with a NibDecoder positioned on its values. The
// allocation is known before it is initialized, so that the objects it
// leads to can refer back to it. Placeholders (UIProxyObject) become the
// owner or the objects passed in; class swappers become objects of the
// classes they name. Then the runtime attributes are set, the connections
// made, every object hears -awakeFromNib, and the windows marked visible
// are shown.

/// objc_msgSend, cast to each signature it is sent with.
enum ObjCMessage {
    nonisolated(unsafe) static let send: UnsafeMutableRawPointer = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "objc_msgSend")!

    /// +alloc of a class: an uninitialized object, owned by the caller.
    static func allocate(_ cls: AnyClass) -> UnsafeMutableRawPointer? {
        typealias Alloc = @convention(c) (AnyClass, Selector) -> UnsafeMutableRawPointer?
        return unsafeBitCast(send, to: Alloc.self)(cls, NSSelectorFromString("alloc"))
    }

    /// -init, consuming the allocation.
    static func initialize(_ allocated: UnsafeMutableRawPointer) -> AnyObject? {
        typealias Init = @convention(c) (UnsafeMutableRawPointer, Selector) -> UnsafeMutableRawPointer?
        return unsafeBitCast(send, to: Init.self)(allocated, NSSelectorFromString("init"))
            .map { Unmanaged<AnyObject>.fromOpaque($0).takeRetainedValue() }
    }

    /// -initWithCoder:, consuming the allocation.
    static func initialize(_ allocated: UnsafeMutableRawPointer, coder: NSCoder) -> AnyObject? {
        typealias Init = @convention(c) (UnsafeMutableRawPointer, Selector, NSCoder) -> UnsafeMutableRawPointer?
        return unsafeBitCast(send, to: Init.self)(allocated, NSSelectorFromString("initWithCoder:"), coder)
            .map { Unmanaged<AnyObject>.fromOpaque($0).takeRetainedValue() }
    }

    /// -initWithIdentifier:source:destination:, consuming the allocation.
    static func initialize(_ allocated: UnsafeMutableRawPointer, segue identifier: String?, source: AnyObject, destination: AnyObject) -> AnyObject? {
        typealias Init = @convention(c) (UnsafeMutableRawPointer, Selector, NSString?, AnyObject, AnyObject) -> UnsafeMutableRawPointer?
        return unsafeBitCast(send, to: Init.self)(allocated, NSSelectorFromString("initWithIdentifier:source:destination:"),
                                                  identifier as NSString?, source, destination)
            .map { Unmanaged<AnyObject>.fromOpaque($0).takeRetainedValue() }
    }

    /// A message with no arguments, such as -makeKeyAndVisible.
    static func send(_ receiver: AnyObject, _ selector: Selector) {
        typealias Send = @convention(c) (AnyObject, Selector) -> Void
        unsafeBitCast(send, to: Send.self)(receiver, selector)
    }

    /// A message with an object argument, such as -setTarget:.
    static func send(_ receiver: AnyObject, _ selector: Selector, object argument: AnyObject?) {
        typealias Send = @convention(c) (AnyObject, Selector, AnyObject?) -> Void
        unsafeBitCast(send, to: Send.self)(receiver, selector, argument)
    }

    /// A message with a selector argument, such as -setAction:.
    static func send(_ receiver: AnyObject, _ selector: Selector, selector argument: Selector?) {
        typealias Send = @convention(c) (AnyObject, Selector, Selector?) -> Void
        unsafeBitCast(send, to: Send.self)(receiver, selector, argument)
    }

    /// -addTarget:action:, as a gesture recognizer takes its action.
    static func addTarget(_ receiver: AnyObject, _ target: AnyObject?, action: Selector) {
        typealias Send = @convention(c) (AnyObject, Selector, AnyObject?, Selector) -> Void
        unsafeBitCast(send, to: Send.self)(receiver, NSSelectorFromString("addTarget:action:"), target, action)
    }

    /// -addTarget:action:forControlEvents:, as a control takes its actions.
    static func addTarget(_ receiver: AnyObject, _ target: AnyObject?, action: Selector, events: UInt) {
        typealias Send = @convention(c) (AnyObject, Selector, AnyObject?, Selector, UInt) -> Void
        unsafeBitCast(send, to: Send.self)(receiver, NSSelectorFromString("addTarget:action:forControlEvents:"), target, action, events)
    }

    /// A message with two object arguments, such as -showViewController:sender:.
    static func send(_ receiver: AnyObject, _ selector: Selector, _ first: AnyObject?, _ second: AnyObject?) {
        typealias Send = @convention(c) (AnyObject, Selector, AnyObject?, AnyObject?) -> Void
        unsafeBitCast(send, to: Send.self)(receiver, selector, first, second)
    }
}

/// What a placeholder with no object to stand for becomes: an object that
/// answers no keys, so that a connection to it raises as it would on the
/// system.
@objc(UIProxyObject) final class NibProxyObject: NSObject {
    /// The placeholder's identifier.
    @nonobjc var identifier = ""
}

/// One instantiation of a nib: the objects made so far, and what the
/// placeholders stand for.
final class NibInstantiation {
    let archive: NibArchive
    let owner: AnyObject?
    let external: [String: AnyObject]
    /// The bundle and directory the nib came from, for the nibs it names.
    let bundle: Bundle?
    let directory: String?
    /// Makes the object at `creatorTarget` instead of -initWithCoder:, when it gives one.
    var creator: ((NSCoder) -> AnyObject?)?
    var creatorTarget: Int?

    private(set) var decoded: [Int: AnyObject] = [:]
    /// Objects being initialized, so that what they lead to can refer back to them.
    private var pending: [Int: Unmanaged<AnyObject>] = [:]
    /// Placeholders that stand for no object, such as the first responder.
    private var empty: Set<Int> = []
    private var stack: [(object: Int, unkeyed: Int)] = []
    /// Bytes handed out by -decodeBytesForKey:returnedLength:, kept for the instantiation's life.
    var keptBytes: [NSData] = []
    /// The objects that stand for placeholders, which hear no -awakeFromNib.
    private(set) var standIns: [AnyObject] = []
    private(set) lazy var decoder = NibDecoder(self)

    init(archive: NibArchive, owner: AnyObject?, external: [String: AnyObject], bundle: Bundle?, directory: String?) {
        (self.archive, self.owner, self.external, self.bundle, self.directory) = (archive, owner, external, bundle, directory)
    }

    // MARK: The object being decoded

    var current: NibArchive.Object? { stack.last.map { archive.objects[$0.object] } }
    func value(_ key: String) -> NibArchive.Value? { current?.value(key) }

    func push(_ index: Int) { stack.append((index, 0)) }
    func pop() { stack.removeLast() }

    /// Keyed archivers number an object's unkeyed values: "$0", "$1" and on.
    func nextUnkeyedKey() -> String? {
        guard let last = stack.indices.last else { return nil }
        defer { stack[last].unkeyed += 1 }
        return "$\(stack[last].unkeyed)"
    }

    // MARK: Objects

    /// The object a value is or refers to.
    func object(_ value: NibArchive.Value?) -> AnyObject? {
        switch value {
        case .object(let index)?: return object(at: index)
        case .data(let bytes)?: return Data(bytes) as NSData
        case .string(let text)?: return text as NSString
        case .integer(let number)?: return NSNumber(value: number)
        case .double(let number)?: return NSNumber(value: number)
        case .bool(let flag)?: return NSNumber(value: flag)
        default: return nil
        }
    }

    /// The object at `index`, made the first time it is asked for.
    func object(at index: Int) -> AnyObject? {
        guard archive.objects.indices.contains(index), !empty.contains(index) else { return nil }
        if let object = decoded[index] { return object }
        if let allocation = pending[index] { return allocation.takeUnretainedValue() }
        push(index)
        defer { pop() }
        let made = make(archive.objects[index], at: index)
        if let made { decoded[index] = made } else { empty.insert(index) }
        return made
    }

    /// Whether the object at `index` is a placeholder.
    func isPlaceholder(_ index: Int) -> Bool {
        archive.objects.indices.contains(index) && archive.objects[index].className == "UIProxyObject"
    }

    private func string(_ key: String) -> String? { archive.string(value(key)) }

    private func make(_ entry: NibArchive.Object, at index: Int) -> AnyObject? {
        if index == creatorTarget, let creator {
            decoder.consulted = false
            if let made = creator(decoder) {
                guard decoder.consulted else {
                    NSException(name: .internalInconsistencyException,
                                reason: NibMessages.undecodedController, userInfo: nil).raise()
                    return nil
                }
                return made
            }
        }
        func data(_ key: String) -> [UInt8]? {
            if case .data(let bytes)? = value(key) { return bytes }
            return nil
        }
        switch entry.className {
        case "NSString", "NSLocalizableString":
            return String(decoding: data("NS.bytes") ?? [], as: UTF8.self) as NSString
        case "NSMutableString":
            return NSMutableString(string: String(decoding: data("NS.bytes") ?? [], as: UTF8.self))
        case "NSArray", "NSMutableArray", "NSOrderedSet", "NSMutableOrderedSet":
            let array = NSMutableArray()
            decoded[index] = array
            for element in entry.elementValues { if let item = object(element) { array.add(item) } }
            if entry.className.hasSuffix("OrderedSet") { return NSMutableOrderedSet(array: array as [AnyObject]) }
            return array
        case "NSSet", "NSMutableSet":
            let set = NSMutableSet()
            decoded[index] = set
            for element in entry.elementValues { if let item = object(element) { set.add(item) } }
            return set
        case "NSDictionary", "NSMutableDictionary":
            let dictionary = NSMutableDictionary()
            decoded[index] = dictionary
            let items = entry.elementValues
            for pair in stride(from: 0, to: items.count - 1, by: 2) {
                guard let key = object(items[pair]) as? NSCopying, let item = object(items[pair + 1]) else { continue }
                dictionary.setObject(item, forKey: key)
            }
            return dictionary
        case "NSNumber":
            switch value("NS.intval") ?? value("NS.dblval") ?? value("NS.boolval") {
            case .integer(let number)?: return NSNumber(value: number)
            case .double(let number)?: return NSNumber(value: number)
            case .bool(let flag)?: return NSNumber(value: flag)
            default: return NSNumber(value: 0)
            }
        case "NSData", "NSMutableData":
            return Data(data("NS.bytes") ?? data("NS.data") ?? []) as NSData
        case "NSNull":
            return NSNull()
        case "UIProxyObject":
            return placeholder(identifier: string("UIProxiedObjectIdentifier") ?? "")
        case "UIClassSwapper":
            return swappedObject(at: index)
        default:
            if NibClasses.isSegueTemplate(entry.className) { return instantiate(StoryboardSegueTemplate.self, at: index) }
            guard let cls = NibClasses.named(entry.className) ?? entry.fallbacks.lazy.compactMap({ NibClasses.named($0) }).first else {
                return nil
            }
            return instantiate(cls, at: index)
        }
    }

    /// What a placeholder stands for: the owner, the first responder (no
    /// object), or an object passed in under its identifier.
    ///
    /// QUIRK: with no owner, File's Owner is a plain NSObject, and a
    /// placeholder nothing was passed in for is the placeholder object
    /// itself; connections to either raise for an unknown key. Observed by
    /// instantiating a nib with a nil owner and without its external
    /// objects on Mac Catalyst 27.0, pinned by the nib checks in
    /// Tests/NibTests.swift.
    private func placeholder(identifier: String) -> AnyObject? {
        let standIn: AnyObject
        switch identifier {
        case NibPlaceholder.firstResponder:
            return nil
        case NibPlaceholder.filesOwner:
            standIn = owner ?? NSObject()
        default:
            if let object = external[identifier] {
                standIn = object
            } else {
                let proxy = NibProxyObject()
                proxy.identifier = identifier
                standIn = proxy
            }
        }
        standIns.append(standIn)
        return standIn
    }

    /// An object of a class the program names. A custom object, which
    /// Interface Builder only names, is made with -init.
    ///
    /// QUIRK: a custom object is sent -init, not -initWithCoder:, even when
    /// its class reads archives; observed on Mac Catalyst 27.0, pinned by
    /// the nib checks in Tests/NibTests.swift.
    private func swappedObject(at index: Int) -> AnyObject? {
        let original = string("UIOriginalClassName")
        let named = string("UIClassName").flatMap { NibClasses.named($0) }
        guard let cls = named ?? original.flatMap({ NibClasses.named($0) }) else { return nil }
        return instantiate(cls, at: index, withCoder: original != "UICustomObject")
    }

    /// Allocates an object of the class, so that what it leads to can
    /// refer back to it, then initializes it from the archive (or with
    /// -init, for a class that does not read archives).
    func instantiate(_ cls: AnyClass, at index: Int, withCoder: Bool = true) -> AnyObject? {
        guard let allocated = ObjCMessage.allocate(cls) else { return nil }
        pending[index] = Unmanaged.fromOpaque(allocated)
        defer { pending[index] = nil }
        let readsArchives = withCoder && class_respondsToSelector(cls, NSSelectorFromString("initWithCoder:"))
        return readsArchives ? ObjCMessage.initialize(allocated, coder: decoder) : ObjCMessage.initialize(allocated)
    }

    /// Whether an object stands in for a placeholder.
    func isStandIn(_ object: AnyObject) -> Bool { standIns.contains { $0 === object } }
}

/// Finding the classes a nib names.
enum NibClasses {
    /// The class of the name, or of the name in the main program's module.
    static func named(_ name: String) -> AnyClass? {
        if let cls = NSClassFromString(name) { return cls }
        // A Swift class of the main program, named without its module.
        if let executable = Bundle.main.executableURL?.lastPathComponent {
            let module = executable.map { $0.isLetter || $0.isNumber ? $0 : "_" }
            if let cls = NSClassFromString(String(module) + "." + name) { return cls }
        }
        return nil
    }

    /// Whether the class is one of the storyboard's segue templates.
    static func isSegueTemplate(_ name: String) -> Bool {
        name.hasPrefix("UIStoryboard") && name.hasSuffix("SegueTemplate")
    }
}

/// Loading and connecting nibs.
enum NibLoader {
    /// Makes a nib's objects; returns the top-level objects, placeholders
    /// left out, or nil if the archive is not a nib.
    static func instantiate(_ archive: NibArchive, owner: AnyObject?, external: [String: AnyObject] = [:],
                            bundle: Bundle?, directory: String?, configure: ((NibInstantiation) -> Void)? = nil) -> [AnyObject]? {
        guard let root = NibRoot(archive) else { return nil }
        let instantiation = NibInstantiation(archive: archive, owner: owner, external: external, bundle: bundle, directory: directory)
        configure?(instantiation)
        let objectIndexes = elements(root.objects, archive)
        let topIndexes = elements(root.topLevelObjects, archive)
        for index in topIndexes + objectIndexes { _ = instantiation.object(at: index) }

        // Runtime attributes first, then the connections, as the system does.
        for index in elements(root.keyValuePairs, archive) {
            guard let pair = NibKeyValuePair(archive, at: index),
                  let target = instantiation.object(at: pair.object) as? NSObject else { continue }
            target.setValue(instantiation.object(pair.value), forKeyPath: pair.keyPath)
        }
        for index in elements(root.connections, archive) {
            if let connection = NibConnection(archive, at: index) { connect(connection, instantiation) }
        }

        // Every object the nib made hears -awakeFromNib once, in the nib's
        // order; File's Owner and the other placeholders do not.
        var awoken = Set<ObjectIdentifier>()
        for index in objectIndexes where !instantiation.isPlaceholder(index) {
            guard let object = instantiation.object(at: index), !instantiation.isStandIn(object),
                  awoken.insert(ObjectIdentifier(object)).inserted else { continue }
            (object as? NSObject)?.awakeFromNib()
        }
        for index in elements(root.visibleWindows, archive) {
            guard let window = instantiation.object(at: index) else { continue }
            let message = NSSelectorFromString("makeKeyAndVisible")
            if window.responds(to: message) { ObjCMessage.send(window, message) }
        }
        return topIndexes.filter { !instantiation.isPlaceholder($0) }.compactMap { instantiation.object(at: $0) }
    }

    /// The indexes a list object of the archive holds.
    private static func elements(_ index: Int?, _ archive: NibArchive) -> [Int] {
        index.map { archive.objects[$0].elements } ?? []
    }

    private static func connect(_ connection: NibConnection, _ instantiation: NibInstantiation) {
        func object(_ index: Int?) -> AnyObject? {
            guard let index, let found = instantiation.object(at: index), !(found is NSNull) else { return nil }
            return found
        }
        switch connection {
        case .outlet(let source, let destination, let label):
            guard let source = object(source) as? NSObject else { return }
            source.setValue(object(destination), forKey: label)
        case .outletCollection(let source, let destinations, let label):
            guard let source = object(source) as? NSObject else { return }
            let items = (object(destinations) as? NSArray).map { NSArray(array: $0 as [AnyObject]) } ?? NSArray()
            source.setValue(items, forKey: label)
        case .event(let source, let destination, let selector, let events):
            guard let source = object(source) else { return }
            let target = object(destination)
            let action = NSSelectorFromString(selector)
            if source.responds(to: NSSelectorFromString("addTarget:action:forControlEvents:")) {
                ObjCMessage.addTarget(source, target, action: action, events: events == 0 ? 1 << 6 : events)
            } else if source.responds(to: NSSelectorFromString("addTarget:action:")) {
                ObjCMessage.addTarget(source, target, action: action)
            } else {
                if source.responds(to: NSSelectorFromString("setTarget:")) {
                    ObjCMessage.send(source, NSSelectorFromString("setTarget:"), object: target)
                }
                if source.responds(to: NSSelectorFromString("setAction:")) {
                    ObjCMessage.send(source, NSSelectorFromString("setAction:"), selector: action)
                }
            }
        }
    }

    /// The nib of the name in a bundle's resources and their Base and
    /// English localizations, and the directory it was found in.
    static func find(_ name: String, bundle: Bundle?) -> (archive: NibArchive, directory: String)? {
        let bundle = bundle ?? .main
        let resources = bundle.resourcePath ?? bundle.bundlePath
        for directory in NibFiles.directories(resources: resources) {
            if let archive = NibFiles.load(named: name, in: directory) { return (archive, directory) }
        }
        return nil
    }
}
