// The Time Manager's exports, over CarbonCorePrivate's TimeTasks.
import CarbonCorePrivate

private var tasks: TimeTasks { TimeTasks.shared }

/// Makes a task ready to be primed.
@_cdecl("InstallTimeTask")
public func InstallTimeTask(_ tmTaskPtr: UnsafeMutableRawPointer?) -> Int16 {
    if let tmTaskPtr { tasks.install(tmTaskPtr, isExtended: false) }
    return 0
}

/// Makes a task ready to be primed that, primed again by its own function, counts from when it was due.
@_cdecl("InstallXTimeTask")
public func InstallXTimeTask(_ tmTaskPtr: UnsafeMutableRawPointer?) -> Int16 {
    if let tmTaskPtr { tasks.install(tmTaskPtr, isExtended: true) }
    return 0
}

/// InstallTimeTask, without a result.
@_cdecl("InsTime")
public func InsTime(_ tmTaskPtr: UnsafeMutableRawPointer?) { _ = InstallTimeTask(tmTaskPtr) }

/// InstallXTimeTask, without a result.
@_cdecl("InsXTime")
public func InsXTime(_ tmTaskPtr: UnsafeMutableRawPointer?) { _ = InstallXTimeTask(tmTaskPtr) }

/// Has a task's function called once after some milliseconds, or microseconds for a count below 0.
@_cdecl("PrimeTimeTask")
public func PrimeTimeTask(_ tmTaskPtr: UnsafeMutableRawPointer?, _ count: Int) -> Int16 {
    if let tmTaskPtr { tasks.prime(tmTaskPtr, count) }
    return 0
}

/// PrimeTimeTask, without a result.
@_cdecl("PrimeTime")
public func PrimeTime(_ tmTaskPtr: UnsafeMutableRawPointer?, _ count: Int) { _ = PrimeTimeTask(tmTaskPtr, count) }

/// Takes a task back. Its count is then the time that was left, in microseconds below 0, or in milliseconds when those
/// are too many.
@_cdecl("RemoveTimeTask")
public func RemoveTimeTask(_ tmTaskPtr: UnsafeMutableRawPointer?) -> Int16 {
    if let tmTaskPtr { tasks.remove(tmTaskPtr) }
    return 0
}

/// RemoveTimeTask, without a result.
@_cdecl("RmvTime")
public func RmvTime(_ tmTaskPtr: UnsafeMutableRawPointer?) { _ = RemoveTimeTask(tmTaskPtr) }
