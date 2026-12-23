import Dispatch
import Foundation
import NetworkPrivate

/// What is behind nw_framer_t: a protocol that the program writes, at work in a connection. Its blocks run on the queue of the connection.
final class Framer: NSObject, OS_nw_framer {
    typealias Input = @convention(block) (AnyObject) -> Int
    typealias Output = @convention(block) (AnyObject, AnyObject, Int, Bool) -> Void
    typealias Plain = @convention(block) (AnyObject) -> Void
    typealias Stop = @convention(block) (AnyObject) -> Bool
    struct Handlers {
        var input: Input?
        var output: Output?
        var wakeup, cleanup: Plain?
        var stop: Stop?
    }
    var handlers = Handlers()
    weak var layer: FramerLayer?
    let options: Options
    init(_ options: Options) { self.options = options }
}

final class FramerLayer: Layer {
    /// What the program wants next of the bytes that came: to hand on some of them, or all.
    private struct Promise { var length: Int; let message: Metadata; let isEnd: Bool }

    let framer: Framer
    private var input = ByteQueue(), inputHasEnded = false, wanted = 1, promise: Promise?
    private var output = ByteQueue(), outputIsEnd = false
    private var isReady = false, isStopped = false, isReading = false
    private var passesInput = false, passesOutput = false
    private var alarm = 0

    init(_ options: Options, over lower: Layer, of connection: Connection) {
        framer = Framer(options)
        super.init(options.definition, over: lower, of: connection)
        framer.layer = self
    }

    override var hasMessages: Bool { passesInput ? lower?.hasMessages ?? false : true }
    override var streamName: String { definition.name }

    override func lowerIsReady() {
        // 1 says that it is ready, and 2 that it will say so.
        if definition.start?(framer) == 1 { markReady() }
        readInput()
    }

    func markReady() {
        guard !isReady, !isStopped else { return }
        isReady = true
        // After the block that said so.
        connection?.work.async { [weak self] in
            guard let self, !isStopped else { return }
            user?.lowerIsReady()
            readInput()
        }
    }

    func markFailed(_ code: Int32) {
        connection?.work.async { [weak self] in if let self, !isStopped { user?.lowerFailed(code == 0 ? .notConnected : NetworkError(code)) } }
    }

    // MARK: Input

    override func lowerReceived(_ bytes: [UInt8], _ message: ContentContext?, isEnd: Bool) {
        guard !isStopped else { return }
        if passesInput { return pass(bytes, message, isEnd: isEnd) }
        input.append(bytes)
        readInput()
    }
    override func lowerEnded() {
        guard !isStopped else { return }
        inputHasEnded = true
        readInput()
        if !isStopped { user?.lowerEnded() }
    }

    private func pass(_ bytes: [UInt8], _ message: ContentContext?, isEnd: Bool) {
        let context = message.map { ContentContext(streamName, isFinal: $0.settings.value.isFinal, metadata: $0.settings.value.metadata) }
        user?.lowerReceived(bytes, context, isEnd: isEnd)
    }

    /// Lets the program parse as long as it takes something.
    private func readInput() {
        guard !isReading else { return }
        isReading = true
        defer { isReading = false }
        while !isStopped {
            if let promise {
                guard keep(promise) else { return }
                continue
            }
            if passesInput {
                if !input.isEmpty { user?.lowerReceived(input.takeAll(), nil, isEnd: false) }
                return
            }
            guard let handler = framer.handlers.input, !input.isEmpty, input.count >= wanted || inputHasEnded else { return }
            let before = input.count
            wanted = max(handler(framer), 1)
            if input.count == before, promise == nil, !passesInput { return }
        }
    }

    /// Hands on what is there of the promised bytes. `false` if some are missing.
    private func keep(_ promise: Promise) -> Bool {
        let bytes = input.take(promise.length), isAll = bytes.count == promise.length
        self.promise = isAll ? nil : Promise(length: promise.length - bytes.count, message: promise.message, isEnd: promise.isEnd)
        if isAll || !bytes.isEmpty { deliver(bytes, promise.message, isEnd: isAll && promise.isEnd) }
        return isAll
    }

    func deliver(_ bytes: [UInt8], _ message: Metadata, isEnd: Bool) {
        user?.lowerReceived(bytes, ContentContext(streamName, metadata: [message]), isEnd: isEnd)
    }
    func deliverNext(_ length: Int, _ message: Metadata, isEnd: Bool) -> Bool { keep(Promise(length: max(length, 0), message: message, isEnd: isEnd)) }

    typealias Parser = @convention(block) (UnsafeMutablePointer<UInt8>?, Int, Bool) -> Int

    /// QUIRK: the block is called without bytes if there aren't enough, and then the function says `false`. Observed on macOS 27.0;
    /// Tests/main.m, "framers".
    func parseInput(_ minimum: Int, _ maximum: Int, _ buffer: UnsafeMutablePointer<UInt8>?, _ parse: Parser) -> Bool {
        Self.parse(&input, isEnd: inputHasEnded, minimum, maximum, buffer, parse)
    }
    func parseOutput(_ minimum: Int, _ maximum: Int, _ buffer: UnsafeMutablePointer<UInt8>?, _ parse: Parser) -> Bool {
        Self.parse(&output, isEnd: outputIsEnd, minimum, maximum, buffer, parse)
    }
    private static func parse(_ queue: inout ByteQueue, isEnd: Bool, _ minimum: Int, _ maximum: Int, _ buffer: UnsafeMutablePointer<UInt8>?, _ parse: Parser) -> Bool {
        guard queue.count >= max(minimum, 1) else {
            _ = parse(nil, 0, isEnd && queue.isEmpty)
            return false
        }
        // The program can change its copy.
        var bytes = Array(queue.peek(maximum))
        let isLast = isEnd && bytes.count == queue.count
        let taken = bytes.withUnsafeMutableBufferPointer { copy in
            guard let buffer else { return parse(copy.baseAddress, copy.count, isLast) }
            buffer.update(from: copy.baseAddress!, count: copy.count)
            return parse(buffer, copy.count, isLast)
        }
        queue.drop(taken)
        return true
    }

    func passInput() {
        passesInput = true
        readInput()
    }

    // MARK: Output

    override func send(_ bytes: [UInt8], _ context: ContentContext, isEnd: Bool, _ completion: @escaping SendCompletion) {
        guard !isStopped else { return completion(.notConnected) }
        guard !passesOutput, let handler = framer.handlers.output else { return lower?.send(bytes, context, isEnd: isEnd, completion) ?? () }
        output.append(bytes)
        outputIsEnd = isEnd
        handler(framer, context.metadata(definition) ?? Metadata(definition), bytes.count, isEnd)
        // The program had its chance to take what is left.
        _ = output.takeAll()
        completion(nil)
    }

    func write(_ bytes: [UInt8]) { if !isStopped { lower?.send(bytes, .defaultMessage, isEnd: true) { _ in } } }
    func writeNext(_ length: Int) -> Bool {
        guard length >= 0, output.count >= length else { return false }
        write(output.take(length))
        return true
    }
    func passOutput() { passesOutput = true }

    // MARK: Time and the end

    func wake(after milliseconds: UInt64) {
        alarm += 1
        let number = alarm
        guard milliseconds < UInt64(Int.max) else { return }
        connection?.work.asyncAfter(deadline: .now() + .milliseconds(Int(milliseconds))) { [weak self] in
            if let self, !isStopped, alarm == number { framer.handlers.wakeup?(framer) }
        }
    }

    override func stop(isAbrupt: Bool) {
        guard !isStopped else { return }
        _ = framer.handlers.stop?(framer)
        isStopped = true
        lower?.stop(isAbrupt: isAbrupt)
        let framer = framer
        // After the connection has said that it is over.
        connection?.afterEnd { [handlers = framer.handlers] in handlers.cleanup?(framer) }
        framer.handlers = Framer.Handlers()
    }
}

// MARK: Definitions, options and messages

@_cdecl("nw_framer_create_definition")
public func createFramer(_ name: CText?, _ flags: UInt32, _ start: (@convention(block) (AnyObject) -> Int32)?) -> Unmanaged<AnyObject>? {
    guard let name, let start else { return nil }
    return owned(Definition(.framer, String(cString: name), start: start))
}
private func framerDefinition(_ object: AnyObject?) -> Definition? { (object as? Definition).flatMap { $0.kind == .framer ? $0 : nil } }
@_cdecl("nw_framer_create_options") public func createFramerOptions(_ definition: AnyObject?) -> Unmanaged<AnyObject>? { owned(framerDefinition(definition).map { Options($0) }) }
@_cdecl("nw_framer_options_set_object_value") public func setOptionsObject(_ object: AnyObject?, _ key: CText?, _ value: AnyObject?) {
    guard let options = object as? Options, let key else { return }
    let old = options.settings.access { settings in
        defer { settings.objects[String(cString: key)] = value }
        return settings.objects[String(cString: key)]
    }
    withExtendedLifetime(old) {}
}
@_cdecl("nw_framer_options_copy_object_value") public func copyOptionsObject(_ object: AnyObject?, _ key: CText?) -> Unmanaged<AnyObject>? {
    guard let options = object as? Options, let key else { return nil }
    return owned(options.settings.value.objects[String(cString: key)])
}

@_cdecl("nw_framer_protocol_create_message") public func createMessage(_ definition: AnyObject?) -> Unmanaged<AnyObject>? { owned(framerDefinition(definition).map { Metadata($0) }) }
@_cdecl("nw_framer_message_create") public func createFramerMessage(_ object: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((object as? Framer).map { Metadata($0.options.definition) })
}

/// Puts a value or an object under a key. There is one or the other. The old one is let go here, outside the lock, as that can call the program.
private func set(_ object: AnyObject?, _ key: CText?, _ value: Metadata.Value?, _ other: AnyObject?) {
    guard let message = object as? Metadata, message.definition.kind == .framer, let key else { return }
    let name = String(cString: key)
    let old = message.settings.access { settings in
        defer { (settings.values[name], settings.objects[name]) = (value, other) }
        return (settings.values[name], settings.objects[name])
    }
    withExtendedLifetime(old) {}
}
@_cdecl("nw_framer_message_set_value")
public func setMessageValue(_ object: AnyObject?, _ key: CText?, _ value: UnsafeMutableRawPointer?, _ dispose: (@convention(block) (UnsafeMutableRawPointer?) -> Void)?) {
    set(object, key, value.map { Metadata.Value($0, dispose) }, nil)
}
@_cdecl("nw_framer_message_set_object_value") public func setMessageObject(_ object: AnyObject?, _ key: CText?, _ value: AnyObject?) { set(object, key, nil, value) }
@_cdecl("nw_framer_message_copy_object_value") public func copyMessageObject(_ object: AnyObject?, _ key: CText?) -> Unmanaged<AnyObject>? {
    guard let key else { return nil }
    return owned(metadataSettings(object, .framer)?.objects[String(cString: key)])
}
@_cdecl("nw_framer_message_access_value")
public func accessMessageValue(_ object: AnyObject?, _ key: CText?, _ body: @convention(block) (UnsafeRawPointer?) -> Bool) -> Bool {
    guard let key, let settings = metadataSettings(object, .framer) else { return false }
    let value = settings.values[String(cString: key)]
    return withExtendedLifetime(value) { body(value.map { UnsafeRawPointer($0.pointer) }) }
}

// MARK: What a framer's blocks call

private func layer(_ object: AnyObject?) -> FramerLayer? { (object as? Framer)?.layer }

@_cdecl("nw_framer_set_input_handler") public func setInput(_ object: AnyObject?, _ block: (@convention(block) (AnyObject) -> Int)?) { (object as? Framer)?.handlers.input = block }
@_cdecl("nw_framer_set_output_handler") public func setOutput(_ object: AnyObject?, _ block: (@convention(block) (AnyObject, AnyObject, Int, Bool) -> Void)?) {
    (object as? Framer)?.handlers.output = block
}
@_cdecl("nw_framer_set_wakeup_handler") public func setWakeup(_ object: AnyObject?, _ block: (@convention(block) (AnyObject) -> Void)?) { (object as? Framer)?.handlers.wakeup = block }
@_cdecl("nw_framer_set_stop_handler") public func setStop(_ object: AnyObject?, _ block: (@convention(block) (AnyObject) -> Bool)?) { (object as? Framer)?.handlers.stop = block }
@_cdecl("nw_framer_set_cleanup_handler") public func setCleanup(_ object: AnyObject?, _ block: (@convention(block) (AnyObject) -> Void)?) { (object as? Framer)?.handlers.cleanup = block }
@_cdecl("nw_framer_mark_ready") public func markReady(_ object: AnyObject?) { layer(object)?.markReady() }
@_cdecl("nw_framer_mark_failed_with_error") public func markFailed(_ object: AnyObject?, _ code: Int32) { layer(object)?.markFailed(code) }
/// The protocols of a connection don't change here once it has begun.
@_cdecl("nw_framer_prepend_application_protocol") public func prependToFramer(_ object: AnyObject?, _ options: AnyObject?) -> Bool { false }

@_cdecl("nw_framer_parse_input")
public func parseInput(_ object: AnyObject?, _ minimum: Int, _ maximum: Int, _ buffer: UnsafeMutablePointer<UInt8>?,
                       _ parse: @convention(block) (UnsafeMutablePointer<UInt8>?, Int, Bool) -> Int) -> Bool {
    layer(object)?.parseInput(minimum, maximum, buffer, parse) ?? false
}
@_cdecl("nw_framer_parse_output")
public func parseOutput(_ object: AnyObject?, _ minimum: Int, _ maximum: Int, _ buffer: UnsafeMutablePointer<UInt8>?,
                        _ parse: @convention(block) (UnsafeMutablePointer<UInt8>?, Int, Bool) -> Int) -> Bool {
    layer(object)?.parseOutput(minimum, maximum, buffer, parse) ?? false
}
@_cdecl("nw_framer_deliver_input")
public func deliverInput(_ object: AnyObject?, _ bytes: UnsafePointer<UInt8>?, _ count: Int, _ message: AnyObject?, _ isEnd: Bool) {
    guard let message = message as? Metadata else { return }
    layer(object)?.deliver(bytes.map { Array(UnsafeBufferPointer(start: $0, count: count)) } ?? [], message, isEnd: isEnd)
}
@_cdecl("nw_framer_deliver_input_no_copy") public func deliverNextInput(_ object: AnyObject?, _ count: Int, _ message: AnyObject?, _ isEnd: Bool) -> Bool {
    guard let message = message as? Metadata else { return false }
    return layer(object)?.deliverNext(count, message, isEnd: isEnd) ?? false
}
@_cdecl("nw_framer_pass_through_input") public func passInput(_ object: AnyObject?) { layer(object)?.passInput() }
@_cdecl("nw_framer_write_output") public func writeOutput(_ object: AnyObject?, _ bytes: UnsafePointer<UInt8>?, _ count: Int) {
    if let bytes { layer(object)?.write(Array(UnsafeBufferPointer(start: bytes, count: count))) }
}
@_cdecl("nw_framer_write_output_data") public func writeOutput(_ object: AnyObject?, _ data: AnyObject?) { layer(object)?.write(Array(data: data)) }
@_cdecl("nw_framer_write_output_no_copy") public func writeNextOutput(_ object: AnyObject?, _ count: Int) -> Bool { layer(object)?.writeNext(count) ?? false }
@_cdecl("nw_framer_pass_through_output") public func passOutput(_ object: AnyObject?) { layer(object)?.passOutput() }
@_cdecl("nw_framer_schedule_wakeup") public func scheduleWakeup(_ object: AnyObject?, _ milliseconds: UInt64) { layer(object)?.wake(after: milliseconds) }
@_cdecl("nw_framer_async") public func framerAsync(_ object: AnyObject?, _ block: @escaping @convention(block) () -> Void) {
    layer(object)?.connection?.work.async { block() }
}

@_cdecl("nw_framer_copy_options") public func framerOptions(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned((object as? Framer)?.options) }
@_cdecl("nw_framer_copy_parameters") public func framerParameters(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned(layer(object)?.connection?.parameters.duplicate()) }
@_cdecl("nw_framer_copy_remote_endpoint") public func framerRemote(_ object: AnyObject?) -> Unmanaged<AnyObject>? {
    let connection = layer(object)?.connection
    return owned(connection?.transport?.remote.map { EndpointObject($0) } ?? connection?.endpoint)
}
@_cdecl("nw_framer_copy_local_endpoint") public func framerLocal(_ object: AnyObject?) -> Unmanaged<AnyObject>? {
    owned(layer(object)?.connection?.transport?.local.map { EndpointObject($0) })
}
