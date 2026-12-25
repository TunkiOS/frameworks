import Foundation
import OpenALPrivate

/// A function that is told of something a source did, and what it is given.
typealias Notice = @convention(c) (UInt32, UInt32, UnsafeMutableRawPointer?) -> Void

/// A context: its scene, where that is heard, and who wants to know of it.
final class Context {
    struct Watch {
        let source: UInt32, event: UInt32, notice: Notice, data: UnsafeMutableRawPointer?
        var seen: Int
    }

    let scene: Scene
    let device: UInt
    let attributes: [Int32]
    var output: Output?
    var watches: [Watch] = []
    var qualities: [UInt32: Int32] = [:]

    init(scene: Scene, device: UInt, attributes: [Int32]) {
        (self.scene, self.device, self.attributes) = (scene, device, attributes)
    }

    /// How often what a program asked to be told of has happened, or nothing for what can't be asked for.
    func count(_ source: UInt32, _ event: UInt32) -> Int? {
        guard let source = try? scene.source(source) else { return nil }
        return switch Int32(bitPattern: event) {
        case Name.sourceState: source.stateChanges
        case Name.buffersProcessed: source.finishedBuffers
        case Name.queueHasLooped: source.loops
        default: nil
        }
    }

    /// The calls to make for what happened since the last time.
    func dueNotices() -> [Watch] {
        watches.removeAll { count($0.source, $0.event) == nil }
        var due: [Watch] = []
        for index in watches.indices {
            guard let now = count(watches[index].source, watches[index].event), now != watches[index].seen else { continue }
            watches[index].seen = now
            due.append(watches[index])
        }
        return due
    }
}

/// Everything the functions work on. There is one, behind a lock.
final class Engine: @unchecked Sendable {
    static let shared = Engine()

    private let lock = NSRecursiveLock()
    var library = SoundLibrary()
    var devices: Set<UInt> = []
    var contexts: [UInt: Context] = [:]
    var currentContext: UInt?
    private var lastHandle: UInt = 0
    /// The first error since a program last asked, for the functions of al.h and of alc.h.
    var error: Int32 = 0, deviceError: Int32 = 0
    // What the functions of the Mac extension set.
    var quality: Int32 = 0x7264_6C6F, channelCount: Int32 = 0x7263_6D63, busses: Int32 = 64, rate = 44100.0

    func locked<Result>(_ body: (Engine) throws -> Result) rethrows -> Result {
        lock.lock()
        defer { lock.unlock() }
        return try body(self)
    }

    func newHandle() -> UInt {
        lastHandle += 1
        return lastHandle
    }

    var context: Context? { currentContext.flatMap { contexts[$0] } }

    /// Runs a function's body. When it fails, keeps the error and gives the other result.
    func run<Result>(or failed: Result, _ body: (Engine) throws -> Result) -> Result {
        locked { engine in
            do { return try body(engine) } catch {
                if engine.error == 0 { engine.error = (error as? SoundError ?? .invalidOperation).rawValue }
                return failed
            }
        }
    }

    /// Runs the body of a function that needs a current context.
    func runInContext<Result>(or failed: Result, _ body: (Context) throws -> Result) -> Result {
        run(or: failed) { engine in
            guard let context = engine.context else { throw SoundError.invalidOperation }
            return try body(context)
        }
    }

    /// Makes a context's next sound, then tells the program what happened. The program may call anything then.
    func render(_ handle: UInt, _ samples: UnsafeMutableBufferPointer<Float>) {
        let due = locked { engine -> [Context.Watch] in
            guard let context = engine.contexts[handle] else {
                samples.update(repeating: 0)
                return []
            }
            context.scene.render(into: samples)
            return context.dueNotices()
        }
        for watch in due { watch.notice(watch.source, watch.event, watch.data) }
    }

    /// Changes sources, and sees to it that the context is heard and that the program is told.
    func control(_ names: [UInt32], isStart: Bool = false, _ change: (Source) -> Void) {
        let (output, due) = run(or: (nil, [])) { engine -> (Output?, [Context.Watch]) in
            guard let handle = engine.currentContext, let context = engine.contexts[handle] else { throw SoundError.invalidOperation }
            try context.scene.sources(names).forEach(change)
            if isStart, context.output == nil, engine.devices.contains(context.device) {
                context.output = Output(rate: context.scene.rate) { Engine.shared.render(handle, $0) }
            }
            return (isStart ? context.output : nil, context.dueNotices())
        }
        output?.start()
        for watch in due { watch.notice(watch.source, watch.event, watch.data) }
    }
}

/// The names in a program's list, or an error for a list that can't be.
func names(_ count: Int32, _ list: UnsafePointer<UInt32>?) throws(SoundError) -> [UInt32] {
    guard count >= 0 else { throw .invalidValue }
    guard count > 0 else { return [] }
    guard let list else { throw .invalidValue }
    return Array(UnsafeBufferPointer(start: list, count: Int(count)))
}

/// Puts results where a program wants them.
func store<Value>(_ values: [Value], _ out: UnsafeMutablePointer<Value>?) throws(SoundError) {
    guard let out else { throw .invalidValue }
    for (index, value) in values.enumerated() { out[index] = value }
}

/// Reads a program's values.
func load<Value>(_ count: Int, _ values: UnsafePointer<Value>?) throws(SoundError) -> [Value] {
    guard let values else { throw .invalidValue }
    return Array(UnsafeBufferPointer(start: values, count: count))
}

func whole(_ value: Float) -> Int32 { value.isNaN ? 0 : Int32(clamping: Int64(min(max(value, -4e9), 4e9))) }

private let engine = Engine.shared

/// Runs the body of a function that has no result, in the current context.
func act(_ body: (Context) throws -> Void) { engine.runInContext(or: (), body) }
