// Core Foundation's objects behind the references of Core Graphics
// on Linux. Silica's library has the C functions, whose references
// point at its own objects unless a runtime puts others in their place, as
// this does: an instance of a Core Foundation type for each.
#if !canImport(Darwin)
import CoreFoundation
import Foundation
import SilicaCoreGraphicsABI

@_silgen_name("CoreGraphicsFirstType")
private func firstType() -> UInt

@_silgen_name("CoreGraphicsCreateObject")
private func createObject(_ kind: UInt32) -> UnsafeRawPointer?

@_silgen_name("CoreGraphicsConstant")
private func constantString(_ name: UnsafePointer<CChar>) -> UnsafeRawPointer?

/// What each Core Foundation object stands for, by its address.
private final class ObjectTable: @unchecked Sendable {

    static let shared = ObjectTable()

    private let lock = NSLock()
    private var objects: [UnsafeRawPointer: AnyObject] = [:]

    subscript(_ pointer: UnsafeRawPointer) -> AnyObject? {
        get {
            lock.lock()
            defer { lock.unlock() }
            return objects[pointer]
        }
        set {
            lock.lock()
            defer { lock.unlock() }
            objects[pointer] = newValue
        }
    }

    /// Takes an object out. It goes after the lock is open: as it does, it may let others go.
    func remove(_ pointer: UnsafeRawPointer) -> AnyObject? {
        lock.lock()
        defer { lock.unlock() }
        return objects.removeValue(forKey: pointer)
    }
}

/// Called as the last reference to an object goes.
@c(CoreGraphicsObjectEnded)
public func objectEnded(_ pointer: UnsafeRawPointer?) {
    guard let pointer else { return }
    withExtendedLifetime(ObjectTable.shared.remove(pointer)) {}
}

/// Called as the library is loaded.
@c(CoreGraphicsConnect)
public func connect() {
    CoreGraphicsObjects.typeIDBase = firstType()
    CoreGraphicsObjects.wrap = { object in
        guard let kind = CoreGraphicsObjects.kind(of: object), let made = createObject(UInt32(kind.rawValue)) else { return object }
        ObjectTable.shared[made] = object
        return Unmanaged<AnyObject>.fromOpaque(made).takeRetainedValue()
    }
    CoreGraphicsObjects.unwrap = { ObjectTable.shared[UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque())] }
    CoreGraphicsObjects.coreFoundation = CoreFoundationBridge(
        string: { reference in
            let string: CFString = value(reference)
            let length = CFStringGetLength(string)
            var characters = [UniChar](repeating: 0, count: length)
            CFStringGetCharacters(string, CFRange(location: 0, length: length), &characters)
            return String(decoding: characters, as: UTF16.self)
        },
        makeString: { string in
            let characters = Array(string.utf16)
            return owned(CFStringCreateWithCharacters(nil, characters, characters.count))
        },
        data: { reference in
            let data: CFData = value(reference)
            return CFDataGetBytePtr(data).map { Array(UnsafeBufferPointer(start: $0, count: CFDataGetLength(data))) } ?? []
        },
        makeData: { owned(CFDataCreate(nil, $0, $0.count)) },
        filePath: { reference in
            let url: CFURL = value(reference)
            var bytes = [UInt8](repeating: 0, count: 4096)
            guard CFURLGetFileSystemRepresentation(url, true, &bytes, bytes.count) else { return nil }
            return String(decoding: bytes.prefix { $0 != 0 }, as: UTF8.self)
        },
        array: { reference in
            let array: CFArray = value(reference)
            return (0 ..< CFArrayGetCount(array)).compactMap { CFArrayGetValueAtIndex(array, $0) }
        },
        makeArray: { values in
            var values = values.map { Optional($0) }
            var callbacks = kCFTypeArrayCallBacks
            return owned(CFArrayCreate(nil, &values, values.count, &callbacks))
        },
        constant: { constantString($0) }
    )
}

/// The object a reference of Core Foundation's points at.
private func value<T: AnyObject>(_ reference: UnsafeRawPointer) -> T {
    Unmanaged<T>.fromOpaque(reference).takeUnretainedValue()
}

/// A reference to a new object, which the caller owns.
private func owned<T: AnyObject>(_ object: T?) -> UnsafeRawPointer? {
    object.map { UnsafeRawPointer(Unmanaged.passRetained($0).toOpaque()) }
}
#endif
