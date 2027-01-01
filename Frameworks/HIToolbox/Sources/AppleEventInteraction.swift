// HIToolbox is a macOS framework; the C interface also builds where there is no SDK.
#if os(macOS) || !canImport(Darwin)
import Foundation
import HIToolboxPrivate
#if canImport(HIToolboxHeaders)
import HIToolboxHeaders
#endif
#if os(macOS)
import CoreServices
#endif

private let parameterError: Int32 = -50
private let eventParameterNotFound: Int32 = -9870
private let noOutstandingHighLevelEvent: Int16 = -608
private let processNotFound: Int16 = -600
private let eventNotHandled: Int16 = -1708
private let replyNotValid: Int16 = -1709
private let timedOut: Int16 = -1712
private let noUserInteraction: Int16 = -1713
private let nullDescriptor = AEDesc(descriptorType: 0x6E75_6C6C, dataHandle: nil)  // typeNull
private let appleEventType: UInt32 = 0x6165_7674  // typeAppleEvent, 'aevt'

// The Apple Event Manager's codes, by number: its headers are the SDK's on macOS and not there elsewhere.
private let wildcard: UInt32 = 0x2A2A_2A2A  // typeWildCard
private let int16Type: UInt32 = 0x7368_6F72  // typeSInt16, 'shor'
private let codeType: UInt32 = 0x7479_7065  // typeType, 'type'
private let serialNumberType: UInt32 = 0x7073_6E20  // typeProcessSerialNumber, 'psn '
private let processIDType: UInt32 = 0x6B70_6964  // typeKernelProcessID, 'kpid'
private let returnIDKey: UInt32 = 0x7274_6964  // keyReturnIDAttr, 'rtid'
private let eventClassKey: UInt32 = 0x6576_636C  // keyEventClassAttr, 'evcl'
private let eventIDKey: UInt32 = 0x6576_6964  // keyEventIDAttr, 'evid'
private let addressKey: UInt32 = 0x6164_6472  // keyAddressAttr, 'addr'
private let coreEventClass: UInt32 = 0x6165_7674  // kCoreEventClass, 'aevt'
private let answerID: UInt32 = 0x616E_7372  // kAEAnswer, 'ansr'

private typealias Handler = @convention(c) (UnsafePointer<AppleEvent>?, UnsafeMutablePointer<AppleEvent>?, UnsafeMutableRawPointer?) -> Int16

/// An Apple event as the handling state tells it apart: by its return ID,
/// class and ID, which copies share, where there is an Apple Event Manager
/// (macOS, and the 32-bit library elsewhere, which links one); else by its
/// storage.
private struct EventIdentity: Hashable {
    var returnID: Int16
    var eventClass: UInt32
    var eventID: UInt32
}

private let session = AppleEventSession<AppleEvent, EventIdentity>()

private func identity(_ event: UnsafePointer<AppleEvent>?) -> EventIdentity? {
    guard let event, event.pointee.descriptorType == appleEventType else { return nil }
    #if os(macOS) || !_pointerBitWidth(_64)
    func attribute<T: FixedWidthInteger>(_ keyword: UInt32, _ type: UInt32, _: T.Type) -> T? {
        var value: T = 0
        return AEGetAttributePtr(event, keyword, type, nil, &value, MemoryLayout<T>.size, nil) == 0 ? value : nil
    }
    guard let returnID = attribute(returnIDKey, int16Type, Int16.self),
          let eventClass = attribute(eventClassKey, codeType, UInt32.self),
          let eventID = attribute(eventIDKey, codeType, UInt32.self) else { return nil }
    return EventIdentity(returnID: returnID, eventClass: eventClass, eventID: eventID)
    #else
    let storage = UInt(bitPattern: event.pointee.dataHandle)
    return EventIdentity(returnID: Int16(truncatingIfNeeded: storage), eventClass: UInt32(truncatingIfNeeded: storage >> 16), eventID: UInt32(truncatingIfNeeded: storage >> 48))
    #endif
}

/// AEGetInteractionAllowed: the user interaction level.
@c(AEGetInteractionAllowed)
public func appleEventInteractionAllowed(_ level: UnsafeMutablePointer<Int8>?) -> Int16 {
    guard let level else { return Int16(parameterError) }
    level.pointee = session.interactionLevel
    return 0
}

/// AESetInteractionAllowed: sets the user interaction level.
@c(AESetInteractionAllowed)
public func setAppleEventInteractionAllowed(_ level: Int8) -> Int16 {
    session.setInteractionLevel(level) ? 0 : Int16(parameterError)
}

/// AEInteractWithUser: whether the application may come forward to ask the
/// user something. There is no desktop it can be brought to the front of.
@c(AEInteractWithUser)
public func appleEventInteractWithUser(_ timeout: Int32, _ notification: UnsafeMutableRawPointer?,
                                       _ idle: UnsafeRawPointer?) -> Int16 {
    noUserInteraction
}

/// AEGetTheCurrentEvent: the Apple event being handled, or a null descriptor.
@c(AEGetTheCurrentEvent)
public func currentAppleEvent(_ output: UnsafeMutablePointer<AppleEvent>?) -> Int16 {
    guard let output else { return Int16(parameterError) }
    output.pointee = session.current ?? nullDescriptor
    return 0
}

/// AESetTheCurrentEvent: makes an event current in place of a suspended one.
@c(AESetTheCurrentEvent)
public func setCurrentAppleEvent(_ event: UnsafePointer<AppleEvent>?) -> Int16 {
    guard let event, let identity = identity(event) else { return Int16(parameterError) }
    session.setCurrent(event.pointee, identity: identity)
    return 0
}

/// AESuspendTheCurrentEvent: suspends the current event, if it is the one given.
@c(AESuspendTheCurrentEvent)
public func suspendCurrentAppleEvent(_ event: UnsafePointer<AppleEvent>?) -> Int16 {
    guard let identity = identity(event) else { return Int16(parameterError) }
    session.suspend(identity)
    return 0
}

/// AEResumeTheCurrentEvent: finishes a suspended event, without dispatching
/// it, with the standard dispatch or with the caller's handler.
@c(AEResumeTheCurrentEvent)
public func resumeCurrentAppleEvent(_ event: UnsafePointer<AppleEvent>?, _ reply: UnsafePointer<AppleEvent>?,
                                    _ dispatcher: UnsafeRawPointer?, _ refcon: UnsafeMutableRawPointer?) -> Int16 {
    guard let event, let identity = identity(event), session.resume(identity) else { return Int16(parameterError) }
    guard let dispatcher else { return 0 }
    var answer = reply?.pointee ?? nullDescriptor
    if UInt(bitPattern: dispatcher) == UInt.max {
        return session.handle(event.pointee, identity: identity) { standardDispatch(event, &answer) }.result
    }
    let handler = unsafeBitCast(dispatcher, to: Handler.self)
    return session.handle(event.pointee, identity: identity) { handler(event, &answer, refcon) }.result
}

/// AEResetTimer: would tell the sender to wait longer. A reply that is not
/// an Apple event is not valid; no sender's timer can be reached from here.
@c(AEResetTimer)
public func resetAppleEventTimer(_ reply: UnsafePointer<AppleEvent>?) -> Int16 {
    guard let reply, reply.pointee.descriptorType == appleEventType else { return replyNotValid }
    return processNotFound
}

/// AEProcessAppleEvent: Apple events reach the application through the
/// Apple Event Manager's own source here, so no high-level event is waiting,
/// but for the one the 32-bit library's event queue gives as the program
/// launches: its record sends the open application event to its handler.
@c(AEProcessAppleEvent)
public func processAppleEvent(_ record: UnsafeRawPointer?) -> Int16 {
    guard let record else { return Int16(parameterError) }
    #if !canImport(Darwin) && !_pointerBitWidth(_64)
    let given = record.assumingMemoryBound(to: EventRecord.self).pointee
    if given.what == 23, given.message == UInt(coreEventClass), ApplicationRun.shared.takeLaunchSend() {  // kHighLevelEvent
        return sendLaunchAppleEvent() ? 0 : eventNotHandled
    }
    #endif
    return noOutstandingHighLevelEvent
}

/// AEProcessEvent: dispatches the Apple event a kEventAppleEvent Carbon
/// event carries. None made here carries one.
@c(AEProcessEvent)
public func processAppleEventCarbonEvent(_ event: OpaquePointer?) -> Int32 {
    guard let event = reference(event),
          event.event.type == GraphiteEvents.EventType(eventClass: "eppc", kind: 1) else { return parameterError }
    return eventParameterNotFound
}

#if os(macOS) || !_pointerBitWidth(_64)
/// The handler installed for an event's class and ID, wildcards last.
private func standardDispatch(_ event: UnsafePointer<AppleEvent>, _ reply: UnsafeMutablePointer<AppleEvent>) -> Int16 {
    guard let identity = identity(event) else { return Int16(parameterError) }
    for (eventClass, eventID) in [(identity.eventClass, identity.eventID), (identity.eventClass, wildcard),
                                  (wildcard, identity.eventID), (wildcard, wildcard)] {
        var handler: AEEventHandlerUPP?
        var refcon: UnsafeMutableRawPointer?
        if AEGetEventHandler(eventClass, eventID, &handler, &refcon, false) == 0, let handler {
            return handler(event, reply, refcon)
        }
    }
    return eventNotHandled
}

/// Whether an event is addressed to this process.
private func isAddressedToSelf(_ event: UnsafePointer<AppleEvent>) -> Bool {
    var type: UInt32 = 0
    var bytes = [UInt8](repeating: 0, count: 16)
    var size = 0
    guard AEGetAttributePtr(event, addressKey, wildcard, &type, &bytes, bytes.count, &size) == 0 else { return false }
    switch type {
    case serialNumberType where size >= 8:
        let low = bytes.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: 4, as: UInt32.self) }
        let high = bytes.withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) }
        return high == 0 && low == 2  // kCurrentProcess
    case processIDType where size >= 4:
        return bytes.withUnsafeBytes { $0.loadUnaligned(as: Int32.self) } == getpid()
    default:
        return false
    }
}

#if !canImport(Darwin) && !_pointerBitWidth(_64)
/// kAEOpenApplication, 'oapp'.
let openApplicationID: UInt32 = 0x6F61_7070
/// kAEQuitApplication, 'quit'.
let quitApplicationID: UInt32 = 0x7175_6974

/// kAEOpenDocuments, 'odoc'.
let openDocumentsID: UInt32 = 0x6F64_6F63
private let fileReferenceType: UInt32 = 0x6673_7266  // typeFSRef, 'fsrf'
private let directObjectKey: UInt32 = 0x2D2D_2D2D  // keyDirectObject, '----'

// The Apple Event Manager's and the File Manager's.
@_silgen_name("AECreateList")
private func createList(_ factoring: UnsafeRawPointer?, _ size: Int, _ isRecord: UInt8, _ output: UnsafeMutablePointer<AEDesc>) -> Int16
@_silgen_name("AEPutPtr")
private func putPointer(_ list: UnsafeMutablePointer<AEDesc>, _ index: Int, _ type: UInt32, _ data: UnsafeRawPointer?, _ size: Int) -> Int16
@_silgen_name("AEPutParamDesc")
private func putParameter(_ event: UnsafeMutablePointer<AEDesc>, _ keyword: UInt32, _ descriptor: UnsafePointer<AEDesc>) -> Int16
@_silgen_name("FSPathMakeRef")
private func makeReference(_ path: UnsafePointer<CChar>, _ reference: UnsafeMutableRawPointer, _ isDirectory: UnsafeMutablePointer<UInt8>?) -> Int32

/// The files the program was started with, each as an FSRef's 80 bytes: those the environment names that are there.
private let launchDocuments: [[UInt8]] = {
    let setting = getenv(LaunchDocuments.variable).map { String(cString: $0) }
    return LaunchDocuments.paths(setting: setting, workingDirectory: FileManager.default.currentDirectoryPath).compactMap { path in
        var reference = [UInt8](repeating: 0, count: 80)
        return makeReference(path, &reference, nil) == 0 ? reference : nil
    }
}()

/// The ID of the Apple event the program launches with: open documents if it was started with files and has a
/// handler for that, and else open application.
var launchAppleEventID: UInt32 {
    var handler: AEEventHandlerUPP?
    var refcon: UnsafeMutableRawPointer?
    guard !launchDocuments.isEmpty, AEGetEventHandler(coreEventClass, openDocumentsID, &handler, &refcon, false) == 0, handler != nil else {
        return openApplicationID
    }
    return openDocumentsID
}

/// Sends the Apple event the program launches with; false if it has no handler for it.
func sendLaunchAppleEvent() -> Bool {
    let eventID = launchAppleEventID
    return sendRequiredAppleEvent(eventID, documents: eventID == openDocumentsID ? launchDocuments : [])
}

/// Sends the process one of the required Apple events, with no reply
/// asked for, if a handler is installed for it; false with none. Files
/// are its direct object, a list of file references.
func sendRequiredAppleEvent(_ eventID: UInt32, documents: [[UInt8]] = []) -> Bool {
    var handler: AEEventHandlerUPP?
    var refcon: UnsafeMutableRawPointer?
    guard AEGetEventHandler(coreEventClass, eventID, &handler, &refcon, false) == 0, handler != nil else { return false }
    var serial: (UInt32, UInt32) = (0, 2)  // kCurrentProcess
    var target = nullDescriptor, event = nullDescriptor
    guard AECreateDesc(serialNumberType, &serial, 8, &target) == 0 else { return false }
    defer { _ = AEDisposeDesc(&target) }
    guard AECreateAppleEvent(coreEventClass, eventID, &target, -1, 0, &event) == 0 else { return false }  // kAutoGenerateReturnID
    defer { _ = AEDisposeDesc(&event) }
    if !documents.isEmpty {
        var list = nullDescriptor
        guard createList(nil, 0, 0, &list) == 0 else { return false }
        defer { _ = AEDisposeDesc(&list) }
        for document in documents {
            guard putPointer(&list, 0, fileReferenceType, document, document.count) == 0 else { return false }
        }
        guard putParameter(&event, directObjectKey, &list) == 0 else { return false }
    }
    _ = sendAppleEvent(&event, nil, 1, 0, -1, nil, nil)  // kAENoReply, kAEDefaultTimeout
    return true
}
#endif

/// AESend: an event to this process is handled at once, with the reply
/// made for it; any other goes through the Apple Event Manager.
@c(AESend)
public func sendAppleEvent(_ event: UnsafePointer<AppleEvent>?, _ reply: UnsafeMutablePointer<AppleEvent>?,
                           _ mode: Int32, _ priority: Int16, _ timeout: Int32,
                           _ idle: UnsafeRawPointer?, _ filter: UnsafeRawPointer?) -> Int16 {
    guard let event, let identity = identity(event) else { return Int16(parameterError) }
    var answer = nullDescriptor
    guard isAddressedToSelf(event) else {
        let status = AESendMessage(event, &answer, mode, Int(timeout))
        if let reply { reply.pointee = answer } else { _ = AEDisposeDesc(&answer) }
        return Int16(truncatingIfNeeded: status)
    }
    var address = nullDescriptor
    _ = AECreateAppleEvent(coreEventClass, answerID, &address, identity.returnID, 0, &answer)  // kAnyTransactionID
    let outcome = session.handle(event.pointee, identity: identity) { standardDispatch(event, &answer) }
    if let reply { reply.pointee = answer } else { _ = AEDisposeDesc(&answer) }
    // A handler that suspends the event it was sent makes the sender time out.
    return outcome.suspended ? timedOut : outcome.result
}
#else
private func standardDispatch(_ event: UnsafePointer<AppleEvent>, _ reply: UnsafeMutablePointer<AppleEvent>) -> Int16 {
    eventNotHandled
}

/// AESend: there is no Apple Event Manager here, so no handler for any event.
@c(AESend)
public func sendAppleEvent(_ event: UnsafePointer<AppleEvent>?, _ reply: UnsafeMutablePointer<AppleEvent>?,
                           _ mode: Int32, _ priority: Int16, _ timeout: Int32,
                           _ idle: UnsafeRawPointer?, _ filter: UnsafeRawPointer?) -> Int16 {
    guard identity(event) != nil else { return Int16(parameterError) }
    reply?.pointee = nullDescriptor
    return eventNotHandled
}
#endif
#endif
