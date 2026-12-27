// Gestalt: what the machine and its system have, over CarbonCorePrivate's table of answers.
import CarbonCorePrivate
import Darwin
import Foundation

private func machineNumber(_ name: String) -> Int {
    var value = 0, size = MemoryLayout<Int>.size
    return sysctlbyname(name, &value, &size, nil, 0) == 0 ? value : 0
}

private let table: Locked<GestaltTable> = {
    let version = ProcessInfo.processInfo.operatingSystemVersion
    #if arch(arm64)
    let processor = GestaltTable.Processor.arm
    #else
    let processor = GestaltTable.Processor.intel
    #endif
    return Locked(GestaltTable(machine: .init(
        version: (version.majorVersion, version.minorVersion, version.patchVersion), memory: ProcessInfo.processInfo.physicalMemory,
        pageSize: Int(getpagesize()), cacheLine: machineNumber("hw.cachelinesize"), processors: machineNumber("hw.logicalcpu"), processor: processor)))
}()

/// The answer for a selector. There is 0 for one that has none, with gestaltUndefSelectorErr.
@_cdecl("Gestalt")
public func Gestalt(_ selector: UInt32, _ response: UnsafeMutablePointer<Int32>?) -> Int16 {
    let answer = table.with { $0[selector] }
    response?.pointee = answer ?? 0
    return answer == nil ? GestaltStatus.undefined : 0
}

/// Gives a new selector an answer.
@_cdecl("NewGestaltValue")
public func NewGestaltValue(_ selector: UInt32, _ newValue: Int32) -> Int16 { table.with { $0.add(selector, newValue) } }

/// Changes the answer of a selector that has one.
@_cdecl("ReplaceGestaltValue")
public func ReplaceGestaltValue(_ selector: UInt32, _ replacementValue: Int32) -> Int16 { table.with { $0.replace(selector, replacementValue) } }

/// Sets a selector's answer, new or not.
@_cdecl("SetGestaltValue")
public func SetGestaltValue(_ selector: UInt32, _ newValue: Int32) -> Int16 {
    table.with { $0.set(selector, newValue) }
    return 0
}

/// Takes a selector away.
@_cdecl("DeleteGestaltValue")
public func DeleteGestaltValue(_ selector: UInt32) -> Int16 { table.with { $0.remove(selector) } }
