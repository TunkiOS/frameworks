// HIToolbox is a macOS framework; the C interface also builds where there is no SDK.
#if os(macOS) || !canImport(Darwin)
import Foundation
import CoreFoundation
import HIToolboxPrivate
#if canImport(HIToolboxHeaders)
import HIToolboxHeaders
#endif

private typealias Loop = HIToolboxPrivate.EventLoop
private let paramErr: Int32 = -50
private let eventParameterNotFound: Int32 = -9870
private let eventLoopTimedOut: Int32 = -9875
private let eventLoopQuit: Int32 = -9876
private let eventAlreadyPosted: Int32 = -9860
private let eventNotInQueue: Int32 = -9877

func reference(_ event: OpaquePointer?) -> EventReference? {
    event.map { Unmanaged<EventReference>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
}

func owned(_ event: EventReference) -> OpaquePointer {
    OpaquePointer(Unmanaged.passRetained(event).toOpaque())
}

func borrowed(_ event: EventReference) -> OpaquePointer {
    OpaquePointer(Unmanaged.passUnretained(event).toOpaque())
}

func loop(_ pointer: OpaquePointer?) -> HIToolboxPrivate.EventLoop? {
    pointer.map { Unmanaged<Loop>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
}

private func pointer(_ loop: Loop) -> OpaquePointer {
    OpaquePointer(Unmanaged.passUnretained(loop).toOpaque())
}

func types(_ count: UInt, _ list: UnsafePointer<EventTypeSpec>?) -> Set<GraphiteEvents.EventType>? {
    if count == 0 { return [] }
    guard let list, let count = Int(exactly: count) else { return nil }
    return Set(UnsafeBufferPointer(start: list, count: count).map {
        GraphiteEvents.EventType(eventClass: FourCharCode($0.eventClass), kind: $0.eventKind)
    })
}

@c(GetCurrentEventTime)
public func currentEventTime() -> Double { ProcessInfo.processInfo.systemUptime }

@c(CreateEvent)
public func createEvent(_ allocator: UnsafeRawPointer?, _ eventClass: UInt32, _ kind: UInt32,
                        _ time: Double, _ attributes: UInt32, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output else { return paramErr }
    let event = CarbonEvent(type: GraphiteEvents.EventType(eventClass: FourCharCode(eventClass), kind: kind),
                            time: time == 0 ? currentEventTime() : time, attributes: attributes)
    output.pointee = owned(EventReference(event))
    return 0
}

@c(CopyEvent)
public func copyEvent(_ event: OpaquePointer?) -> OpaquePointer? {
    guard let source = reference(event) else { return nil }
    let copy = source.copy()
    // A copy keeps the Core Graphics event its original was made from.
    if let input = InputEventAttachments.shared.object(of: source) { InputEventAttachments.shared.attach(input, to: copy) }
    return owned(copy)
}

@c(CopyEventAs)
public func copyEventAs(_ allocator: UnsafeRawPointer?, _ event: OpaquePointer?, _ eventClass: UInt32, _ kind: UInt32) -> OpaquePointer? {
    guard var copy = reference(event)?.event else { return nil }
    copy.type = GraphiteEvents.EventType(eventClass: FourCharCode(eventClass), kind: kind)
    return owned(EventReference(copy))
}

@c(RetainEvent)
public func retainEvent(_ event: OpaquePointer?) -> OpaquePointer? {
    guard let value = reference(event) else { return nil }
    value.retain()
    return owned(value)
}

@c(ReleaseEvent)
public func releaseEvent(_ event: OpaquePointer?) {
    guard let event else { return }
    let reference = Unmanaged<EventReference>.fromOpaque(UnsafeRawPointer(event))
    let value = reference.takeUnretainedValue()
    value.release()
    if value.retainCount == 0 { InputEventAttachments.shared.detach(value) }
    reference.release()
}

@c(GetEventRetainCount)
public func eventRetainCount(_ event: OpaquePointer?) -> UInt { reference(event)?.retainCount ?? 0 }

@c(GetEventClass)
public func eventClass(_ event: OpaquePointer?) -> UInt32 { reference(event)?.event.type.eventClass.rawValue ?? 0 }

@c(GetEventKind)
public func eventKind(_ event: OpaquePointer?) -> UInt32 { reference(event)?.event.type.kind ?? 0 }

@c(GetEventTime)
public func eventTime(_ event: OpaquePointer?) -> Double { reference(event)?.event.time ?? 0 }

@c(SetEventTime)
public func setEventTime(_ event: OpaquePointer?, _ time: Double) -> Int32 {
    guard let event = reference(event) else { return paramErr }
    event.setTime(time)
    return 0
}

@c(SetEventParameter)
public func setEventParameter(_ event: OpaquePointer?, _ name: UInt32, _ type: UInt32,
                              _ size: UInt, _ data: UnsafeRawPointer?) -> Int32 {
    guard let event = reference(event), let count = Int(exactly: size), data != nil || count == 0 else { return paramErr }
    event.setParameter(FourCharCode(name), type: FourCharCode(type), bytes: Array(UnsafeRawBufferPointer(start: data, count: count)))
    return 0
}

@c(GetEventParameter)
public func getEventParameter(_ event: OpaquePointer?, _ name: UInt32, _ desired: UInt32,
                              _ actual: UnsafeMutablePointer<UInt32>?, _ size: UInt,
                              _ actualSize: UnsafeMutablePointer<UInt>?, _ output: UnsafeMutableRawPointer?) -> Int32 {
    guard let event = reference(event) else { return paramErr }
    guard let parameter = event.event.parameter(FourCharCode(name)) else { return eventParameterNotFound }
    guard let converted = ParameterConversion.convert(parameter, to: FourCharCode(desired)) else { return -1700 }
    actual?.pointee = converted.type.rawValue
    actualSize?.pointee = UInt(converted.bytes.count)
    if let output, let count = Int(exactly: min(size, UInt(converted.bytes.count))), count > 0 {
        converted.bytes.withUnsafeBytes { output.copyMemory(from: $0.baseAddress!, byteCount: count) }
    }
    return 0
}

@c(RemoveEventParameter)
public func removeEventParameter(_ event: OpaquePointer?, _ name: UInt32) -> Int32 {
    guard let event = reference(event) else { return paramErr }
    event.removeParameter(FourCharCode(name))
    return 0
}

@c(GetCurrentEventLoop)
public func currentEventLoop() -> OpaquePointer? { pointer(Loop.current) }

@c(GetMainEventLoop)
public func mainEventLoop() -> OpaquePointer? { pointer(Loop.main) }

@c(GetCurrentEventQueue)
public func currentEventQueue() -> OpaquePointer? { pointer(Loop.current) }

@c(GetMainEventQueue)
public func mainEventQueue() -> OpaquePointer? { pointer(Loop.main) }

@c(GetCFRunLoopFromEventLoop)
public func cfRunLoopFromEventLoop(_ eventLoop: OpaquePointer?) -> UnsafeRawPointer? {
    guard let eventLoop = loop(eventLoop) else { return nil }
    return UnsafeRawPointer(Unmanaged.passUnretained(eventLoop.runLoop).toOpaque())
}

@c(PostEventToQueue)
public func postEvent(_ queue: OpaquePointer?, _ event: OpaquePointer?, _ priority: Int16) -> Int32 {
    guard let loop = loop(queue), let event = reference(event),
          let priority = GraphiteEvents.EventPriority(rawValue: Int(priority)) else { return paramErr }
    guard loop.post(event, priority: priority) else { return eventAlreadyPosted }
    // GetLastUserEventTime's answer: when the user's input last arrived here.
    if loop === Loop.main { ApplicationRun.shared.noteArrival(of: event.event.type, at: currentEventTime()) }
    return 0
}

@c(RemoveEventFromQueue)
public func removeEvent(_ queue: OpaquePointer?, _ event: OpaquePointer?) -> Int32 {
    guard let loop = loop(queue), let event = reference(event) else { return paramErr }
    return loop.remove(event) ? 0 : eventNotInQueue
}

@c(IsEventInQueue)
public func eventIsInQueue(_ queue: OpaquePointer?, _ event: OpaquePointer?) -> UInt8 {
    guard let loop = loop(queue), let event = reference(event) else { return 0 }
    return loop.contains(event) ? 1 : 0
}

@c(GetNumEventsInQueue)
public func numberOfQueuedEvents(_ queue: OpaquePointer?) -> UInt { UInt(loop(queue)?.count ?? 0) }

@c(FlushEventQueue)
public func flushEventQueue(_ queue: OpaquePointer?) -> Int32 {
    guard let loop = loop(queue) else { return paramErr }
    loop.flush()
    return 0
}

@c(FlushEventsMatchingListFromQueue)
public func flushMatchingEvents(_ queue: OpaquePointer?, _ count: UInt, _ list: UnsafePointer<EventTypeSpec>?) -> Int32 {
    guard let loop = loop(queue), let matching = types(count, list) else { return paramErr }
    loop.flush(matching: matching)
    return 0
}

@c(ReceiveNextEvent)
public func receiveNextEvent(_ count: UInt, _ list: UnsafePointer<EventTypeSpec>?, _ timeout: Double,
                             _ pull: UInt8, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output, let matching = types(count, list), !timeout.isNaN else { return paramErr }
    output.pointee = nil
    switch Loop.current.receive(matching: matching, timeout: timeout, pull: pull != 0) {
    case .event(let event):
        output.pointee = pull != 0 ? owned(event) : borrowed(event)
        return 0
    case .timedOut: return eventLoopTimedOut
    case .quit: return eventLoopQuit
    }
}

@c(QuitEventLoop)
public func quitEventLoop(_ eventLoop: OpaquePointer?) -> Int32 {
    guard let eventLoop = loop(eventLoop) else { return paramErr }
    eventLoop.quit()
    return 0
}

@c(RunCurrentEventLoop)
public func runCurrentEventLoop(_ timeout: Double) -> Int32 {
    guard !timeout.isNaN else { return paramErr }
    return Loop.current.run(timeout: timeout) ? eventLoopQuit : eventLoopTimedOut
}

private let secureInput = SecureEventInput()

@c(EnableSecureEventInput)
public func enableSecureEventInput() -> Int32 {
    secureInput.enable()
    return 0
}

@c(DisableSecureEventInput)
public func disableSecureEventInput() -> Int32 { secureInput.disable() ? 0 : paramErr }

@c(IsSecureEventInputEnabled)
public func isSecureEventInputEnabled() -> UInt8 { secureInput.isEnabled ? 1 : 0 }
#endif
