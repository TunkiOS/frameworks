import os.workgroup
import Darwin

// Workgroups in Swift: the C functions the headers refine for Swift, as
// methods of WorkGroup and initializers of it and WorkGroupParallel.

@_silgen_name("os_workgroup_copy_port")
private func copyPort(_ workgroup: UnsafeMutableRawPointer, _ port: UnsafeMutablePointer<mach_port_t>) -> Int32

@_silgen_name("os_workgroup_create_with_workgroup")
private func createWithWorkgroup(_ name: UnsafePointer<CChar>?, _ workgroup: UnsafeMutableRawPointer) -> UnsafeMutableRawPointer?

@_silgen_name("os_workgroup_join")
private func joinWorkgroup(_ workgroup: UnsafeMutableRawPointer, _ token: UnsafeMutableRawPointer) -> Int32

@_silgen_name("os_workgroup_leave")
private func leaveWorkgroup(_ workgroup: UnsafeMutableRawPointer, _ token: UnsafeMutableRawPointer)

@_silgen_name("os_workgroup_cancel")
private func cancelWorkgroup(_ workgroup: UnsafeMutableRawPointer)

@_silgen_name("os_workgroup_testcancel")
private func testCancelWorkgroup(_ workgroup: UnsafeMutableRawPointer) -> Bool

@_silgen_name("os_workgroup_max_parallel_threads")
private func maxThreads(_ workgroup: UnsafeMutableRawPointer, _ attributes: UnsafeMutableRawPointer?) -> Int32

@_silgen_name("os_workgroup_set_working_arena")
private func setArena(_ workgroup: UnsafeMutableRawPointer, _ arena: UnsafeMutableRawPointer?, _ maxWorkers: UInt32,
                      _ destructor: @convention(c) (UnsafeMutableRawPointer?) -> Void) -> Int32

@_silgen_name("os_workgroup_get_working_arena")
private func getArena(_ workgroup: UnsafeMutableRawPointer, _ index: UnsafeMutablePointer<UInt32>?) -> UnsafeMutableRawPointer?

@_silgen_name("os_workgroup_interval_start")
private func intervalStart(_ workgroup: UnsafeMutableRawPointer, _ start: UInt64, _ deadline: UInt64, _ data: UnsafeMutableRawPointer?) -> Int32

@_silgen_name("os_workgroup_interval_update")
private func intervalUpdate(_ workgroup: UnsafeMutableRawPointer, _ deadline: UInt64, _ data: UnsafeMutableRawPointer?) -> Int32

@_silgen_name("os_workgroup_interval_finish")
private func intervalFinish(_ workgroup: UnsafeMutableRawPointer, _ data: UnsafeMutableRawPointer?) -> Int32

/// The size of os_workgroup_join_token_s, a signature and 36 bytes, with
/// room to spare.
private let joinTokenSize = 64

extension WorkGroup {
    /// The object, as the C functions take it.
    private var handle: UnsafeMutableRawPointer {
        Unmanaged.passUnretained(self).toOpaque()
    }

    /// A Mach send right for the workgroup, which another process can
    /// make a workgroup of. Returns 0 on failure.
    public func copyPort() -> mach_port_t {
        var port: mach_port_t = 0
        _ = os.copyPort(handle, &port)
        return port
    }

    /// The workgroup a port from `copyPort()` names, or nil if there is
    /// none. Only macOS supports this; elsewhere it is always nil.
    public convenience init?(port: mach_port_t, name: String? = nil) {
        #if os(macOS)
        let cName = name.map { strdup($0)! }
        defer { free(cName) }
        self.init(__name: cName, port: port)
        #else
        // Only macOS's C library makes a workgroup of a port.
        return nil
        #endif
    }

    /// A new workgroup that joins the same work as this one, optionally
    /// with its own name, or nil on failure.
    public func copy(name: String? = nil) -> WorkGroup? {
        let copied = name.withOptionalCString { createWithWorkgroup($0, handle) }
        return copied.map { Unmanaged<WorkGroup>.fromOpaque($0).takeRetainedValue() }
    }

    /// What join() hands to leave(token:): the C library's join token.
    public struct JoinToken {
        fileprivate let storage: TokenStorage
    }

    /// Adds the calling thread to the workgroup, and returns the token
    /// to leave it with.
    public func join() -> JoinToken {
        let token = JoinToken(storage: TokenStorage())
        _ = joinWorkgroup(handle, token.storage.bytes)
        return token
    }

    /// Removes the calling thread from the workgroup it joined with
    /// `token`.
    public func leave(token: JoinToken) {
        leaveWorkgroup(handle, token.storage.bytes)
    }

    /// Marks the workgroup cancelled: threads can no longer join it.
    public func cancel() {
        cancelWorkgroup(handle)
    }

    /// Whether the workgroup is cancelled.
    public var isCancelled: Bool {
        testCancelWorkgroup(handle)
    }

    /// How many threads the system suggests should work in parallel in
    /// this workgroup.
    public var maxParallelThreads: Int {
        Int(maxThreads(handle, nil))
    }

    /// Gives the workgroup memory its threads share, for at most
    /// `max_workers` threads. `destruct` frees it when the workgroup ends.
    public func setWorkingArena(arena: UnsafeMutableRawPointer?, max_workers: UInt32,
                                destruct: @convention(c) (UnsafeMutableRawPointer?) -> Void) {
        _ = setArena(handle, arena, max_workers, destruct)
    }

    /// A thread's index within the working arena.
    public typealias Index = UInt32

    /// The workgroup's working arena, and the calling thread's index in
    /// it.
    public var workingArena: (UnsafeMutableRawPointer?, Index) {
        var index: UInt32 = 0
        let arena = getArena(handle, &index)
        return (arena, index)
    }
}

/// A join token's bytes, freed with it.
private final class TokenStorage {
    let bytes = UnsafeMutableRawPointer.allocate(byteCount: joinTokenSize, alignment: 8)

    init() {
        bytes.initializeMemory(as: UInt8.self, repeating: 0, count: joinTokenSize)
    }

    deinit {
        bytes.deallocate()
    }
}

extension WorkGroup: @retroactive Repeatable {
    /// Starts an interval of work at `timestamp`, due by `deadline`,
    /// both in Mach absolute time.
    public func start(at timestamp: UInt64, deadline: UInt64) {
        _ = intervalStart(handle, timestamp, deadline, nil)
    }

    /// Moves the deadline of the current interval.
    public func updateDeadline(deadline: UInt64) {
        _ = intervalUpdate(handle, deadline, nil)
    }

    /// Ends the current interval.
    public func finish() {
        _ = intervalFinish(handle, nil)
    }
}

extension WorkGroupParallel {
    /// A new workgroup for parallel work, optionally named, or nil on
    /// failure.
    public convenience init?(name: String? = nil) {
        let cName = name.map { strdup($0)! }
        defer { free(cName) }
        self.init(__name: cName, attr: nil)
    }
}

extension Optional where Wrapped == String {
    /// Calls `body` with the string's C string, or nil.
    fileprivate func withOptionalCString<R>(_ body: (UnsafePointer<CChar>?) throws -> R) rethrows -> R {
        switch self {
        case .some(let string): return try string.withCString(body)
        case .none: return try body(nil)
        }
    }
}
