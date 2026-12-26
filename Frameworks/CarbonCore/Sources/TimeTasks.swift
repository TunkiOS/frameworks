// The Time Manager: functions called once some time after they are primed, on a thread that isn't the program's
// main one.
import CarbonCorePrivate
import Darwin
import Dispatch

/// A TMTask, which is packed.
private struct TimeTask {
    static let isActive: UInt16 = 0x8000
    let start: UnsafeMutableRawPointer

    var type: UInt16 {
        get { start.loadUnaligned(fromByteOffset: 8, as: UInt16.self) }
        nonmutating set { start.storeBytes(of: newValue, toByteOffset: 8, as: UInt16.self) }
    }
    var proc: UnsafeRawPointer? { start.loadUnaligned(fromByteOffset: 10, as: UnsafeRawPointer?.self) }
    var count: Int {
        get { start.loadUnaligned(fromByteOffset: 18, as: Int.self) }
        nonmutating set { start.storeBytes(of: newValue, toByteOffset: 18, as: Int.self) }
    }
}

/// When the tasks that are primed are due, by their addresses. Each time has a number of its own, so that one that
/// was taken back does nothing when it comes.
nonisolated(unsafe) private let primed = Locked([UInt: (due: UInt64, number: UInt64)]())
private let lastNumber = Locked(UInt64(0))
private let timeQueue = DispatchQueue(label: "CarbonCore.TimeManager", qos: .userInteractive)

private func prime(_ element: UnsafeMutableRawPointer, _ count: Int) {
    let task = TimeTask(start: element), key = UInt(bitPattern: element)
    // QUIRK: priming a task that is primed changes nothing. Observed on macOS 27.0; pinned by TestTimeTasks.
    guard primed.with({ $0[key] }) == nil else { return }
    let wait = count >= 0 ? UInt64(count) * 1_000_000 : UInt64(-count) * 1000
    let due = DispatchTime.now().uptimeNanoseconds + wait
    let number = lastNumber.with { $0 += 1; return $0 }
    task.count = count
    task.type |= TimeTask.isActive
    primed.with { $0[key] = (due, number) }
    let address = key
    timeQueue.asyncAfter(deadline: DispatchTime(uptimeNanoseconds: due), qos: .userInteractive, flags: .enforceQoS) {
        let isDue = primed.with { primed in
            guard primed[address]?.number == number else { return false }
            primed[address] = nil
            return true
        }
        guard isDue, let element = UnsafeMutableRawPointer(bitPattern: address) else { return }
        let task = TimeTask(start: element)
        task.type &= ~TimeTask.isActive
        guard let proc = task.proc else { return }
        unsafeBitCast(proc, to: (@convention(c) (UnsafeMutableRawPointer?) -> Void).self)(element)
    }
}

/// Makes a task ready to be primed.
@_cdecl("InstallTimeTask")
public func InstallTimeTask(_ tmTaskPtr: UnsafeMutableRawPointer?) -> Int16 {
    if let tmTaskPtr { TimeTask(start: tmTaskPtr).type &= ~TimeTask.isActive }
    return 0
}

/// Makes a task ready to be primed; that one counts from when it was last due makes no difference here.
@_cdecl("InstallXTimeTask")
public func InstallXTimeTask(_ tmTaskPtr: UnsafeMutableRawPointer?) -> Int16 { InstallTimeTask(tmTaskPtr) }

/// InstallTimeTask, without a result.
@_cdecl("InsTime")
public func InsTime(_ tmTaskPtr: UnsafeMutableRawPointer?) { _ = InstallTimeTask(tmTaskPtr) }

/// InstallXTimeTask, without a result.
@_cdecl("InsXTime")
public func InsXTime(_ tmTaskPtr: UnsafeMutableRawPointer?) { _ = InstallTimeTask(tmTaskPtr) }

/// Has a task's function called once after some milliseconds, or microseconds for a count below 0.
@_cdecl("PrimeTimeTask")
public func PrimeTimeTask(_ tmTaskPtr: UnsafeMutableRawPointer?, _ count: Int) -> Int16 {
    if let tmTaskPtr { prime(tmTaskPtr, count) }
    return 0
}

/// PrimeTimeTask, without a result.
@_cdecl("PrimeTime")
public func PrimeTime(_ tmTaskPtr: UnsafeMutableRawPointer?, _ count: Int) { _ = PrimeTimeTask(tmTaskPtr, count) }

/// Takes a task back. Its count is then the time that was left, in microseconds below 0, or 0 if none was.
@_cdecl("RemoveTimeTask")
public func RemoveTimeTask(_ tmTaskPtr: UnsafeMutableRawPointer?) -> Int16 {
    guard let tmTaskPtr else { return 0 }
    let task = TimeTask(start: tmTaskPtr)
    let left = primed.with { $0.removeValue(forKey: UInt(bitPattern: tmTaskPtr)) }
    let now = DispatchTime.now().uptimeNanoseconds
    task.count = left.map { $0.due > now ? -Int(($0.due - now) / 1000) : 0 } ?? 0
    task.type &= ~TimeTask.isActive
    return 0
}

/// RemoveTimeTask, without a result.
@_cdecl("RmvTime")
public func RmvTime(_ tmTaskPtr: UnsafeMutableRawPointer?) { _ = RemoveTimeTask(tmTaskPtr) }
