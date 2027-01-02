// HIToolbox is a macOS framework; the C interface also builds where there is no SDK.
#if os(macOS) || !canImport(Darwin)
import Foundation
import CoreFoundation
import GraphiteCore
import GraphiteEvents
import GraphiteViews
import HIToolboxPrivate
#if canImport(HIToolboxHeaders)
import HIToolboxHeaders
#endif

// HIObject.h. Each HIObjectRef is a Core Foundation instance whose model,
// kept by its address, is HIToolboxPrivate's HIObjectInstance. The model
// does the work; these functions convert arguments and call into a
// program's handlers.

@_silgen_name("HIToolboxSetObjectFinalizer")
private func setObjectFinalizer(_ finalizer: @convention(c) (UnsafeRawPointer?) -> Void)

@_silgen_name("HIToolboxObjectTypeID")
private func objectTypeID() -> UInt

@_silgen_name("HIToolboxCreateObjectInstance")
private func createObjectInstance() -> UnsafeRawPointer?

private typealias HandlerProcedure = @convention(c) (OpaquePointer?, OpaquePointer?, UnsafeMutableRawPointer?) -> Int32
private let parameterError: Int32 = -50
/// cfragNoSymbolErr: the bundle has no entry point to make an object with.
private let noSymbol: Int32 = -2813

// MARK: Core Foundation

/// The text of a Core Foundation string, or nil if the pointer is not one.
func string(_ pointer: UnsafeRawPointer?) -> String? {
    guard let pointer else { return nil }
    let value = Unmanaged<CFTypeRef>.fromOpaque(pointer).takeUnretainedValue()
    guard CFGetTypeID(value) == CFStringGetTypeID() else { return nil }
    // A bit cast, not a downcast: the portable Core Foundation's strings are
    // instances of a bridged class, not of CFString itself.
    let text = unsafeBitCast(value, to: CFString.self)
    let length = CFStringGetLength(text)
    var characters = [UniChar](repeating: 0, count: length)
    CFStringGetCharacters(text, CFRangeMake(0, length), &characters)
    return String(utf16CodeUnits: characters, count: length)
}

/// A new Core Foundation string, which the caller owns.
func createString(_ text: String) -> UnsafeMutableRawPointer? {
    let characters = Array(text.utf16)
    guard let value = CFStringCreateWithCharacters(nil, characters, characters.count) else { return nil }
    return Unmanaged.passRetained(value).toOpaque()
}

func retain(_ address: UInt) {
    guard let pointer = UnsafeRawPointer(bitPattern: address) else { return }
    _ = Unmanaged<CFTypeRef>.fromOpaque(pointer).retain()
}

func release(_ address: UInt) {
    guard let pointer = UnsafeRawPointer(bitPattern: address) else { return }
    Unmanaged<CFTypeRef>.fromOpaque(pointer).release()
}

// MARK: Objects

private enum Objects {
    /// Installs the finalizer once, before the first object is made.
    static let setUp: Void = setObjectFinalizer { pointer in
        guard let pointer, let object = HIObjectInstance.at(UInt(bitPattern: pointer)) else { return }
        for leave in leaving { leave(object.address) }
        for delegate in object.destroy(makeEvent: { event(HIObjectEvent.destruct) }) { release(delegate.address) }
        for finalize in finalizers { finalize(object.address) }
    }

    /// What some of them do before the object's classes destroy it.
    nonisolated(unsafe) static var leaving: [(UInt) -> Void] = []

    /// What the Toolbox's own kinds of object do when one of theirs goes.
    nonisolated(unsafe) static var finalizers: [(UInt) -> Void] = []

    /// A new Core Foundation instance with its model.
    static func make(_ type: HIObjectClassRecord?, classIdentifier: String? = nil,
                     target: EventDispatchTarget = EventDispatchTarget()) -> HIObjectInstance? {
        _ = setUp
        guard let pointer = createObjectInstance() else { return nil }
        return HIObjectInstance(address: UInt(bitPattern: pointer), objectClass: type, classIdentifier: classIdentifier, target: target)
    }

    /// The Toolbox's own objects that own its standard targets, made on first use.
    static let lock = NSLock()
    nonisolated(unsafe) static var standard: [ObjectIdentifier: HIObjectInstance] = [:]

    static func owner(of target: EventDispatchTarget) -> HIObjectInstance? {
        if let object = HIObjectInstance.owning(target) { return object }
        let identifier: String?
        if target === EventDispatchTarget.application {
            identifier = "com.apple.HIApplication"
        } else if target === EventDispatchTarget.dispatcher || target === EventDispatchTarget.monitor {
            identifier = nil
        } else {
            return nil
        }
        lock.lock()
        defer { lock.unlock() }
        if let object = standard[ObjectIdentifier(target)] { return object }
        guard let object = make(nil, classIdentifier: identifier, target: target) else { return nil }
        // QUIRK: the application's object is not ignored for archiving; observed
        // with HIObjectIsArchivingIgnored on macOS 27.0.1, pinned by
        // applicationTargetBelongsToAnObject in HIObjectABI.c.
        object.isArchivingIgnored = identifier == nil
        standard[ObjectIdentifier(target)] = object
        return object
    }
}

/// A new object of the Toolbox's own that belongs to no registered class,
/// such as a menu, which the caller owns; `finalize` runs for every such
/// object of any kind when it goes, and is installed once by each kind.
func makeToolboxObject(classIdentifier: String?) -> HIObjectInstance? {
    Objects.make(nil, classIdentifier: classIdentifier)
}

/// Installs what a kind of the Toolbox's own objects does when one goes.
func addToolboxObjectFinalizer(_ finalize: @escaping (UInt) -> Void) {
    Objects.finalizers.append(finalize)
}

/// Installs what a kind of object does before the classes of one destroy it,
/// while its handlers still get events.
func addToolboxObjectLeaving(_ leave: @escaping (UInt) -> Void) {
    Objects.leaving.append(leave)
}

private func event(_ type: GraphiteEvents.EventType) -> EventReference {
    EventReference(CarbonEvent(type: type, time: currentEventTime()))
}

private func object(_ pointer: OpaquePointer?) -> HIObjectInstance? {
    pointer.flatMap { HIObjectInstance.at(UInt(bitPattern: UnsafeRawPointer($0))) }
}

func objectPointer(_ object: HIObjectInstance?) -> OpaquePointer? {
    object.flatMap { OpaquePointer(bitPattern: $0.address) }
}

func targetPointer(_ target: EventDispatchTarget) -> OpaquePointer {
    OpaquePointer(Unmanaged.passUnretained(target).toOpaque())
}

private func dispatchTarget(_ pointer: OpaquePointer?) -> EventDispatchTarget? {
    pointer.map { Unmanaged<EventDispatchTarget>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
}

// MARK: Classes

@c(HIObjectRegisterSubclass)
public func registerObjectSubclass(_ classID: UnsafeRawPointer?, _ baseClassID: UnsafeRawPointer?, _ options: UInt32,
                                   _ procedure: UnsafeRawPointer?, _ count: UInt, _ list: UnsafePointer<EventTypeSpec>?,
                                   _ constructData: UnsafeMutableRawPointer?,
                                   _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    #if !canImport(Darwin) && !_pointerBitWidth(_64)
    _ = Toolbars.setUp
    _ = Views.setUp
    #endif
    guard let identifier = string(classID) else { return parameterError }
    var base: String?
    if baseClassID != nil {
        guard let name = string(baseClassID) else { return parameterError }
        base = name
    }
    var handler: HIObjectClassHandler?
    if let procedure {
        guard count > 0, let matching = types(count, list) else { return parameterError }
        let call = unsafeBitCast(procedure, to: HandlerProcedure.self)
        // The caller's list need not outlive the call.
        let specs = Array(UnsafeBufferPointer(start: list, count: Int(count)))
        handler = HIObjectClassHandler(types: matching, constructData: UInt(bitPattern: constructData), construct: { event in
            call(nil, borrowed(event), constructData)
        }, call: { event, userData in
            callEventHandler(procedure, event, UnsafeMutableRawPointer(bitPattern: userData))
        }, install: { target, userData in
            // The same procedure and data twice on one target would be one
            // handler; the second install is refused and changes nothing.
            _ = specs.withUnsafeBufferPointer {
                installEventHandler(targetPointer(target), procedure, UInt($0.count), $0.baseAddress,
                                    UnsafeMutableRawPointer(bitPattern: userData), nil)
            }
        })
    }
    switch HIObjectClassRegistry.shared.register(identifier, base: base, options: options, handler: handler) {
    case .success(let record):
        output?.pointee = OpaquePointer(Unmanaged.passUnretained(record).toOpaque())
        return 0
    case .failure(let failure):
        return failure.status
    }
}

@c(HIObjectUnregisterClass)
public func unregisterObjectClass(_ reference: OpaquePointer?) -> Int32 {
    // A reference that was unregistered already may be gone, so it is only
    // looked up among the registered classes, never followed.
    guard let reference, let record = HIObjectClassRegistry.shared.record(at: UInt(bitPattern: UnsafeRawPointer(reference))) else {
        return parameterError
    }
    return HIObjectClassRegistry.shared.unregister(record)
}

// MARK: Creating objects

@c(HIObjectCreate)
public func createObject(_ classID: UnsafeRawPointer?, _ constructData: OpaquePointer?,
                         _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    #if !canImport(Darwin) && !_pointerBitWidth(_64)
    _ = Toolbars.setUp
    _ = Views.setUp
    #endif
    guard let output, let identifier = string(classID), let type = HIObjectClassRegistry.shared[identifier] else {
        return parameterError
    }
    guard type.type.handler != nil else { return HIObjectStatus.classIsAbstract }
    var initialization = event(HIObjectEvent.initialize)
    if constructData != nil {
        guard let given = reference(constructData), given.event.type == HIObjectEvent.initialize else { return parameterError }
        initialization = given
    }
    if type.isSingleton, let shared = type.sharedInstance {
        retain(shared.address)
        output.pointee = objectPointer(shared)
        return 0
    }
    guard let object = Objects.make(type) else { return -108 }
    var status = object.construct { event(HIObjectEvent.construct) }
    if status == 0 { status = object.initialize(with: initialization) }
    if status == 0 { status = addInitialDelegates(object, from: initialization) }
    guard status == 0 else {
        release(object.address)
        return status
    }
    if type.isSingleton {
        type.sharedInstance = object
        retain(object.address)
    }
    output.pointee = objectPointer(object)
    return 0
}

/// kEventParamBeforeDelegates and kEventParamAfterDelegates: arrays of
/// objects an initialize event asks to be installed as delegates.
private func addInitialDelegates(_ object: HIObjectInstance, from event: EventReference) -> Int32 {
    let positions: [(GraphiteCore.FourCharCode, DelegatePosition)] = [("bdel", .before), ("adel", .after)]
    for (name, position) in positions {
        guard let parameter = event.event.parameter(name), parameter.bytes.count == MemoryLayout<UInt>.size else { continue }
        let address = parameter.bytes.withUnsafeBytes { $0.loadUnaligned(as: UInt.self) }
        guard let pointer = UnsafeRawPointer(bitPattern: address) else { continue }
        let value = Unmanaged<CFTypeRef>.fromOpaque(pointer).takeUnretainedValue()
        guard CFGetTypeID(value) == CFArrayGetTypeID() else { return parameterError }
        let array = unsafeBitCast(value, to: CFArray.self)
        for index in 0..<CFArrayGetCount(array) {
            let element = OpaquePointer(CFArrayGetValueAtIndex(array, index))
            let status = addObjectDelegate(objectPointer(object), element, position.rawValue)
            guard status == 0 else { return status }
        }
    }
    return 0
}

@c(HIObjectCreateFromBundle)
public func createObjectFromBundle(_ bundle: UnsafeRawPointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    // No convention is documented for the entry point a bundle provides,
    // so no bundle's can be found.
    guard bundle != nil, output != nil else { return parameterError }
    return noSymbol
}

// MARK: Identity

@c(HIObjectGetEventTarget)
public func objectEventTarget(_ pointer: OpaquePointer?) -> OpaquePointer? {
    object(pointer).map { targetPointer($0.target) }
}

@c(HIObjectFromEventTarget)
public func objectFromEventTarget(_ target: OpaquePointer?) -> OpaquePointer? {
    dispatchTarget(target).flatMap(Objects.owner).flatMap(objectPointer)
}

@c(HIObjectGetEventHandlerObject)
public func eventHandlerObject(_ call: OpaquePointer?) -> OpaquePointer? {
    // A call reference is only good while its handler runs, on the thread
    // the event was sent on, and during that time the target being sent to
    // is this thread's recipient.
    guard call != nil, let target = EventDispatchTarget.recipient else { return nil }
    return Objects.owner(of: target).flatMap(objectPointer)
}

@c(HIObjectCopyClassID)
public func copyObjectClassID(_ pointer: OpaquePointer?) -> UnsafeMutableRawPointer? {
    object(pointer)?.classIdentifier.flatMap(createString)
}

@c(HIObjectIsOfClass)
public func objectIsOfClass(_ pointer: OpaquePointer?, _ classID: UnsafeRawPointer?) -> UInt8 {
    guard let object = object(pointer), let identifier = string(classID) else { return 0 }
    return object.isOfClass(identifier) ? 1 : 0
}

@c(HIObjectDynamicCast)
public func dynamicCastObject(_ pointer: OpaquePointer?, _ classID: UnsafeRawPointer?) -> UnsafeMutableRawPointer? {
    guard let object = object(pointer), let identifier = string(classID), object.isOfClass(identifier) else { return nil }
    return object.instanceData(for: identifier).flatMap { UnsafeMutableRawPointer(bitPattern: $0) }
}

@c(HIObjectIsArchivingIgnored)
public func objectIsArchivingIgnored(_ pointer: OpaquePointer?) -> UInt8 {
    (object(pointer)?.isArchivingIgnored ?? true) ? 1 : 0
}

@c(HIObjectPrintDebugInfo)
public func printObjectDebugInfo(_ pointer: OpaquePointer?) {
    guard let object = object(pointer) else { return }
    _ = object.target.send(event(HIObjectEvent.printDebugInfo), toAllHandlers: true)
    let target = UInt(bitPattern: Unmanaged.passUnretained(object.target).toOpaque())
    let report = """
        HIObject 0x\(String(object.address, radix: 16))
            class: \(object.classIdentifier ?? "none")
            event target: 0x\(String(target, radix: 16))

        """
    FileHandle.standardOutput.write(Data(report.utf8))
}

// MARK: Delegates

private func position(_ value: UInt32) -> DelegatePosition? { DelegatePosition(rawValue: value) }

@c(HIObjectAddDelegate)
public func addObjectDelegate(_ pointer: OpaquePointer?, _ delegatePointer: OpaquePointer?, _ where: UInt32) -> Int32 {
    guard let owner = object(pointer), let delegate = object(delegatePointer), let position = position(`where`) else {
        return parameterError
    }
    let status = owner.addDelegate(delegate, at: position)
    if status == 0 { retain(delegate.address) }
    return status
}

@c(HIObjectRemoveDelegate)
public func removeObjectDelegate(_ pointer: OpaquePointer?, _ delegatePointer: OpaquePointer?, _ where: UInt32) -> Int32 {
    guard let owner = object(pointer), let delegate = object(delegatePointer) else { return parameterError }
    let place: DelegatePosition?
    if `where` == 0 {
        place = nil
    } else {
        guard let given = position(`where`) else { return parameterError }
        place = given
    }
    let removed = owner.removeDelegate(delegate, at: place)
    guard removed > 0 else { return HIObjectStatus.delegateNotFound }
    for _ in 0..<removed { release(delegate.address) }
    return 0
}

@c(HIObjectCopyDelegates)
public func copyObjectDelegates(_ pointer: OpaquePointer?, _ output: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let object = object(pointer), let output else { return parameterError }
    guard let dictionary = CFDictionaryCreateMutable(nil, 2, [kCFTypeDictionaryKeyCallBacks], [kCFTypeDictionaryValueCallBacks]) else {
        return -108
    }
    for (key, place) in [("HIDelegateBefore", DelegatePosition.before), ("HIDelegateAfter", .after)] {
        let delegates = object.delegates(at: place)
        guard !delegates.isEmpty, let name = createString(key) else { continue }
        var values = delegates.map { UnsafeRawPointer(bitPattern: $0.address) }
        let array = CFArrayCreate(nil, &values, values.count, [kCFTypeArrayCallBacks])
        CFDictionarySetValue(dictionary, name, array.map { Unmanaged.passUnretained($0).toOpaque() })
        Unmanaged<CFTypeRef>.fromOpaque(name).release()
    }
    output.pointee = Unmanaged.passRetained(dictionary).toOpaque()
    return 0
}
#endif
