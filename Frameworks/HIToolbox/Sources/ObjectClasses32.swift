// Classes of Toolbox objects with event handlers for a definition, the way
// before HIObject, in the 32-bit HIToolbox, off Apple platforms. One is
// registered as an HIObject class over kHIViewClassID, since a control is the
// only object here that can be made of one.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import GraphiteControls
import GraphiteEvents
import HIToolboxPrivate
import HIToolboxHeaders

private let parameterError: Int32 = -50
private let memoryFullError: Int32 = -108

/// The control being made of a class, for the view class's handlers.
struct ControlInTheMaking {
    let window: UInt
    let bounds: GraphiteCore.Rect
    let collection: OpaquePointer?

    nonisolated(unsafe) static var current: ControlInTheMaking?
}

/// RegisterToolboxObjectClass: every object of the class has the handler, with
/// the data given. One over no other class is over the Toolbox's own.
@c(RegisterToolboxObjectClass)
public func registerToolboxObjectClass(_ classID: UnsafeRawPointer?, _ base: OpaquePointer?, _ count: UInt,
                                       _ list: UnsafePointer<EventTypeSpec>?, _ procedure: UnsafeRawPointer?,
                                       _ data: UnsafeMutableRawPointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    _ = Views.setUp
    guard let identifier = string(classID), let procedure, count > 0, let matching = types(count, list) else { return parameterError }
    var baseIdentifier = "com.apple.hiview"
    if let base {
        guard let found = HIObjectClassRegistry.shared.record(at: UInt(bitPattern: UnsafeRawPointer(base))) else { return parameterError }
        baseIdentifier = found.identifier
    }
    let specs = Array(UnsafeBufferPointer(start: list, count: Int(count)))
    // The handler isn't asked to construct anything: HIObject came later.
    let handler = HIObjectClassHandler(types: matching.union([HIObjectEvent.construct, HIObjectEvent.destruct]),
                                       constructData: UInt(bitPattern: data), construct: { _ in 0 }, call: { event, userData in
        callEventHandler(procedure, event, UnsafeMutableRawPointer(bitPattern: userData))
    }, install: { target, userData in
        _ = specs.withUnsafeBufferPointer {
            installEventHandler(targetPointer(target), procedure, UInt($0.count), $0.baseAddress, UnsafeMutableRawPointer(bitPattern: userData), nil)
        }
    })
    switch HIObjectClassRegistry.shared.register(identifier, base: baseIdentifier, options: 0, handler: handler) {
    case .success(let record):
        output?.pointee = OpaquePointer(Unmanaged.passUnretained(record).toOpaque())
        return 0
    case .failure(let failure):
        return failure.status
    }
}

@c(UnregisterToolboxObjectClass)
public func unregisterToolboxObjectClass(_ reference: OpaquePointer?) -> Int32 { unregisterObjectClass(reference) }

/// CreateCustomControl for a class: its handlers are told to initialize the
/// control with the collection.
func makeControl(ofClass address: UInt, in window: UInt, bounds: GraphiteCore.Rect,
                 collection: OpaquePointer?) -> Result<ControlModel, ToolboxStatus> {
    guard let type = HIObjectClassRegistry.shared.record(at: address), type.type.isKind(of: "com.apple.hiview") else {
        return .failure(ToolboxStatus(parameterError))
    }
    let outer = ControlInTheMaking.current
    ControlInTheMaking.current = ControlInTheMaking(window: window, bounds: bounds, collection: collection)
    defer { ControlInTheMaking.current = outer }
    let identifier = makeCFString(type.identifier)
    var object: OpaquePointer?
    let status = withExtendedLifetime(identifier) {
        createObject(UnsafeRawPointer(Unmanaged.passUnretained(identifier).toOpaque()), nil, &object)
    }
    guard status == 0 else { return .failure(ToolboxStatus(status)) }
    guard let made = controlModel(object) else { return .failure(ToolboxStatus(memoryFullError)) }
    return .success(made)
}
#endif
