// Pasteboard.h in HIServices on Linux: the Pasteboard Manager's calls over
// Graphite's pasteboards, which live in this process. Core Foundation's
// objects are taken and given as pointers.
#if !canImport(Darwin)
import CoreFoundation
import Foundation
import GraphiteScrap

private let noError: Int32 = 0
private let parameterError: Int32 = -50

/// A PasteboardRef.
public typealias PasteboardReference = OpaquePointer
/// A PasteboardPromiseKeeperProcPtr: the pasteboard, the item, the flavor's type and the program's context.
public typealias PromiseKeeperProcedure = @convention(c) (PasteboardReference?, UnsafeMutableRawPointer?, UnsafeRawPointer?,
                                                          UnsafeMutableRawPointer?) -> Int32

@_silgen_name("HIServicesCreatePasteboardObject")
private func createObject() -> PasteboardReference?

/// The pasteboard each reference stands for.
private final class PasteboardTable: @unchecked Sendable {
    static let shared = PasteboardTable()

    private let lock = NSLock()
    private var entries: [PasteboardReference: Pasteboard] = [:]

    subscript(_ reference: PasteboardReference?) -> Pasteboard? {
        get {
            guard let reference else { return nil }
            lock.lock()
            defer { lock.unlock() }
            return entries[reference]
        }
        set {
            guard let reference else { return }
            lock.lock()
            defer { lock.unlock() }
            entries[reference] = newValue
        }
    }
}

private var table: PasteboardTable { .shared }

// MARK: Core Foundation's objects

private func object(_ pointer: UnsafeRawPointer?) -> AnyObject? {
    pointer.map { Unmanaged<AnyObject>.fromOpaque($0).takeUnretainedValue() }
}

/// The text of a CFStringRef, or nil for NULL or another type.
private func text(_ pointer: UnsafeRawPointer?) -> String? {
    guard let found = object(pointer), CFGetTypeID(found) == CFStringGetTypeID() else { return nil }
    let string = unsafeBitCast(found, to: CFString.self), count = CFStringGetLength(string)
    guard count > 0 else { return "" }
    var units = [UInt16](repeating: 0, count: count)
    CFStringGetCharacters(string, CFRange(location: 0, length: count), &units)
    return String(decoding: units, as: UTF16.self)
}

private func makeString(_ text: String) -> CFString? {
    let units = Array(text.utf16)
    return CFStringCreateWithCharacters(nil, units, units.count)
}

private func owned(_ made: AnyObject) -> UnsafeMutableRawPointer { Unmanaged.passRetained(made).toOpaque() }

private func status(_ body: () throws(PasteboardError) -> Void) -> Int32 {
    do {
        try body()
        return noError
    } catch {
        return error.rawValue
    }
}

// MARK: References

/// PasteboardCreate: a reference to the pasteboard of a name, made if there is none yet; with no name
/// (kPasteboardUniqueName), a new pasteboard of a unique one.
@c(PasteboardCreate)
public func pasteboardCreate(_ name: UnsafeRawPointer?, _ output: UnsafeMutablePointer<PasteboardReference?>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = nil
    var given: String?
    if let name {
        guard let found = text(name) else { return parameterError }
        given = found
    }
    guard let made = createObject() else { return -108 }
    table[made] = Pasteboard(name: given)
    output.pointee = made
    return noError
}

/// The last reference to the object is gone. Its promise keeper can't be called any more.
@c(HIServicesPasteboardEnded)
public func pasteboardEnded(_ reference: PasteboardReference?) {
    table[reference]?.promiseKeeper = nil
    table[reference] = nil
}

/// PasteboardCopyName: the pasteboard's name, as a string the caller owns.
@c(PasteboardCopyName)
public func pasteboardCopyName(_ reference: PasteboardReference?, _ output: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let found = table[reference], let output, let name = makeString(found.name) else { return parameterError }
    output.pointee = owned(name)
    return noError
}

/// PasteboardSynchronize: takes up the pasteboard's contents as they are now, and says whether they changed since the
/// reference last did and whether the reference owns them.
@c(PasteboardSynchronize)
public func pasteboardSynchronize(_ reference: PasteboardReference?) -> UInt32 {
    table[reference]?.synchronize().rawValue ?? 0
}

/// PasteboardClear: empties the pasteboard and makes the reference its owner, which may then put flavors.
@c(PasteboardClear)
public func pasteboardClear(_ reference: PasteboardReference?) -> Int32 {
    guard let found = table[reference] else { return parameterError }
    found.clear()
    return noError
}

// MARK: Items and flavors

/// PasteboardGetItemCount.
@c(PasteboardGetItemCount)
public func pasteboardGetItemCount(_ reference: PasteboardReference?, _ output: UnsafeMutablePointer<UInt>?) -> Int32 {
    guard let found = table[reference], let output else { return parameterError }
    return status { () throws(PasteboardError) in output.pointee = UInt(try found.itemCount()) }
}

/// PasteboardGetItemIdentifier: the identifier of the item at an index from 1.
@c(PasteboardGetItemIdentifier)
public func pasteboardGetItemIdentifier(_ reference: PasteboardReference?, _ index: Int,
                                        _ output: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let found = table[reference], let output else { return parameterError }
    return status { () throws(PasteboardError) in output.pointee = UnsafeMutableRawPointer(bitPattern: try found.itemIdentifier(at: index)) }
}

/// PasteboardCopyItemFlavors: the types of an item's flavors in the order they were put, as an array of strings
/// the caller owns.
@c(PasteboardCopyItemFlavors)
public func pasteboardCopyItemFlavors(_ reference: PasteboardReference?, _ item: UnsafeMutableRawPointer?,
                                      _ output: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let found = table[reference], let output else { return parameterError }
    output.pointee = nil
    var types: [String] = []
    let result = status { () throws(PasteboardError) in types = try found.flavors(of: UInt(bitPattern: item)) }
    guard result == noError else { return result }
    guard let array = CFArrayCreateMutable(nil, 0, [kCFTypeArrayCallBacks]) else { return -108 }
    for type in types {
        guard let name = makeString(type) else { return -108 }
        CFArrayAppendValue(array, Unmanaged.passUnretained(name).toOpaque())
    }
    output.pointee = owned(array)
    return noError
}

/// PasteboardGetItemFlavorFlags.
@c(PasteboardGetItemFlavorFlags)
public func pasteboardGetItemFlavorFlags(_ reference: PasteboardReference?, _ item: UnsafeMutableRawPointer?, _ flavor: UnsafeRawPointer?,
                                         _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let found = table[reference], let type = text(flavor), let output else { return parameterError }
    return status { () throws(PasteboardError) in output.pointee = try found.flags(of: UInt(bitPattern: item), flavor: type) }
}

/// PasteboardCopyItemFlavorData: a flavor's bytes, as data the caller owns. The owner's promise keeper is asked for
/// a promised flavor's first.
@c(PasteboardCopyItemFlavorData)
public func pasteboardCopyItemFlavorData(_ reference: PasteboardReference?, _ item: UnsafeMutableRawPointer?, _ flavor: UnsafeRawPointer?,
                                         _ output: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let found = table[reference], let type = text(flavor), let output else { return parameterError }
    output.pointee = nil
    var bytes: [UInt8] = []
    let result = status { () throws(PasteboardError) in bytes = try found.bytes(of: UInt(bitPattern: item), flavor: type) }
    guard result == noError else { return result }
    guard let data = CFDataCreate(nil, bytes, bytes.count) else { return -108 }
    output.pointee = owned(data)
    return noError
}

/// PasteboardPutItemFlavor: adds a flavor to an item, and the item if it is new. No data (kPasteboardPromisedData)
/// promises it. Only the reference that cleared the pasteboard last may.
@c(PasteboardPutItemFlavor)
public func pasteboardPutItemFlavor(_ reference: PasteboardReference?, _ item: UnsafeMutableRawPointer?, _ flavor: UnsafeRawPointer?,
                                    _ data: UnsafeRawPointer?, _ flags: UInt32) -> Int32 {
    guard let found = table[reference], let type = text(flavor) else { return parameterError }
    var bytes: [UInt8]?
    if let data {
        guard let given = object(data), CFGetTypeID(given) == CFDataGetTypeID() else { return parameterError }
        let value = unsafeBitCast(given, to: CFData.self), count = CFDataGetLength(value)
        bytes = count > 0 ? Array(UnsafeBufferPointer(start: CFDataGetBytePtr(value), count: count)) : []
    }
    return status { () throws(PasteboardError) in try found.put(item: UInt(bitPattern: item), flavor: type, bytes: bytes, flags: flags) }
}

// MARK: Promises

/// PasteboardSetPromiseKeeper: the procedure asked for the data of the flavors the reference promises.
@c(PasteboardSetPromiseKeeper)
public func pasteboardSetPromiseKeeper(_ reference: PasteboardReference?, _ keeper: PromiseKeeperProcedure?,
                                       _ context: UnsafeMutableRawPointer?) -> Int32 {
    guard let found = table[reference], let keeper else { return parameterError }
    found.promiseKeeper = { item, flavor in
        guard let name = makeString(flavor) else { return }
        _ = keeper(reference, UnsafeMutableRawPointer(bitPattern: item), UnsafeRawPointer(Unmanaged.passUnretained(name).toOpaque()), context)
    }
    return noError
}

/// PasteboardResolvePromises: has the keeper put every flavor still promised, on one pasteboard or, for NULL
/// (kPasteboardResolveAllPromises), on all of them.
@c(PasteboardResolvePromises)
public func pasteboardResolvePromises(_ reference: PasteboardReference?) -> Int32 {
    guard let reference else {
        PasteboardStore.shared.resolveAllPromises()
        return noError
    }
    guard let found = table[reference] else { return parameterError }
    found.resolvePromises()
    return noError
}

// MARK: The paste location

/// PasteboardSetPasteLocation: where the one that pastes wants promised files put.
@c(PasteboardSetPasteLocation)
public func pasteboardSetPasteLocation(_ reference: PasteboardReference?, _ location: UnsafeRawPointer?) -> Int32 {
    guard let found = table[reference], let given = object(location), CFGetTypeID(given) == CFURLGetTypeID(),
          let string = CFURLGetString(unsafeBitCast(given, to: CFURL.self)) else { return parameterError }
    found.pasteLocation = text(UnsafeRawPointer(Unmanaged.passUnretained(string).toOpaque()))
    return noError
}

/// PasteboardCopyPasteLocation: the location set, as a URL the caller owns. With none set, the answer is
/// paramErr and no URL.
@c(PasteboardCopyPasteLocation)
public func pasteboardCopyPasteLocation(_ reference: PasteboardReference?, _ output: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = nil
    guard let found = table[reference], let location = found.pasteLocation, let string = makeString(location),
          let url = CFURLCreateWithString(nil, string, nil) else { return parameterError }
    output.pointee = owned(url)
    return noError
}
#endif
