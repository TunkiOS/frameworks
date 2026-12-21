import Foundation

/// Tracks which addresses are live objects of this framework, so that a
/// reference a program hands back can be checked before it is used.
enum References {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var live: Set<UnsafeRawPointer> = []

    static func address(_ object: AnyObject) -> UnsafeRawPointer { UnsafeRawPointer(Unmanaged.passUnretained(object).toOpaque()) }

    static func register(_ object: AnyObject) {
        lock.lock()
        live.insert(address(object))
        lock.unlock()
    }

    static func unregister(_ object: AnyObject) {
        lock.lock()
        live.remove(address(object))
        lock.unlock()
    }

    /// The object a reference names, if it is a live one of the type.
    static func resolve<T: AnyObject>(_ reference: UnsafeRawPointer?, as type: T.Type) -> T? {
        guard let reference else { return nil }
        lock.lock()
        let known = live.contains(reference)
        lock.unlock()
        guard known else { return nil }
        return Unmanaged<AnyObject>.fromOpaque(reference).takeUnretainedValue() as? T
    }

    /// A counted reference to hand to the program, which releases it with `CFRelease`.
    static func retained(_ object: AnyObject) -> UnsafeRawPointer {
        UnsafeRawPointer(Unmanaged.passRetained(object).toOpaque())
    }
}

/// A source that calls back on the run loop of the thread that made it, and
/// that any thread can signal.
final class RunLoopSource: @unchecked Sendable {
    private let runLoop: CFRunLoop
    private let source: CFRunLoopSource
    private let modes: [CFString]
    private let box: Unmanaged<Box>

    private final class Box {
        let perform: () -> Void
        init(_ perform: @escaping () -> Void) { self.perform = perform }
    }

    /// Calls `perform` on a run loop (the current one by default), in the given modes (the common ones by default), after each `signal`.
    init(loop: CFRunLoop = CFRunLoopGetCurrent(), modes: [CFString] = [CFRunLoopMode.commonModes.rawValue], perform: @escaping () -> Void) {
        let box = Unmanaged.passRetained(Box(perform))
        var context = CFRunLoopSourceContext()
        context.info = box.toOpaque()
        context.perform = { info in
            guard let info else { return }
            Unmanaged<Box>.fromOpaque(info).takeUnretainedValue().perform()
        }
        source = CFRunLoopSourceCreate(nil, 0, &context)
        (runLoop, self.modes, self.box) = (loop, modes, box)
        for mode in modes { CFRunLoopAddSource(loop, source, CFRunLoopMode(mode)) }
    }

    /// Asks the run loop to call `perform`.
    func signal() {
        CFRunLoopSourceSignal(source)
        CFRunLoopWakeUp(runLoop)
    }

    /// Takes the source off the run loop. Call it once.
    func cancel() {
        for mode in modes { CFRunLoopRemoveSource(runLoop, source, CFRunLoopMode(mode)) }
        CFRunLoopSourceInvalidate(source)
        box.release()
    }
}
