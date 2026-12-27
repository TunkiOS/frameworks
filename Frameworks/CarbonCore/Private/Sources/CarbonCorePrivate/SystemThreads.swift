// POSIX threads, locks and conditions as the Thread Manager and
// Multiprocessing Services use them, on every system.
import Foundation
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Android)
import Android
#endif
import GraphiteCore

#if canImport(Glibc)
// The Swift module of the C library has only what the standards name.
@_silgen_name("pthread_getattr_np")
private func pthread_getattr_np(_ thread: pthread_t, _ attributes: UnsafeMutablePointer<pthread_attr_t>) -> Int32
#endif

/// The clock that absolute times count.
public enum MachineClock {
    #if canImport(Darwin)
    public static let rate: ClockRate = {
        var info = mach_timebase_info_data_t()
        mach_timebase_info(&info)
        return ClockRate(numerator: UInt64(info.numer), denominator: UInt64(info.denom))
    }()
    public static var ticks: UInt64 { mach_absolute_time() }
    #else
    /// A tick is a nanosecond.
    public static let rate = ClockRate(numerator: 1, denominator: 1)
    public static var ticks: UInt64 { SystemClock.nanoseconds }
    #endif

    public static var nanoseconds: UInt64 { rate.nanoseconds(ticks: ticks) }

    /// Waits for a time to come, however often something interrupts.
    public static func wait(until time: UInt64) {
        #if canImport(Darwin)
        while mach_absolute_time() < time, mach_wait_until(time) != KERN_SUCCESS {}
        #else
        while case let now = ticks, now < time {
            var left = timespec(now: time - now)
            nanosleep(&left, nil)
        }
        #endif
    }
}

private extension timespec {
    init(now nanoseconds: UInt64) { self.init(tv_sec: numericCast(min(nanoseconds / 1_000_000_000, 1_000_000_000)), tv_nsec: numericCast(nanoseconds % 1_000_000_000)) }
}

/// A lock whose holder can wait for something to change.
final class SystemLock: @unchecked Sendable {
    fileprivate let mutex = UnsafeMutablePointer<pthread_mutex_t>.allocate(capacity: 1)

    init() { pthread_mutex_init(mutex, nil) }

    deinit {
        pthread_mutex_destroy(mutex)
        mutex.deallocate()
    }

    func lock() { pthread_mutex_lock(mutex) }
    func unlock() { pthread_mutex_unlock(mutex) }
}

/// What the holders of a lock wait for.
final class SystemCondition: @unchecked Sendable {
    private let condition = UnsafeMutablePointer<pthread_cond_t>.allocate(capacity: 1)

    init() {
        #if canImport(Darwin)
        pthread_cond_init(condition, nil)
        #else
        var attributes = pthread_condattr_t()
        pthread_condattr_init(&attributes)
        pthread_condattr_setclock(&attributes, CLOCK_MONOTONIC)
        pthread_cond_init(condition, &attributes)
        pthread_condattr_destroy(&attributes)
        #endif
    }

    deinit {
        pthread_cond_destroy(condition)
        condition.deallocate()
    }

    func signal() { pthread_cond_signal(condition) }
    func broadcast() { pthread_cond_broadcast(condition) }

    /// Waits with the lock let go. It may end with nothing changed.
    func wait(_ lock: SystemLock) { pthread_cond_wait(condition, lock.mutex) }

    /// The same, for some nanoseconds at most.
    func wait(_ lock: SystemLock, atMost nanoseconds: UInt64) {
        #if canImport(Darwin)
        var left = timespec(now: nanoseconds)
        pthread_cond_timedwait_relative_np(condition, lock.mutex, &left)
        #else
        var now = timespec()
        clock_gettime(CLOCK_MONOTONIC, &now)
        var end = timespec(now: nanoseconds)
        end.tv_sec += now.tv_sec
        end.tv_nsec += now.tv_nsec
        if end.tv_nsec >= 1_000_000_000 {
            end.tv_nsec -= 1_000_000_000
            end.tv_sec += 1
        }
        pthread_cond_timedwait(condition, lock.mutex, &end)
        #endif
    }
}

enum SystemThread {

    #if !canImport(Darwin)
    /// What stands for the main thread, whose own number another thread can't ask for. No thread has it.
    private static let mainNumber: UInt = 3
    #endif

    /// The calling thread's number.
    static var current: UInt {
        #if canImport(Darwin)
        UInt(bitPattern: pthread_self())
        #else
        Thread.isMainThread ? mainNumber : UInt(truncatingIfNeeded: pthread_self())
        #endif
    }

    /// The number of the program's main thread.
    static var main: UInt {
        #if canImport(Darwin)
        guard pthread_main_np() == 0 else { return current }
        var list: thread_act_array_t?
        var count: mach_msg_type_number_t = 0
        guard task_threads(mach_task_self_, &list, &count) == KERN_SUCCESS, let list else { return current }
        let main = count > 0 ? pthread_from_mach_thread_np(list[0]) : nil
        for index in 0..<Int(count) { mach_port_deallocate(mach_task_self_, list[index]) }
        vm_deallocate(mach_task_self_, vm_address_t(UInt(bitPattern: list)), vm_size_t(Int(count) * MemoryLayout<thread_act_t>.stride))
        return main.map { UInt(bitPattern: $0) } ?? current
        #else
        mainNumber
        #endif
    }

    private final class Body {
        let run: () -> Void
        init(_ run: @escaping () -> Void) { self.run = run }

        /// Runs the one that a new thread was started with.
        static func run(_ argument: UnsafeMutableRawPointer?) { argument.map { Unmanaged<Body>.fromOpaque($0).takeRetainedValue() }?.run() }
    }

    /// Runs something on a thread of its own, whose number this gives. 0 is the system's size for its stack.
    static func start(stackSize: Int = 0, _ run: @escaping () -> Void) -> UInt? {
        var attributes = pthread_attr_t()
        pthread_attr_init(&attributes)
        defer { pthread_attr_destroy(&attributes) }
        pthread_attr_setdetachstate(&attributes, Int32(PTHREAD_CREATE_DETACHED))
        if stackSize > 0 {
            let page = Int(getpagesize())
            pthread_attr_setstacksize(&attributes, numericCast((max(stackSize, 65536) + page - 1) / page * page))
        }
        let body = Unmanaged.passRetained(Body(run))
        #if canImport(Darwin)
        var made: pthread_t?
        let status = pthread_create(&made, &attributes, { argument in
            Body.run(argument)
            return nil
        }, body.toOpaque())
        if status == 0, let made { return UInt(bitPattern: made) }
        #else
        var made = pthread_t()
        let status = pthread_create(&made, &attributes, { argument in
            Body.run(argument)
            // Nobody asks for it.
            return UnsafeMutableRawPointer(bitPattern: 1)!
        }, body.toOpaque())
        if status == 0 { return UInt(truncatingIfNeeded: made) }
        #endif
        body.release()
        return nil
    }

    /// Ends the calling thread.
    static func end() -> Never { pthread_exit(nil) }

    static func yield() { sched_yield() }

    /// How much of a thread's stack is left. Of another than the caller it is all there is, or nil where that can't be told.
    static func stackLeft(_ thread: UInt) -> Int? {
        var here = 0
        let place = withUnsafePointer(to: &here) { UInt(bitPattern: $0) }
        #if canImport(Darwin)
        guard let own = pthread_t(bitPattern: thread) else { return nil }
        let size = pthread_get_stacksize_np(own)
        guard thread == current else { return size }
        return max(0, Int(place) - (Int(bitPattern: pthread_get_stackaddr_np(own)) - size))
        #else
        guard thread == current else { return nil }
        var attributes = pthread_attr_t()
        guard pthread_getattr_np(pthread_self(), &attributes) == 0 else { return nil }
        defer { pthread_attr_destroy(&attributes) }
        var bottom: UnsafeMutableRawPointer?
        var size: Int = 0
        pthread_attr_getstack(&attributes, &bottom, &size)
        // For the first thread the C library works its stack out from what the kernel tells, which under an emulator can be another.
        let start = UInt(bitPattern: bottom)
        return place > start && place - start <= UInt(size) ? Int(place - start) : nil
        #endif
    }
}
