import Foundation
import SharedFileListPrivate

// The lists and items that the functions give out are Objective-C objects of the classes here, which Core
// Foundation asks for their type.

@_silgen_name("_CFRuntimeRegisterClass")
private func registerRuntimeClass(_ record: UnsafeRawPointer) -> CFTypeID

/// A Core Foundation type with a name.
///
/// Apple's SDK has no header for the registration. The record is as the portable Core Foundation lays it out: a
/// version, a name, and functions, none of which is called for an Objective-C object. The runtime keeps it for good.
private func makeType(_ name: StaticString) -> CFTypeID {
    let record = UnsafeMutableRawPointer.allocate(byteCount: 12 * 8, alignment: 8)
    record.initializeMemory(as: UInt.self, repeating: 0, count: 12)
    record.storeBytes(of: UnsafeRawPointer(name.utf8Start), toByteOffset: 8, as: UnsafeRawPointer.self)
    return registerRuntimeClass(record)
}

enum ObjectType {
    static let list = makeType("LSSharedFileList"), item = makeType("LSSharedFileListItem")
}

/// Everything the lists and items hold changes under this one lock.
let stateLock = NSRecursiveLock()

func locked<Result>(_ body: () -> Result) -> Result {
    stateLock.lock()
    defer { stateLock.unlock() }
    return body()
}

/// What an LSSharedFileListItemRef points to: an address, and what is shown and kept for it.
final class SharedItem: NSObject, @unchecked Sendable {
    /// The number the item's list gave it.
    var id: UInt32 = 0
    var url: NSURL
    var name: String?
    /// The icon the item was given, which is only kept and handed back.
    var icon: UnsafeMutableRawPointer?
    var properties: [String: AnyObject] = [:]

    init(url: NSURL) { self.url = url }

    @objc(_cfTypeID) func coreFoundationType() -> CFTypeID { ObjectType.item }

    /// The name the item was given, or one read from its address.
    var shownName: String {
        name ?? DisplayName.fallback(forAddress: url.absoluteString ?? "")
    }
}

/// What an LSSharedFileListRef points to: the items under one name, for this process alone.
final class SharedList: NSObject, @unchecked Sendable {
    typealias Callback = @convention(c) (Unmanaged<SharedList>, UnsafeMutableRawPointer?) -> Void

    let kind: ListKind
    private(set) var items: ItemList<SharedItem>
    private var properties: [String: AnyObject] = [:]
    private var observers = Observers()
    private var runLoops: [UInt: CFRunLoop] = [:]

    private init(name: String) {
        kind = ListKind(name: name)
        items = ItemList(limit: kind.defaultLimit)
    }

    @objc(_cfTypeID) func coreFoundationType() -> CFTypeID { ObjectType.list }

    nonisolated(unsafe) private static var lists: [String: SharedList] = [:]

    /// The one list of a name, made the first time it is asked for.
    static func named(_ name: String) -> SharedList {
        locked {
            if let list = lists[name] { return list }
            let list = SharedList(name: name)
            lists[name] = list
            return list
        }
    }

    /// Whether an item is one of this list's now.
    func holds(_ item: SharedItem) -> Bool {
        items.index(of: item.id).map { items.entries[$0].payload === item } ?? false
    }

    /// The item that stands for an address, if the list has one.
    func item(forKey key: String) -> SharedItem? {
        items.entries.first { $0.key == key }?.payload
    }

    /// Changes the items, and tells the observers when the change was one.
    func change<Result>(_ body: (inout ItemList<SharedItem>) -> Result) -> Result {
        locked {
            let before = items.seed
            let result = body(&items)
            if items.seed != before { tellObservers() }
            return result
        }
    }

    // MARK: Properties

    func property(_ name: String) -> AnyObject? {
        locked {
            if name == PropertyName.maximumAmount { return items.limit.map { NSNumber(value: $0) } }
            return properties[name]
        }
    }

    func setProperty(_ name: String, _ value: AnyObject?) {
        guard name == PropertyName.maximumAmount else { return locked { properties[name] = value } }
        let limit = (value as? NSNumber).map(\.intValue) ?? kind.defaultLimit
        _ = change { $0.setLimit(limit) }
    }

    // MARK: Observers

    func addObserver(_ observer: Observer, on loop: CFRunLoop) {
        locked {
            observers.add(observer)
            runLoops[observer.runLoop] = loop
        }
    }

    func removeObserver(_ observer: Observer) {
        locked {
            guard observers.remove(observer) else { return }
            if !observers.all.contains(where: { $0.runLoop == observer.runLoop }) { runLoops[observer.runLoop] = nil }
        }
    }

    /// Has every observer's function called on its run loop, with the list and what it registered.
    private func tellObservers() {
        for observer in observers.all {
            guard let loop = runLoops[observer.runLoop], let function = UnsafeRawPointer(bitPattern: observer.callback) else { continue }
            let context = UnsafeMutableRawPointer(bitPattern: observer.context)
            CFRunLoopPerformBlock(loop, observer.mode as CFString) {
                unsafeBitCast(function, to: Callback.self)(Unmanaged.passUnretained(self), context)
            }
            CFRunLoopWakeUp(loop)
        }
    }
}
