// OSUtils.h in the 32-bit CarbonCore off Apple platforms: queues, the
// machine's place and measures, and what Mac OS X has kept only the names of.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate
import Foundation
import GraphiteCore

private let queueLock = NSLock()

/// Puts an element at the end of a queue.
@c(Enqueue)
public func enqueue(_ element: UnsafeMutableRawPointer?, _ header: UnsafeMutableRawPointer?) {
    guard let element, let header else { return }
    queueLock.withLock { ElementQueue(header: header).add(element) }
}

/// Takes an element out of a queue. One that isn't in it gives qErr.
@c(Dequeue)
public func dequeue(_ element: UnsafeMutableRawPointer?, _ header: UnsafeMutableRawPointer?) -> Int16 {
    guard let element, let header else { return ElementQueue.notFound }
    return queueLock.withLock { ElementQueue(header: header).remove(element) }
}

/// Runs a deferred task, which is at once here: there are no interrupts to wait for.
@c(DTInstall)
public func dtInstall(_ task: UnsafeMutableRawPointer?) -> Int16 {
    guard let task else { return -50 }
    let function = task.loadUnaligned(fromByteOffset: 8, as: UnsafeRawPointer?.self)
    let parameter = task.loadUnaligned(fromByteOffset: 12, as: Int.self)
    if let function { unsafeBitCast(function, to: (@convention(c) (Int) -> Void).self)(parameter) }
    return 0
}

/// Whether the user's country measures in metres.
@c(IsMetric)
public func isMetric() -> UInt8 { Locale.current.usesMetricSystem ? 1 : 0 }

/// Where the machine is, which isn't known, and how far its clock is from Greenwich.
@c(ReadLocation)
public func readLocation(_ location: UnsafeMutableRawPointer?) {
    guard let location else { return }
    let current = GraphiteCore.MachineLocation.current
    for (index, field) in [current.latitude.rawValue, current.longitude.rawValue, current.packedGMTDelta].enumerated() {
        location.storeBytes(of: field, toByteOffset: index * 4, as: Int32.self)
    }
}

/// Setting the machine's place is the user's to do, so this does nothing.
@c(WriteLocation)
public func writeLocation(_ location: UnsafeRawPointer?) {}

// MARK: Parameter memory and the A5 register, which aren't there

@c(GetSysPPtr) public func getSysPPtr() -> UnsafeMutableRawPointer? { nil }
@c(InitUtil) public func initUtil() -> Int16 { 0 }
@c(WriteParam) public func writeParam() -> Int16 { 0 }
@c(SetCurrentA5) public func setCurrentA5() -> Int { 0 }
@c(SetA5) public func setA5(_ value: Int) -> Int { 0 }

/// Would install the program's handler of machine exceptions. None is ever called or kept, as in the library for Apple platforms.
@c(InstallExceptionHandler)
public func installExceptionHandler(_ handler: UnsafeRawPointer?) -> UnsafeRawPointer? { nil }
#endif
