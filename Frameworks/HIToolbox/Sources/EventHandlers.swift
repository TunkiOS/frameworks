// HIToolbox is a macOS framework; the C interface also builds where there is no SDK.
#if os(macOS) || !canImport(Darwin)
import Foundation
import HIToolboxPrivate
#if canImport(HIToolboxHeaders)
import HIToolboxHeaders
#endif

private typealias HandlerProcedure = @convention(c) (OpaquePointer?, OpaquePointer?, UnsafeMutableRawPointer?) -> Int32
private let parameterError: Int32 = -50
private let eventNotHandled: Int32 = -9874
private let handlerAlreadyInstalled: Int32 = -9866

private final class HandlerRegistration {
    let target: EventDispatchTarget
    let id: UInt64

    init(target: EventDispatchTarget, id: UInt64) {
        self.target = target
        self.id = id
    }
}

private final class HandlerCall {
    let next: (EventReference) -> EventHandlingResult

    init(_ next: @escaping (EventReference) -> EventHandlingResult) { self.next = next }
}

private let registrationLock = NSLock()
nonisolated(unsafe) private var registrations: [OpaquePointer: HandlerRegistration] = [:]

private func target(_ pointer: OpaquePointer?) -> EventDispatchTarget? {
    pointer.map { Unmanaged<EventDispatchTarget>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
}

private func pointer(_ target: EventDispatchTarget) -> OpaquePointer {
    OpaquePointer(Unmanaged.passUnretained(target).toOpaque())
}

private func result(_ status: Int32) -> EventHandlingResult {
    switch status {
    case 0: return .handled
    case eventNotHandled: return .notHandled
    default: return .error(status)
    }
}

private func status(_ result: EventHandlingResult) -> Int32 {
    switch result {
    case .handled: return 0
    case .notHandled: return eventNotHandled
    case .error(let status): return status
    }
}

private func registration(_ pointer: OpaquePointer?) -> HandlerRegistration? {
    guard let pointer else { return nil }
    registrationLock.lock()
    defer { registrationLock.unlock() }
    return registrations[pointer]
}

/// Calls a program's handler by itself with an event. What it passes on is
/// handled.
func callEventHandler(_ procedure: UnsafeRawPointer, _ event: EventReference, _ data: UnsafeMutableRawPointer?) -> EventHandlingResult {
    let call = HandlerCall { _ in .handled }
    let handler = unsafeBitCast(procedure, to: HandlerProcedure.self)
    return withExtendedLifetime(call) { result(handler(OpaquePointer(Unmanaged.passUnretained(call).toOpaque()), borrowed(event), data)) }
}

@c(GetApplicationEventTarget)
public func applicationEventTarget() -> OpaquePointer? { pointer(.application) }

@c(GetEventDispatcherTarget)
public func eventDispatcherTarget() -> OpaquePointer? { pointer(.dispatcher) }

@c(GetEventMonitorTarget)
public func eventMonitorTarget() -> OpaquePointer? { pointer(.monitor) }

@c(InstallEventHandler)
public func installEventHandler(_ targetRef: OpaquePointer?, _ procedure: UnsafeRawPointer?, _ count: UInt,
                                _ list: UnsafePointer<EventTypeSpec>?, _ data: UnsafeMutableRawPointer?,
                                _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let target = target(targetRef), let procedure, let matching = types(count, list) else { return parameterError }
    let key = EventHandlerKey(procedure: UInt(bitPattern: procedure), userData: UInt(bitPattern: data))
    let handler = unsafeBitCast(procedure, to: HandlerProcedure.self)
    guard let id = target.install(key: key, types: matching, handler: { event, next in
        withoutActuallyEscaping(next) { continuation in
            let call = HandlerCall(continuation)
            let pointer = OpaquePointer(Unmanaged.passUnretained(call).toOpaque())
            return withExtendedLifetime(call) { result(handler(pointer, borrowed(event), data)) }
        }
    }) else { return handlerAlreadyInstalled }
    let registration = HandlerRegistration(target: target, id: id)
    let pointer = OpaquePointer(Unmanaged.passUnretained(registration).toOpaque())
    registrationLock.lock()
    registrations[pointer] = registration
    registrationLock.unlock()
    output?.pointee = pointer
    return 0
}

@c(RemoveEventHandler)
public func removeEventHandler(_ handler: OpaquePointer?) -> Int32 {
    guard let handler, let registration = registration(handler), registration.target.remove(registration.id) else { return parameterError }
    registrationLock.lock()
    registrations.removeValue(forKey: handler)
    registrationLock.unlock()
    return 0
}

@c(AddEventTypesToHandler)
public func addEventTypes(_ handler: OpaquePointer?, _ count: UInt, _ list: UnsafePointer<EventTypeSpec>?) -> Int32 {
    guard let registration = registration(handler), let matching = types(count, list) else { return parameterError }
    return registration.target.addTypes(matching, to: registration.id) ? 0 : parameterError
}

@c(RemoveEventTypesFromHandler)
public func removeEventTypes(_ handler: OpaquePointer?, _ count: UInt, _ list: UnsafePointer<EventTypeSpec>?) -> Int32 {
    guard let registration = registration(handler), let matching = types(count, list) else { return parameterError }
    return registration.target.removeTypes(matching, from: registration.id) ? 0 : parameterError
}

@c(CallNextEventHandler)
public func callNextEventHandler(_ call: OpaquePointer?, _ event: OpaquePointer?) -> Int32 {
    guard let call, let event = reference(event) else { return parameterError }
    return status(Unmanaged<HandlerCall>.fromOpaque(UnsafeRawPointer(call)).takeUnretainedValue().next(event))
}

@c(SendEventToEventTarget)
public func sendEvent(_ event: OpaquePointer?, _ targetRef: OpaquePointer?) -> Int32 {
    sendEventWithOptions(event, targetRef, 0)
}

@c(SendEventToEventTargetWithOptions)
public func sendEventWithOptions(_ event: OpaquePointer?, _ targetRef: OpaquePointer?, _ options: UInt32) -> Int32 {
    guard let target = target(targetRef), let reference = reference(event) else { return parameterError }
    let toAll = options & 2 != 0
    // The dispatcher passes what its own handlers leave on to the application.
    if target === EventDispatchTarget.dispatcher { return status(EventDispatchTarget.dispatch(reference, toAllHandlers: toAll)) }
    // What a target's handlers leave goes on to the target that contains it.
    return status(target.sendThroughChain(reference, toAllHandlers: toAll))
}
#endif
