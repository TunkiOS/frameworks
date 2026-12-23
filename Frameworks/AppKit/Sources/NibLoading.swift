#if os(macOS)
import AppKitPrivate
import Foundation
import ObjectiveC

// Making a nib's objects. The archive (AppKitPrivate's NibArchive) lists
// the objects as classes and keyed values; each is made once, the first
// time something refers to it, by sending its class +alloc and then
// -initWithCoder: with a NibDecoder positioned on its values. The
// allocation is known before it is initialized, so that the objects it
// leads to can refer back to it (a cell to its control, a subview to its
// superview). Interface Builder's stand-ins are replaced as they are met:
// placeholders become the owner, the application or objects passed in;
// window templates become windows; custom objects, views and class
// swappers become objects of the classes they name. Then the connections
// are made, every object made hears -awakeFromNib, and the windows marked
// visible are shown.

/// A value kept by reference, for the stored properties of classes
/// implemented with @implementation, which cannot hold a value whose size
/// another module decides.
final class NibBox<Value> {
    let value: Value
    init(_ value: Value) { self.value = value }
}

/// The classes of this library.
enum OwnClass {
    /// This library's file, for looking up its own symbols.
    nonisolated(unsafe) private static let library: UnsafeMutableRawPointer? = {
        var info = Dl_info()
        guard dladdr(#dsohandle, &info) != 0, let path = info.dli_fname else { return nil }
        return dlopen(path, RTLD_NOLOAD | RTLD_LAZY | RTLD_FIRST)
    }()

    /// The class of the name this library defines, which comes before one
    /// of the same name in another library of the process.
    static func named(_ name: String) -> AnyClass? {
        guard let library, let symbol = dlsym(library, "OBJC_CLASS_$_" + name) else { return nil }
        return unsafeBitCast(symbol, to: AnyClass.self)
    }
}

/// objc_msgSend, cast to each signature it is sent with.
enum ObjCMessage {
    nonisolated(unsafe) static let send: UnsafeMutableRawPointer = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "objc_msgSend")!

    /// +alloc of a class: an uninitialized object, owned by the caller.
    static func allocate(_ cls: AnyClass) -> UnsafeMutableRawPointer? {
        typealias Alloc = @convention(c) (AnyClass, Selector) -> UnsafeMutableRawPointer?
        return unsafeBitCast(send, to: Alloc.self)(cls, NSSelectorFromString("alloc"))
    }

    /// An initializer with no arguments, consuming the allocation.
    static func initialize(_ allocated: UnsafeMutableRawPointer, _ selector: Selector) -> AnyObject? {
        typealias Init = @convention(c) (UnsafeMutableRawPointer, Selector) -> UnsafeMutableRawPointer?
        return unsafeBitCast(send, to: Init.self)(allocated, selector).map { Unmanaged<AnyObject>.fromOpaque($0).takeRetainedValue() }
    }

    /// -initWithCoder:, consuming the allocation.
    static func initialize(_ allocated: UnsafeMutableRawPointer, coder: NSCoder) -> AnyObject? {
        typealias Init = @convention(c) (UnsafeMutableRawPointer, Selector, NSCoder) -> UnsafeMutableRawPointer?
        return unsafeBitCast(send, to: Init.self)(allocated, NSSelectorFromString("initWithCoder:"), coder)
            .map { Unmanaged<AnyObject>.fromOpaque($0).takeRetainedValue() }
    }

    /// -initWithFrame:, consuming the allocation.
    static func initialize(_ allocated: UnsafeMutableRawPointer, frame: NSRect) -> AnyObject? {
        typealias Init = @convention(c) (UnsafeMutableRawPointer, Selector, NSRect) -> UnsafeMutableRawPointer?
        return unsafeBitCast(send, to: Init.self)(allocated, NSSelectorFromString("initWithFrame:"), frame)
            .map { Unmanaged<AnyObject>.fromOpaque($0).takeRetainedValue() }
    }

    /// -initWithContentRect:styleMask:backing:defer:, consuming the allocation.
    static func initialize(_ allocated: UnsafeMutableRawPointer, contentRect: NSRect, style: UInt, backing: UInt) -> AnyObject? {
        typealias Init = @convention(c) (UnsafeMutableRawPointer, Selector, NSRect, UInt, UInt, Bool) -> UnsafeMutableRawPointer?
        return unsafeBitCast(send, to: Init.self)(allocated, NSSelectorFromString("initWithContentRect:styleMask:backing:defer:"),
                                                  contentRect, style, backing, true)
            .map { Unmanaged<AnyObject>.fromOpaque($0).takeRetainedValue() }
    }

    /// -initWithIdentifier:source:destination:, consuming the allocation.
    static func initialize(_ allocated: UnsafeMutableRawPointer, segue identifier: String, source: Any, destination: Any) -> AnyObject? {
        typealias Init = @convention(c) (UnsafeMutableRawPointer, Selector, NSString, AnyObject, AnyObject) -> UnsafeMutableRawPointer?
        return unsafeBitCast(send, to: Init.self)(allocated, NSSelectorFromString("initWithIdentifier:source:destination:"),
                                                  identifier as NSString, source as AnyObject, destination as AnyObject)
            .map { Unmanaged<AnyObject>.fromOpaque($0).takeRetainedValue() }
    }

    /// A message that takes a selector, such as -setAction:.
    static func send(_ receiver: AnyObject, _ selector: Selector, selector argument: Selector?) {
        typealias Send = @convention(c) (AnyObject, Selector, Selector?) -> Void
        unsafeBitCast(send, to: Send.self)(receiver, selector, argument)
    }

    /// A message that takes an object, such as -setTarget:.
    static func send(_ receiver: AnyObject, _ selector: Selector, object argument: AnyObject?) {
        typealias Send = @convention(c) (AnyObject, Selector, AnyObject?) -> Void
        unsafeBitCast(send, to: Send.self)(receiver, selector, argument)
    }
}

/// One instantiation of a nib: the objects made so far, and what the
/// placeholders stand for.
final class NibInstantiation {
    let archive: NibArchive
    let owner: AnyObject?
    let external: [String: AnyObject]
    /// The bundle and directory the nib came from, for the resources it names.
    let bundle: Bundle?
    let directory: String?
    /// Makes the object at `creatorTarget` from its archive instead of -initWithCoder:, when it gives one.
    var creator: ((NSCoder) -> Any?)?
    var creatorTarget: Int?

    private(set) var decoded: [Int: AnyObject] = [:]
    /// Objects being initialized, so that what they lead to can refer back to them.
    private var pending: [Int: Unmanaged<AnyObject>] = [:]
    /// Placeholders that stand for no object, such as the first responder.
    private var empty: Set<Int> = []
    private var stack: [(object: Int, unkeyed: Int)] = []
    /// The objects that hear -awakeFromNib, in the order they were made.
    private(set) var made: [AnyObject] = []
    /// Bytes handed out by -decodeBytesForKey:returnedLength:, kept for the instantiation's life.
    var keptBytes: [Data] = []
    let root: Int?
    private(set) lazy var decoder = NibDecoder(self)

    init(archive: NibArchive, owner: AnyObject?, external: [String: AnyObject], bundle: Bundle?, directory: String?) {
        (self.archive, self.owner, self.external, self.bundle, self.directory) = (archive, owner, external, bundle, directory)
        root = NibObjectData(archive)?.root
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
        default: return nil
        }
    }

    /// The object at `index`, made the first time it is asked for.
    func object(at index: Int) -> AnyObject? {
        guard archive.objects.indices.contains(index), !empty.contains(index) else { return nil }
        if let object = decoded[index] { return object }
        if let allocation = pending[index] { return allocation.takeUnretainedValue() }
        if index == root, let owner { return owner }
        push(index)
        defer { pop() }
        let made = make(archive.objects[index], at: index)
        if let made { decoded[index] = made } else { empty.insert(index) }
        return made
    }

    private func string(_ key: String) -> String? { archive.string(value(key)) }

    private func make(_ entry: NibArchive.Object, at index: Int) -> AnyObject? {
        if index == creatorTarget, let creator, let made = creator(decoder) as AnyObject? {
            self.made.append(made)
            return made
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
        case "NSFont":
            return NibResources.font(name: string("NSName"), size: archive.number(value("NSSize"))?.real ?? 0)
        case "NSCustomObject":
            return customObject()
        case "NSNibExternalObjectPlaceholder":
            guard let identifier = string("NSExternalObjectPlaceholderIdentifier") else { return nil }
            return external[identifier]
        case "NSCustomResource":
            return NibResources.resource(className: string("NSClassName"), name: string("NSResourceName"), instantiation: self)
        case "NSClassSwapper":
            // An object of a class the program names, decoded as the class
            // it stands in for.
            let named: AnyClass? = string("NSClassName").flatMap { NibClasses.named($0, module: moduleName()) }
            guard let cls = named ?? string("NSOriginalClassName").flatMap({ NibClasses.named($0) }) else { return nil }
            if archive.number(value("NSInitializeWithInit"))?.integer == 1 { return instantiate(cls, at: index, withCoder: false) }
            return instantiate(cls, at: index)
        case "NSWindowTemplate":
            return NibWindows.window(from: self, at: index)
        case "NSCustomView":
            return customView(at: index)
        case "IBClassReference":
            return nil
        default:
            if NibClasses.isSegueTemplate(entry.className) { return instantiate(StoryboardSegueTemplate.self, at: index) }
            if let cls = NibClasses.named(entry.className) ?? entry.fallbacks.lazy.compactMap({ NibClasses.named($0) }).first {
                return instantiate(cls, at: index)
            }
            // A view of a class missing here is a plain view, so that what it holds still shows.
            if value("NSvFlags") != nil || value("NSFrame") != nil || value("NSFrameSize") != nil {
                return instantiate(NSView.self, at: index)
            }
            return nil
        }
    }

    /// The module Interface Builder recorded for the current object's class.
    private func moduleName() -> String? {
        guard let reference = current?.reference("IBClassReference"), archive.objects.indices.contains(reference) else { return nil }
        return archive.string("IBModuleName", of: archive.objects[reference])
    }

    /// An object Interface Builder only names: the first responder, the
    /// application, or an object of a class made with -init.
    private func customObject() -> AnyObject? {
        guard let name = string("NSClassName"), name != "FirstResponder", name != "NSFirstResponder" else { return nil }
        guard let cls = NibClasses.named(name, module: moduleName()) else { return nil }
        if cls is NSApplication.Type { return NSApplication.shared }
        guard let index = stack.last?.object else { return nil }
        return instantiate(cls, at: index, withCoder: false)
    }

    /// A view of a class the program names, made with -initWithFrame: and
    /// given the archived view's subviews and flags.
    private func customView(at index: Int) -> AnyObject? {
        let name = string("NSClassName") ?? "NSView"
        guard let cls = NibClasses.named(name, module: moduleName()) ?? NibClasses.named("NSView"),
              let allocated = ObjCMessage.allocate(cls) else { return nil }
        pending[index] = Unmanaged.fromOpaque(allocated)
        let made = ObjCMessage.initialize(allocated, frame: NibViews.frame(decoder))
        pending[index] = nil
        guard let view = made as? NSView else { return made }
        decoded[index] = view
        view.applyArchivedState(decoder, keepingAutoresizesSubviews: true)
        self.made.append(view)
        return view
    }

    /// Allocates an object of the class, so that what it leads to can
    /// refer back to it, then initializes it from the archive (or with
    /// -init, for a class that does not read archives).
    func instantiate(_ cls: AnyClass, at index: Int, withCoder: Bool = true) -> AnyObject? {
        guard let allocated = ObjCMessage.allocate(cls) else { return nil }
        pending[index] = Unmanaged.fromOpaque(allocated)
        let readsArchives = withCoder && class_respondsToSelector(cls, NSSelectorFromString("initWithCoder:"))
        let made = readsArchives ? ObjCMessage.initialize(allocated, coder: decoder)
            : ObjCMessage.initialize(allocated, NSSelectorFromString("init"))
        pending[index] = nil
        if let made { self.made.append(made) }
        return made
    }

    /// Records an object made for an index outside -initWithCoder:, such as
    /// a window made from its template, before what it holds is decoded.
    func publish(_ object: AnyObject, at index: Int) {
        decoded[index] = object
        made.append(object)
    }
}

/// Finding the classes a nib names.
enum NibClasses {
    /// The class of the name, or of the name in the module.
    static func named(_ name: String, module: String? = nil) -> AnyClass? {
        if let module, !module.isEmpty, let cls = NSClassFromString("\(module).\(name)") { return cls }
        if let cls = OwnClass.named(name) ?? NSClassFromString(name) { return cls }
        // A Swift class of the main program, named without its module.
        if let executable = Bundle.main.executableURL?.lastPathComponent {
            let module = executable.map { $0.isLetter || $0.isNumber ? $0 : "_" }
            if let cls = NSClassFromString(String(module) + "." + name) { return cls }
        }
        return nil
    }

    /// Whether the class is one of the storyboard's segue templates.
    static func isSegueTemplate(_ name: String) -> Bool {
        name.hasPrefix("NSStoryboard") && name.hasSuffix("SegueTemplate")
    }
}

/// Loading and connecting nibs.
enum NibLoader {
    /// What nibs loaded without a place for their top-level objects made,
    /// kept as long as the program runs.
    nonisolated(unsafe) static var kept: [AnyObject] = []

    /// Makes a nib's objects; returns the top-level objects (those whose
    /// parent is File's Owner), placeholders left out, or nil if the nib has
    /// no object data.
    static func instantiate(_ archive: NibArchive, owner: AnyObject?, external: [String: AnyObject] = [:],
                            bundle: Bundle?, directory: String?, configure: ((NibInstantiation) -> Void)? = nil) -> [AnyObject]? {
        guard let data = NibObjectData(archive) else { return nil }
        let instantiation = NibInstantiation(archive: archive, owner: owner, external: external, bundle: bundle, directory: directory)
        configure?(instantiation)
        instantiation.push(data.index)
        let objects = list(data.objectsList, instantiation)
        let parents = list(data.parentsList, instantiation)
        let visible = list(data.visibleWindowsList, instantiation)
        instantiation.pop()
        // Bindings come last, once every outlet they may go through is set.
        let connections = data.connections.compactMap { NibConnection(archive, at: $0) }
        for connection in connections { connect(connection, instantiation) }
        for connection in connections { bind(connection, instantiation) }
        let placeholders = ([owner] + external.values.map { $0 }).compactMap { $0 }
        func isPlaceholder(_ object: AnyObject) -> Bool { placeholders.contains { $0 === object } }
        var awoken: [ObjectIdentifier: Bool] = [:]
        for object in instantiation.made where !isPlaceholder(object) && awoken.updateValue(true, forKey: ObjectIdentifier(object)) == nil {
            (object as? NSObject)?.awakeFromNib()
        }
        // File's Owner hears it too, once its outlets are connected.
        if let owner = owner as? NSObject { owner.awakeFromNib() }
        for case let window as NSWindow in visible { window.makeKeyAndOrderFront(nil) }
        let rootObject = instantiation.root.flatMap { instantiation.object(at: $0) } ?? owner
        var top: [AnyObject] = []
        for (object, parent) in zip(objects, parents) where parent === rootObject && !(object is NSNull) && !isPlaceholder(object) {
            if !top.contains(where: { $0 === object }) { top.append(object) }
        }
        return top
    }

    /// The objects a list in the object data names, in order; a placeholder
    /// for nothing keeps its place as NSNull.
    private static func list(_ index: Int?, _ instantiation: NibInstantiation) -> [AnyObject] {
        guard let index else { return [] }
        return instantiation.archive.objects[index].elements.map { instantiation.object(at: $0) ?? NSNull() }
    }

    private static func connect(_ connection: NibConnection, _ instantiation: NibInstantiation) {
        func object(_ index: Int?) -> AnyObject? {
            guard let index, let found = instantiation.object(at: index), !(found is NSNull) else { return nil }
            return found
        }
        switch connection {
        case .outlet(let source, let destination, let label):
            guard let source = object(source) as? NSObject else { return }
            let value = object(destination)
            if let receiver = source as? NibOutletReceiving, receiver.receiveOutlet(label, value) { return }
            source.setValue(value, forKey: label)
        case .action(let source, let destination, let selector):
            guard let source = object(source) else { return }
            ObjCMessage.send(source, NSSelectorFromString("setAction:"), selector: NSSelectorFromString(selector))
            ObjCMessage.send(source, NSSelectorFromString("setTarget:"), object: object(destination))
        case .auxiliaryAction(let source, let destination, let selector, let trigger):
            guard let source = object(source), let setter = NibConnection.setter(trigger) else { return }
            let message = NSSelectorFromString(setter)
            if source.responds(to: message) { ObjCMessage.send(source, message, selector: NSSelectorFromString(selector)) }
            ObjCMessage.send(source, NSSelectorFromString("setTarget:"), object: object(destination))
        case .runtimeAttributes(let target, let keyPaths, let values):
            guard let target = object(target) as? NSObject else { return }
            for (keyPath, value) in zip(keyPaths, values) { target.setValue(object(value), forKeyPath: keyPath) }
        case .help(let destination, let marker, let text):
            let message = NSSelectorFromString("setToolTip:")
            guard marker == "NSToolTipHelpKey", let destination = object(destination), destination.responds(to: message) else { return }
            ObjCMessage.send(destination, message, object: text as NSString)
        case .binding:
            break
        @unknown default:
            break
        }
    }

    /// Makes a Cocoa binding.
    private static func bind(_ connection: NibConnection, _ instantiation: NibInstantiation) {
        guard case .binding(let source, let destination, let binding, let keyPath, let options) = connection,
              let source = instantiation.object(at: source) as? NSObject, let destination = instantiation.object(at: destination) else { return }
        let settings = options.flatMap { instantiation.object(at: $0) } as? [NSBindingOption: Any]
        source.bind(NSBindingName(binding), to: destination, withKeyPath: keyPath, options: settings)
    }

    /// The nib of the name in a bundle's resources and their Base and
    /// English localizations, and the directory it was found in.
    static func find(_ name: String, bundle: Bundle?) -> (archive: NibArchive, directory: String)? {
        let bundle = bundle ?? .main
        guard let resources = bundle.resourcePath else { return nil }
        // A bundle without a Resources folder keeps its resources at the top.
        for directory in NibFiles.directories(resources: resources) + [bundle.bundlePath] {
            if let archive = NibFiles.load(named: name, in: directory) { return (archive, directory) }
        }
        return nil
    }
}

/// Making the resources a nib names.
enum NibResources {
    /// A font by name; the system font for the system's names or a name not known.
    static func font(name: String?, size: Double) -> NSFont {
        let size = CGFloat(size)
        if let name, !name.hasPrefix("."), let font = NSFont.font(withName: name, size: size) { return font }
        if let name, name.contains("Bold") { return NSFont.boldSystemFont(ofSize: size) }
        return NSFont.systemFont(ofSize: size)
    }

    /// An image or color of the program's, by name.
    static func resource(className: String?, name: String?, instantiation: NibInstantiation) -> AnyObject? {
        guard let name else { return nil }
        // Colors from asset catalogs are not read here.
        if className == "NSColor" { return nil }
        if let image = NSImage.imageNamed(NSImage.Name(name)) { return image }
        let extensions = ["png", "pdf", "tiff", "tif", "jpg", "jpeg", "gif", "icns"]
        let directories = [instantiation.directory, instantiation.archive.wrapper, instantiation.bundle?.resourcePath].compactMap { $0 }
        for directory in directories {
            let candidates = (name as NSString).pathExtension.isEmpty ? extensions.flatMap { [name + "@2x." + $0, name + "." + $0] } : [name]
            for candidate in candidates {
                let path = directory + "/" + candidate
                if FileManager.default.fileExists(atPath: path), let image = NSImage(contentsOfFile: path) {
                    _ = image.setName(NSImage.Name(name))
                    return image
                }
            }
        }
        return nil
    }
}
#endif
