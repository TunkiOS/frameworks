import AEPrivate
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

// Apple events: making them, the handlers for them, and sending them. No other process takes part: an event for
// this process goes straight to its handlers, and an event for another fails as it would for a process that is
// not running.

nonisolated(unsafe) private var eventHandlers = (application: HandlerTable(), system: HandlerTable())
nonisolated(unsafe) private var specialHandlers = (application: HandlerTable(), system: HandlerTable())
nonisolated(unsafe) private var lastReturnID: Int16 = 0

/// A number to pair an event with its reply, different each time and never zero.
func nextReturnID() -> Int16 {
    handlerLock.with {
        lastReturnID = lastReturnID == Int16.max ? 1 : lastReturnID + 1
        return lastReturnID
    }
}

/// Makes an Apple event of a class and identifier for a target. A return number of -1 asks for a new one.
@_cdecl("AECreateAppleEvent")
public func createAppleEvent(_ eventClass: UInt32, _ eventID: UInt32, _ target: UnsafeRawPointer?, _ returnID: Int16, _ transactionID: Int32, _ result: UnsafeMutableRawPointer?) -> Int16 {
    let event = Descriptor.event(
        eventClass: eventClass, eventID: eventID, target: Desc.read(target) ?? .null,
        returnID: returnID == -1 ? nextReturnID() : returnID, transactionID: transactionID, sender: getpid())
    Desc.write(event, to: result)
    return 0
}

private func table(_ tables: inout (application: HandlerTable, system: HandlerTable), _ isSystem: UInt8, _ body: (inout HandlerTable) -> Void) {
    handlerLock.with {
        if isSystem != 0 { body(&tables.system) } else { body(&tables.application) }
    }
}

/// Installs the function that handles the events of a class and identifier, either of which may be the wildcard.
@_cdecl("AEInstallEventHandler")
public func installEventHandler(_ eventClass: UInt32, _ eventID: UInt32, _ handler: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?, _ isSystem: UInt8) -> Int16 {
    table(&eventHandlers, isSystem) { $0.install(HandlerEntry(handler: UInt(bitPattern: handler), context: UInt(bitPattern: context)), first: eventClass, second: eventID) }
    return 0
}

/// The function installed for exactly a class and identifier.
@_cdecl("AEGetEventHandler")
public func getEventHandler(_ eventClass: UInt32, _ eventID: UInt32, _ handler: UnsafeMutablePointer<UnsafeRawPointer?>?, _ context: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ isSystem: UInt8) -> Int16 {
    var found: HandlerEntry?
    table(&eventHandlers, isSystem) { found = $0.entry(first: eventClass, second: eventID) }
    guard let found else { return Failure.handlerNotFound.rawValue }
    handler?.pointee = UnsafeRawPointer(bitPattern: found.handler)
    context?.pointee = UnsafeMutableRawPointer(bitPattern: found.context)
    return 0
}

/// Removes the function installed for a class and identifier.
@_cdecl("AERemoveEventHandler")
public func removeEventHandler(_ eventClass: UInt32, _ eventID: UInt32, _ handler: UnsafeRawPointer?, _ isSystem: UInt8) -> Int16 {
    var removed = false
    table(&eventHandlers, isSystem) { removed = $0.remove(first: eventClass, second: eventID, handler: UInt(bitPattern: handler)) }
    return removed ? 0 : Failure.handlerNotFound.rawValue
}

/// Installs a function under a keyword of its own. It is kept, and nothing here calls it.
@_cdecl("AEInstallSpecialHandler")
public func installSpecialHandler(_ functionClass: UInt32, _ handler: UnsafeRawPointer?, _ isSystem: UInt8) -> Int16 {
    table(&specialHandlers, isSystem) { $0.install(HandlerEntry(handler: UInt(bitPattern: handler), context: 0), first: functionClass, second: 0) }
    return 0
}

/// The function installed under a keyword of its own.
@_cdecl("AEGetSpecialHandler")
public func getSpecialHandler(_ functionClass: UInt32, _ handler: UnsafeMutablePointer<UnsafeRawPointer?>?, _ isSystem: UInt8) -> Int16 {
    var found: HandlerEntry?
    table(&specialHandlers, isSystem) { found = $0.entry(first: functionClass, second: 0) }
    guard let found else { return Failure.handlerNotFound.rawValue }
    handler?.pointee = UnsafeRawPointer(bitPattern: found.handler)
    return 0
}

/// Removes the function installed under a keyword of its own.
@_cdecl("AERemoveSpecialHandler")
public func removeSpecialHandler(_ functionClass: UInt32, _ handler: UnsafeRawPointer?, _ isSystem: UInt8) -> Int16 {
    var removed = false
    table(&specialHandlers, isSystem) { removed = $0.remove(first: functionClass, second: 0, handler: UInt(bitPattern: handler)) }
    return removed ? 0 : Failure.handlerNotFound.rawValue
}

/// What the Apple Event Manager says of itself: its version, and that nothing records events.
@_cdecl("AEManagerInfo")
public func managerInfo(_ keyword: UInt32, _ result: UnsafeMutablePointer<Int>?) -> Int16 {
    guard let result else { return Failure.parameter.rawValue }
    result.pointee = 0
    switch keyword {
    case fourCharCode("vers"):
        result.pointee = 0x0300_0001
        return 0
    case fourCharCode("recr"):
        return 0
    default:
        return Failure.parameter.rawValue
    }
}

/// Whether an address means this process: its number, its serial number, or the serial number for the
/// current process.
private func isOwnProcess(_ target: Descriptor) -> Bool {
    guard case .data(let bytes) = target.content else { return false }
    func number(_ range: Range<Int>) -> Int32 { bytes[range].withUnsafeBytes { $0.loadUnaligned(as: Int32.self) } }
    switch target.type {
    case Code.processID:
        return bytes.count == 4 && number(0..<4) == getpid()
    case Code.processSerialNumber:
        guard bytes.count == 8 else { return false }
        return number(4..<8) == getpid() || (number(0..<4) == 0 && number(4..<8) == 2)
    default:
        return false
    }
}

private typealias EventHandler = @convention(c) (UnsafeRawPointer?, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Int16

/// Hands an event to the handlers: the application's for its class and identifier, and the system's when the
/// application has none or its handler says that it did not handle the event.
private func dispatch(_ event: Descriptor, reply: UnsafeMutableRawPointer) -> Int16 {
    let eventClass = (try? event.attribute(forKey: Code.eventClass))?.codeValue ?? 0
    let eventID = (try? event.attribute(forKey: Code.eventID))?.codeValue ?? 0
    let entries = handlerLock.with {
        [eventHandlers.application.lookup(first: eventClass, second: eventID), eventHandlers.system.lookup(first: eventClass, second: eventID)]
    }
    for case let entry? in entries {
        guard let function = UnsafeRawPointer(bitPattern: entry.handler) else { continue }
        let answer = Desc.withTemporary(event) {
            unsafeBitCast(function, to: EventHandler.self)(UnsafeRawPointer($0), reply, UnsafeMutableRawPointer(bitPattern: entry.context))
        }.result
        if answer != Failure.eventNotHandled.rawValue { return answer }
    }
    return Failure.eventNotHandled.rawValue
}

/// Sends an Apple event and, where a place for it is given, hands back the reply.
// QUIRK: an event for the sending process is handled inside this call, on the calling thread, whatever the send
// mode asks for; the handler gets a reply that is an answer event, and the handler's answer is this function's.
// With no handler the answer is that the event was not handled. Observed on macOS 27.0 with events sent to the
// own process only. The system stops the program for something that is no event, where this refuses it. Pinned
// by TestSending in Tests/main.m.
@_cdecl("AESendMessage")
public func sendMessage(_ event: UnsafeRawPointer?, _ reply: UnsafeMutableRawPointer?, _ sendMode: Int32, _ timeout: Int) -> Int32 {
    guard let value = Desc.read(event), case .event = value.content else { return Int32(Failure.notAnAppleEvent.rawValue) }
    guard let target = try? value.attribute(forKey: Code.address), isOwnProcess(target) else { return Int32(Failure.processNotFound.rawValue) }
    let sent = Desc.withTemporary(value.reply(sender: getpid())) { dispatch(value, reply: $0) }
    Desc.write(sent.value, to: reply)
    return Int32(sent.result)
}

/// Whether this process may send an event to a target: it may to itself, and no other process is there.
@_cdecl("AEDeterminePermissionToAutomateTarget")
public func determinePermissionToAutomate(_ target: UnsafeRawPointer?, _ eventClass: UInt32, _ eventID: UInt32, _ askUser: UInt8) -> Int32 {
    guard let target = Desc.read(target) else { return Int32(Failure.parameter.rawValue) }
    return isOwnProcess(target) ? 0 : Int32(Failure.processNotFound.rawValue)
}

/// The port events arrive on. Events don't arrive from other processes, so there is none.
@_cdecl("AEGetRegisteredMachPort")
public func registeredMachPort() -> UInt32 { 0 }

/// Handles an event that arrived as a message. None arrives, so none is handled.
@_cdecl("AEProcessMessage")
public func processMessage(_ header: UnsafeMutableRawPointer?) -> Int32 { Int32(Failure.eventNotHandled.rawValue) }

/// Reads an event out of a message. No message carries one here.
@_cdecl("AEDecodeMessage")
public func decodeMessage(_ header: UnsafeMutableRawPointer?, _ event: UnsafeMutableRawPointer?, _ reply: UnsafeMutableRawPointer?) -> Int32 {
    Desc.clear(event)
    Desc.clear(reply)
    return Int32(Failure.parameter.rawValue)
}

// MARK: Processes elsewhere

#if canImport(Darwin)
/// What an AERemoteProcessResolverRef points to: the address it was made for. Nothing is asked over a network.
final class RemoteProcessResolver {
    let url: CFURL?
    init(url: CFURL?) { self.url = url }
}

/// Makes a resolver for the processes at an address.
@_cdecl("AECreateRemoteProcessResolver")
public func createRemoteProcessResolver(_ allocator: CFAllocator?, _ url: CFURL?) -> UnsafeMutableRawPointer? {
    Unmanaged.passRetained(RemoteProcessResolver(url: url)).toOpaque()
}
#else
/// What an AERemoteProcessResolverRef points to. The address it was made for isn't kept off Apple platforms, where
/// Core Foundation's types aren't Swift's to hold; nothing is asked of it.
final class RemoteProcessResolver {}

/// Makes a resolver for the processes at an address.
@_cdecl("AECreateRemoteProcessResolver")
public func createRemoteProcessResolver(_ allocator: UnsafeRawPointer?, _ url: UnsafeRawPointer?) -> UnsafeMutableRawPointer? {
    Unmanaged.passRetained(RemoteProcessResolver()).toOpaque()
}
#endif

/// Lets go of a resolver.
@_cdecl("AEDisposeRemoteProcessResolver")
public func disposeRemoteProcessResolver(_ resolver: UnsafeMutableRawPointer?) {
    guard let resolver else { return }
    Unmanaged<RemoteProcessResolver>.fromOpaque(resolver).release()
}

/// The processes a resolver found: none, with an error that says the operation is not supported.
@_cdecl("AERemoteProcessResolverGetProcesses")
public func remoteProcessResolverGetProcesses(_ resolver: UnsafeMutableRawPointer?, _ error: UnsafeMutableRawPointer?) -> UnsafeRawPointer? {
    // A CFStreamError: the POSIX domain, 1, in a CFIndex, and the error's number after it.
    error?.storeBytes(of: 1, as: Int.self)
    error?.storeBytes(of: ENOTSUP, toByteOffset: MemoryLayout<Int>.size, as: Int32.self)
    return nil
}

/// Asks a resolver to tell a function when it is done. It never is, so the function is not called.
@_cdecl("AERemoteProcessResolverScheduleWithRunLoop")
public func remoteProcessResolverSchedule(_ resolver: UnsafeMutableRawPointer?, _ runLoop: UnsafeRawPointer?, _ mode: UnsafeRawPointer?, _ callback: UnsafeRawPointer?, _ context: UnsafeRawPointer?) {}
