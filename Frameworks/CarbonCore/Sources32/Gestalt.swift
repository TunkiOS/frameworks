// The Gestalt Manager in the 32-bit CarbonCore off Apple platforms, over
// CarbonCorePrivate's table. It answers as Mac OS X 10.5.8 does, the last
// system whose CarbonCore programs for both processors ran on.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate
import Foundation

private func standardTable() -> GestaltTable {
    #if arch(powerpc)
    let processor = GestaltTable.Processor.powerPC
    #else
    let processor = GestaltTable.Processor.intel
    #endif
    let machine = ProcessInfo.processInfo
    return GestaltTable(machine: .init(version: (10, 5, 8), memory: MachineMemory.bytes, pageSize: 4096,
                                       cacheLine: 64, processors: machine.activeProcessorCount, processor: processor))
}

nonisolated(unsafe) private var table = standardTable()
/// The programs' own functions, by their selectors.
nonisolated(unsafe) private var functions: [UInt32: UnsafeRawPointer] = [:]
private let lock = NSLock()

private typealias Function = @convention(c) (UInt32, UnsafeMutablePointer<Int32>?) -> Int16

/// The function that answers for a selector without one of a program's.
private let tableFunction: Function = { selector, response in
    let answer = lock.withLock { table[selector] }
    response?.pointee = answer ?? 0
    return answer == nil ? GestaltStatus.undefined : 0
}

/// The answer for a selector. There is 0 for one that has none, with gestaltUndefSelectorErr.
@c(Gestalt)
public func gestalt(_ selector: UInt32, _ response: UnsafeMutablePointer<Int32>?) -> Int16 {
    guard let function = lock.withLock({ functions[selector] }) else { return tableFunction(selector, response) }
    return unsafeBitCast(function, to: Function.self)(selector, response)
}

/// Gives a new selector an answer.
@c(NewGestaltValue)
public func newGestaltValue(_ selector: UInt32, _ value: Int32) -> Int16 {
    lock.withLock { functions[selector] == nil ? table.add(selector, value) : GestaltStatus.duplicate }
}

/// Changes the answer of a selector that has one.
@c(ReplaceGestaltValue)
public func replaceGestaltValue(_ selector: UInt32, _ value: Int32) -> Int16 {
    lock.withLock {
        guard functions.removeValue(forKey: selector) != nil else { return table.replace(selector, value) }
        table.set(selector, value)
        return 0
    }
}

/// Sets a selector's answer, new or not.
@c(SetGestaltValue)
public func setGestaltValue(_ selector: UInt32, _ value: Int32) -> Int16 {
    lock.withLock {
        functions[selector] = nil
        table.set(selector, value)
    }
    return 0
}

/// Takes a selector away.
@c(DeleteGestaltValue)
public func deleteGestaltValue(_ selector: UInt32) -> Int16 {
    lock.withLock {
        let hadFunction = functions.removeValue(forKey: selector) != nil, result = table.remove(selector)
        return hadFunction ? 0 : result
    }
}

/// Gives a new selector a function that answers for it.
@c(NewGestalt)
public func newGestalt(_ selector: UInt32, _ function: UnsafeRawPointer?) -> Int16 {
    guard let function else { return -50 }
    return lock.withLock {
        guard functions[selector] == nil, table[selector] == nil else { return GestaltStatus.duplicate }
        functions[selector] = function
        return 0
    }
}

/// Changes the function that answers for a selector, and tells which one did.
@c(ReplaceGestalt)
public func replaceGestalt(_ selector: UInt32, _ function: UnsafeRawPointer?, _ old: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int16 {
    guard let function else { return -50 }
    return lock.withLock {
        guard functions[selector] != nil || table[selector] != nil else { return GestaltStatus.undefined }
        old?.pointee = functions[selector] ?? unsafeBitCast(tableFunction, to: UnsafeRawPointer.self)
        functions[selector] = function
        return 0
    }
}
#endif
