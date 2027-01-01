import AEPrivate
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

// Making descriptors, reading their data, and converting, comparing, flattening and printing them.

/// What bytes of a type make.
private func made(_ type: UInt32, _ bytes: [UInt8]) -> Result<Descriptor, Failure> {
    do {
        return .success(try Flattening.descriptor(type: type, bytes: bytes))
    } catch {
        return .failure(error)
    }
}

/// Makes a structure hold no value.
@_cdecl("AEInitializeDesc")
public func initializeDescriptor(_ descriptor: UnsafeMutableRawPointer?) {
    Desc.clear(descriptor)
}

/// Makes a descriptor of a type from bytes. The data of a list or a record makes that list or record again.
@_cdecl("AECreateDesc")
public func createDescriptor(_ type: UInt32, _ data: UnsafeRawPointer?, _ size: Int, _ result: UnsafeMutableRawPointer?) -> Int16 {
    guard let bytes = Desc.bytes(data, size) else {
        Desc.clear(result)
        return Failure.parameter.rawValue
    }
    return deliver(made(type, bytes), to: result)
}

/// Makes a descriptor from bytes someone else owns.
// QUIRK: the bytes are copied and the function that lets go of them is called at once, inside this call, and not
// again when the descriptor or a copy of it is disposed of. Observed on macOS 27.0 with four bytes. Pinned by
// TestDescriptors in Tests/main.m.
@_cdecl("AECreateDescFromExternalPtr")
public func createDescriptorFromExternal(_ type: UInt32, _ data: UnsafeRawPointer?, _ size: Int, _ dispose: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?, _ result: UnsafeMutableRawPointer?) -> Int32 {
    let made = createDescriptor(type, data, size, result)
    if made == 0, let dispose {
        unsafeBitCast(dispose, to: (@convention(c) (UnsafeRawPointer?, Int, UnsafeMutableRawPointer?) -> Void).self)(data, size, context)
    }
    return Int32(made)
}

/// Lets go of a descriptor's data and makes the structure hold no value.
@_cdecl("AEDisposeDesc")
public func disposeDescriptor(_ descriptor: UnsafeMutableRawPointer?) -> Int16 {
    Desc.dispose(descriptor)
    return 0
}

/// Makes a copy of a descriptor with data of its own.
@_cdecl("AEDuplicateDesc")
public func duplicateDescriptor(_ descriptor: UnsafeRawPointer?, _ result: UnsafeMutableRawPointer?) -> Int16 {
    guard let value = Desc.read(descriptor) else { return Failure.parameter.rawValue }
    Desc.write(value, to: result)
    return 0
}

/// Gives a descriptor another type and other data.
@_cdecl("AEReplaceDescData")
public func replaceDescriptorData(_ type: UInt32, _ data: UnsafeRawPointer?, _ size: Int, _ descriptor: UnsafeMutableRawPointer?) -> Int16 {
    guard let bytes = Desc.bytes(data, size) else { return Failure.parameter.rawValue }
    return Desc.change(descriptor) { (value: inout Descriptor) throws(Failure) in value = try Flattening.descriptor(type: type, bytes: bytes) }
}

/// The size of a descriptor's data. For a list or a record that is the size of its flattened form.
@_cdecl("AEGetDescDataSize")
public func descriptorDataSize(_ descriptor: UnsafeRawPointer?) -> Int {
    Desc.read(descriptor).map { Flattening.data(of: $0).count } ?? 0
}

/// Copies a descriptor's data, as much as there is room for.
@_cdecl("AEGetDescData")
public func descriptorData(_ descriptor: UnsafeRawPointer?, _ data: UnsafeMutableRawPointer?, _ maximumSize: Int) -> Int16 {
    guard let value = Desc.read(descriptor) else { return Failure.parameter.rawValue }
    Desc.copy(Flattening.data(of: value), to: data, limit: maximumSize)
    return 0
}

/// Copies a part of a descriptor's data: as much of the range as the data has.
@_cdecl("AEGetDescDataRange")
public func descriptorDataRange(_ descriptor: UnsafeRawPointer?, _ buffer: UnsafeMutableRawPointer?, _ offset: Int, _ length: Int) -> Int32 {
    guard let value = Desc.read(descriptor) else { return Int32(Failure.parameter.rawValue) }
    guard offset >= 0, length >= 0 else { return Int32(Failure.bufferTooSmall.rawValue) }
    let bytes = Flattening.data(of: value)
    if offset < bytes.count { Desc.copy(Array(bytes[offset...]), to: buffer, limit: length) }
    return 0
}

/// Whether a descriptor has keywords: a record of any type, or an Apple event.
@_cdecl("AECheckIsRecord")
public func checkIsRecord(_ descriptor: UnsafeRawPointer?) -> UInt8 {
    Desc.read(descriptor)?.isRecord == true ? 1 : 0
}

/// Whether two descriptors have the same type and the same data. Equal numbers of different types are not the same.
@_cdecl("AECompareDesc")
public func compareDescriptors(_ first: UnsafeRawPointer?, _ second: UnsafeRawPointer?, _ result: UnsafeMutablePointer<UInt8>?) -> Int32 {
    guard let first = Desc.read(first), let second = Desc.read(second) else { return Int32(Failure.parameter.rawValue) }
    result?.pointee = first == second ? 1 : 0
    return 0
}

// MARK: Conversion

/// The handlers for converting between types, for the application and for the system.
nonisolated(unsafe) var coercionHandlers = (application: HandlerTable(), system: HandlerTable())
let handlerLock = Lock()

private typealias PointerCoercion = @convention(c) (UInt32, UnsafeRawPointer?, Int, UInt32, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Int16
private typealias DescriptorCoercion = @convention(c) (UnsafeRawPointer?, UInt32, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Int16

/// A value as another type: itself for its own type and the wildcard, else by a handler someone installed for
/// the two types, else by the conversions that are built in.
func convert(_ value: Descriptor, to target: UInt32) -> Result<Descriptor, Failure> {
    if target == Code.wildcard || target == value.type { return .success(value) }
    let entry = handlerLock.with {
        coercionHandlers.application.lookup(first: value.type, second: target) ?? coercionHandlers.system.lookup(first: value.type, second: target)
    }
    if let entry, entry.handler != 0, let function = UnsafeRawPointer(bitPattern: entry.handler) {
        let context = UnsafeMutableRawPointer(bitPattern: entry.context)
        let called = Desc.withTemporary(.null) { result -> Int16 in
            if entry.takesDescriptor {
                return Desc.withTemporary(value) { source in
                    unsafeBitCast(function, to: DescriptorCoercion.self)(UnsafeRawPointer(source), target, context, result)
                }.result
            }
            let bytes = Flattening.data(of: value)
            return bytes.withUnsafeBytes { unsafeBitCast(function, to: PointerCoercion.self)(value.type, $0.baseAddress, bytes.count, target, context, result) }
        }
        if called.result == 0 { return .success(called.value) }
        if called.result != Failure.eventNotHandled.rawValue { return .failure(Failure(rawValue: called.result) ?? .coercion) }
    }
    _ = fileReferencesGiven
    do {
        return .success(try value.coerced(to: target))
    } catch {
        return .failure(error)
    }
}

/// Stores a converted value, or no value and the failure's number.
func deliver(_ converted: Result<Descriptor, Failure>, to result: UnsafeMutableRawPointer?) -> Int16 {
    switch converted {
    case .success(let value):
        Desc.write(value, to: result)
        return 0
    case .failure(let failure):
        Desc.clear(result)
        return failure.rawValue
    }
}

/// Converts data of one type to a descriptor of another.
@_cdecl("AECoercePtr")
public func coercePointer(_ type: UInt32, _ data: UnsafeRawPointer?, _ size: Int, _ target: UInt32, _ result: UnsafeMutableRawPointer?) -> Int16 {
    guard let bytes = Desc.bytes(data, size) else {
        Desc.clear(result)
        return Failure.parameter.rawValue
    }
    return deliver(made(type, bytes).flatMap { convert($0, to: target) }, to: result)
}

/// Converts a descriptor to another type.
@_cdecl("AECoerceDesc")
public func coerceDescriptor(_ descriptor: UnsafeRawPointer?, _ target: UInt32, _ result: UnsafeMutableRawPointer?) -> Int16 {
    guard let value = Desc.read(descriptor) else { return Failure.parameter.rawValue }
    return deliver(convert(value, to: target), to: result)
}

/// Installs a function that converts one type to another, in the application's table or the system's.
@_cdecl("AEInstallCoercionHandler")
public func installCoercionHandler(_ from: UInt32, _ to: UInt32, _ handler: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?, _ takesDescriptor: UInt8, _ isSystem: UInt8) -> Int16 {
    let entry = HandlerEntry(handler: UInt(bitPattern: handler), context: UInt(bitPattern: context), takesDescriptor: takesDescriptor != 0)
    handlerLock.with {
        if isSystem != 0 { coercionHandlers.system.install(entry, first: from, second: to) } else { coercionHandlers.application.install(entry, first: from, second: to) }
    }
    return 0
}

/// The function installed for converting exactly one type to another.
@_cdecl("AEGetCoercionHandler")
public func getCoercionHandler(_ from: UInt32, _ to: UInt32, _ handler: UnsafeMutablePointer<UnsafeRawPointer?>?, _ context: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ takesDescriptor: UnsafeMutablePointer<UInt8>?, _ isSystem: UInt8) -> Int16 {
    let found = handlerLock.with { (isSystem != 0 ? coercionHandlers.system : coercionHandlers.application).entry(first: from, second: to) }
    guard let found else { return Failure.handlerNotFound.rawValue }
    handler?.pointee = UnsafeRawPointer(bitPattern: found.handler)
    context?.pointee = UnsafeMutableRawPointer(bitPattern: found.context)
    takesDescriptor?.pointee = found.takesDescriptor ? 1 : 0
    return 0
}

/// Removes the function installed for converting one type to another, whichever function it is.
// QUIRK: the function named in the call does not have to be the installed one: the entry goes either way, where
// an event handler would stay. Observed on macOS 27.0. Pinned by TestCoercionHandlers in Tests/main.m.
@_cdecl("AERemoveCoercionHandler")
public func removeCoercionHandler(_ from: UInt32, _ to: UInt32, _ handler: UnsafeRawPointer?, _ isSystem: UInt8) -> Int16 {
    let removed = handlerLock.with {
        isSystem != 0
            ? coercionHandlers.system.remove(first: from, second: to, handler: 0)
            : coercionHandlers.application.remove(first: from, second: to, handler: 0)
    }
    return removed ? 0 : Failure.handlerNotFound.rawValue
}

// MARK: Flattening and printing

/// The size of a descriptor's flattened form.
@_cdecl("AESizeOfFlattenedDesc")
public func sizeOfFlattened(_ descriptor: UnsafeRawPointer?) -> Int {
    Desc.read(descriptor).map { Flattening.flatten($0).count } ?? 0
}

/// Writes a descriptor's flattened form into a place, and says how large the form is.
@_cdecl("AEFlattenDesc")
public func flattenDescriptor(_ descriptor: UnsafeRawPointer?, _ buffer: UnsafeMutableRawPointer?, _ bufferSize: Int, _ actualSize: UnsafeMutablePointer<Int>?) -> Int32 {
    guard let value = Desc.read(descriptor) else { return Int32(Failure.parameter.rawValue) }
    let bytes = Flattening.flatten(value)
    actualSize?.pointee = bytes.count
    guard bufferSize >= bytes.count else { return Int32(Failure.bufferTooSmall.rawValue) }
    Desc.copy(bytes, to: buffer, limit: bufferSize)
    return 0
}

private func unflatten(_ bytes: [UInt8], _ result: UnsafeMutableRawPointer?) -> Int32 {
    do {
        Desc.write(try Flattening.unflatten(bytes), to: result)
        return 0
    } catch {
        Desc.clear(result)
        return Int32(error.rawValue)
    }
}

/// Makes the descriptor a flattened form stands for. The form says how long it is.
@_cdecl("AEUnflattenDesc")
public func unflattenDescriptor(_ buffer: UnsafeRawPointer?, _ result: UnsafeMutableRawPointer?) -> Int32 {
    guard let buffer, let head = Desc.bytes(buffer, 16) else { return Int32(Failure.parameter.rawValue) }
    guard Array(head[0..<4]) == Array("dle2".utf8) else {
        Desc.clear(result)
        return Int32(Failure.parameter.rawValue)
    }
    let size = head[12..<16].reduce(0) { $0 << 8 | Int($1) }
    return unflatten(Desc.bytes(buffer, 16 + size) ?? [], result)
}

/// Makes the descriptor a flattened form of a known length stands for.
@_cdecl("AEUnflattenDescFromBytes")
public func unflattenDescriptorFromBytes(_ buffer: UnsafeRawPointer?, _ length: Int, _ result: UnsafeMutableRawPointer?) -> Int32 {
    guard let bytes = Desc.bytes(buffer, length) else { return Int32(Failure.parameter.rawValue) }
    return unflatten(bytes, result)
}

/// Writes a descriptor as text into a new handle of the Memory Manager, which the caller disposes of. The text
/// ends with a zero byte, which the handle's size counts.
///
/// The Memory Manager is in a framework beside this one, so its function for a new handle is looked for in what
/// the process has loaded. Where it is not there, no handle can be made.
@_cdecl("AEPrintDescToHandle")
public func printDescriptorToHandle(_ descriptor: UnsafeRawPointer?, _ result: UnsafeMutablePointer<UnsafeMutablePointer<UnsafeMutableRawPointer?>?>?) -> Int32 {
    guard let value = Desc.read(descriptor), let result else { return Int32(Failure.parameter.rawValue) }
    typealias NewHandle = @convention(c) (Int) -> UnsafeMutablePointer<UnsafeMutableRawPointer?>?
    let text = Array(value.printed.utf8) + [0]
    guard let symbol = dlsym(everythingLoaded, "NewHandle"),
          let handle = unsafeBitCast(symbol, to: NewHandle.self)(text.count) else {
        result.pointee = nil
        return Int32(Failure.truncated.rawValue)
    }
    Desc.copy(text, to: handle.pointee, limit: text.count)
    result.pointee = handle
    return 0
}
