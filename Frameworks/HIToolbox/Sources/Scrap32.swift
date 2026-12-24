// The Scrap Manager of the 32-bit HIToolbox off Apple platforms. Each
// ScrapRef names one of GraphiteScrap's scraps, kept by the process's
// registry; these functions check the references, convert the arguments
// and report GraphiteScrap's errors as result codes. A scrap's promise
// keeper is the program's C procedure, called with its own data.

#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteScrap
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50
/// badScrapRefErr.
private let badScrap: Int32 = -4990

/// The scraps the program has been given, by their references.
nonisolated(unsafe) private var references: [UInt: Scrap] = [:]

private func reference(_ scrap: Scrap) -> ScrapRef {
    let pointer = Unmanaged.passUnretained(scrap).toOpaque()
    references[UInt(bitPattern: pointer)] = scrap
    return ScrapRef(pointer)
}

private func scrap(_ reference: ScrapRef?) -> Scrap? {
    reference.flatMap { references[UInt(bitPattern: UnsafeRawPointer($0))] }
}

private func status(_ work: () throws(ScrapError) -> Void) -> Int32 {
    do { try work() } catch { return error.rawValue }
    return noError
}

// MARK: Scraps

/// LoadScrap: scraps are always in memory here.
@c(LoadScrap)
public func loadScrap() -> Int32 { noError }

/// UnloadScrap: scraps are always in memory here.
@c(UnloadScrap)
public func unloadScrap() -> Int32 { noError }

/// GetCurrentScrap: the clipboard's scrap.
@c(GetCurrentScrap)
public func getCurrentScrap(_ output: UnsafeMutablePointer<ScrapRef?>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = reference(ScrapRegistry.shared.clipboard)
    return noError
}

/// GetScrapByName: the scrap of a name, made the first time; with
/// kScrapClearNamedScrap it is emptied first.
@c(GetScrapByName)
public func getScrapByName(_ name: UnsafeRawPointer?, _ options: UInt32, _ output: UnsafeMutablePointer<ScrapRef?>?) -> Int32 {
    guard let output, let text = string(name) else { return parameterError }
    let found = ScrapRegistry.shared.scrap(named: text)
    if options & 1 != 0 { found.clear() }
    output.pointee = reference(found)
    return noError
}

/// ClearScrap: a scrap emptied of its flavors and its promise keeper.
@c(ClearScrap)
public func clearScrap(_ inOut: UnsafeMutablePointer<ScrapRef?>?) -> Int32 {
    guard let found = scrap(inOut?.pointee) else { return badScrap }
    found.clear()
    return noError
}

/// ClearCurrentScrap: the clipboard's scrap emptied.
@c(ClearCurrentScrap)
public func clearCurrentScrap() -> Int32 {
    ScrapRegistry.shared.clipboard.clear()
    return noError
}

// MARK: Flavors

/// PutScrapFlavor: bytes, a promise of them (no bytes), or a promise kept.
@c(PutScrapFlavor)
public func putScrapFlavor(_ reference: ScrapRef?, _ type: UInt32, _ flags: UInt32, _ size: Int,
                           _ data: UnsafeRawPointer?) -> Int32 {
    guard let found = scrap(reference) else { return badScrap }
    let bytes = data.map { Array(UnsafeRawBufferPointer(start: $0, count: max(size, 0))) }
    return status { () throws(ScrapError) in try found.put(type: type, flags: flags, size: size, bytes: bytes) }
}

/// GetScrapFlavorFlags: a flavor's flags, its promise not kept.
@c(GetScrapFlavorFlags)
public func getScrapFlavorFlags(_ reference: ScrapRef?, _ type: UInt32, _ flags: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let found = scrap(reference) else { return badScrap }
    guard let flags else { return parameterError }
    return status { () throws(ScrapError) in flags.pointee = try found.flags(of: type) }
}

/// GetScrapFlavorSize: a flavor's size, its promise kept if the size
/// isn't known.
@c(GetScrapFlavorSize)
public func getScrapFlavorSize(_ reference: ScrapRef?, _ type: UInt32, _ count: UnsafeMutablePointer<Int>?) -> Int32 {
    guard let found = scrap(reference) else { return badScrap }
    guard let count else { return parameterError }
    return status { () throws(ScrapError) in count.pointee = try found.size(of: type) }
}

/// GetScrapFlavorData: as many of a flavor's bytes as fit, its promise
/// kept; the count comes back as how many it has.
@c(GetScrapFlavorData)
public func getScrapFlavorData(_ reference: ScrapRef?, _ type: UInt32, _ count: UnsafeMutablePointer<Int>?,
                               _ destination: UnsafeMutableRawPointer?) -> Int32 {
    guard let found = scrap(reference) else { return badScrap }
    guard let count else { return parameterError }
    return status { () throws(ScrapError) in
        let bytes = try found.bytes(of: type)
        let copied = min(max(count.pointee, 0), bytes.count)
        if let destination, copied > 0 {
            bytes.withUnsafeBytes { destination.copyMemory(from: $0.baseAddress!, byteCount: copied) }
        }
        count.pointee = bytes.count
    }
}

/// GetScrapFlavorCount: how many flavors a scrap has.
@c(GetScrapFlavorCount)
public func getScrapFlavorCount(_ reference: ScrapRef?, _ count: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let found = scrap(reference) else { return badScrap }
    guard let count else { return parameterError }
    count.pointee = UInt32(found.flavors.count)
    return noError
}

/// GetScrapFlavorInfoList: the types and flags of as many flavors as the
/// list holds, in the order they were put; the count comes back as how
/// many were given.
@c(GetScrapFlavorInfoList)
public func getScrapFlavorInfoList(_ reference: ScrapRef?, _ count: UnsafeMutablePointer<UInt32>?,
                                   _ info: UnsafeMutablePointer<ScrapFlavorInfo>?) -> Int32 {
    guard let found = scrap(reference) else { return badScrap }
    guard let count else { return parameterError }
    let given = info == nil ? 0 : min(Int(count.pointee), found.flavors.count)
    for (index, flavor) in found.flavors.prefix(given).enumerated() {
        info![index] = ScrapFlavorInfo(flavorType: flavor.type, flavorFlags: flavor.flags)
    }
    count.pointee = UInt32(given)
    return noError
}

// MARK: Promises

/// SetScrapPromiseKeeper: the procedure asked for a scrap's promised
/// flavors, with the program's data; nil removes it.
@c(SetScrapPromiseKeeper)
public func setScrapPromiseKeeper(_ reference: ScrapRef?, _ keeper: ScrapPromiseKeeperUPP?, _ data: UnsafeRawPointer?) -> Int32 {
    guard let found = scrap(reference), let reference else { return badScrap }
    let userData = UnsafeMutableRawPointer(mutating: data)
    found.promiseKeeper = keeper.map { procedure in { type in procedure(reference, type, userData) } }
    return noError
}

/// CallInScrapPromises: every promise on the clipboard's scrap kept.
@c(CallInScrapPromises)
public func callInScrapPromises() -> Int32 {
    status { () throws(ScrapError) in try ScrapRegistry.shared.clipboard.keepPromises() }
}

@c(NewScrapPromiseKeeperUPP)
public func newScrapPromiseKeeperUPP(_ routine: ScrapPromiseKeeperProcPtr?) -> ScrapPromiseKeeperUPP? { routine }

@c(DisposeScrapPromiseKeeperUPP)
public func disposeScrapPromiseKeeperUPP(_ procedure: ScrapPromiseKeeperUPP?) {}

@c(InvokeScrapPromiseKeeperUPP)
public func invokeScrapPromiseKeeperUPP(_ reference: ScrapRef?, _ type: UInt32, _ data: UnsafeMutableRawPointer?,
                                        _ procedure: ScrapPromiseKeeperUPP?) -> Int32 {
    procedure?(reference, type, data) ?? parameterError
}
#endif
