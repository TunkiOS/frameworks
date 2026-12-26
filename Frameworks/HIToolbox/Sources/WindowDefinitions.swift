// A program's own window definitions in the 32-bit HIToolbox, off Apple
// platforms: CreateCustomWindow's function, which the Window Manager sends
// messages to, over HIToolboxPrivate's CustomWindowDefinition. The
// function answers with QuickDraw regions, which come back as Graphite's.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import Graphite2D
import GraphiteWindows
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50
private let unimplementedError: Int32 = -4

/// A window definition function: the variation code, the window, the
/// message and its parameter.
typealias WindowDefinitionProc = @convention(c) (Int16, OpaquePointer?, Int16, Int) -> Int

private enum Message {
    static let draw: Int16 = 0
    static let hitTest: Int16 = 1
    static let calculateShape: Int16 = 2
    static let initialize: Int16 = 3
    static let cleanUp: Int16 = 4
    static let getFeatures: Int16 = 7
    static let getRegion: Int16 = 8
}

/// The function each custom window's definition calls, and the variation
/// code it is given, by the window's address.
private nonisolated(unsafe) var procedures: [UInt: (call: WindowDefinitionProc, variation: Int16)] = [:]

/// RegisterWindowDefinition's functions.
private nonisolated(unsafe) var registered = WindowDefinitionRegistry()

private func send(_ window: Window, _ message: Int16, _ parameter: Int) -> Int? {
    guard let model = WindowList.shared.model(of: window), let procedure = procedures[model.address] else { return nil }
    return procedure.call(procedure.variation, windowPointer(model), message, parameter)
}

private func messages() -> CustomWindowDefinition.Messages {
    CustomWindowDefinition.Messages(
        features: { window in
            // kWindowMsgGetFeatures answers 1 when it filled the features in.
            var features: UInt32 = 0
            let handled = withUnsafeMutablePointer(to: &features) { send(window, Message.getFeatures, Int(bitPattern: $0)) }
            return handled == 1 ? WindowFeatures(rawValue: features) : nil
        },
        region: { window, code in
            // kWindowMsgGetRegion answers noErr when it set the region.
            guard let handle = NewRgn() else { return nil }
            defer { DisposeRgn(handle) }
            var record = GetWindowRegionRec(winRgn: handle, regionCode: code.rawValue)
            let status = withUnsafeMutablePointer(to: &record) { send(window, Message.getRegion, Int(bitPattern: $0)) }
            return status == 0 ? region(of: handle) : nil
        },
        hitTest: { window, point in
            // The point goes as a long: v in the high word, h in the low.
            let packed = Int(Int32(bitPattern: UInt32(UInt16(bitPattern: point.v)) << 16 | UInt32(UInt16(bitPattern: point.h))))
            return send(window, Message.hitTest, packed).flatMap { WindowDefPart(rawValue: Int16(truncatingIfNeeded: $0)) }
        })
}

/// The window's shape learnt again from its definition, its content kept
/// where it is.
private func reshape(_ model: WindowModel, _ definition: CustomWindowDefinition) {
    let content = model.window.uncollapsedContentBounds
    _ = send(model.window, Message.calculateShape, 0)
    definition.reshape(model.window)
    try? model.window.setBounds(content, region: .content)
}

/// Sends a custom window's definition kWindowMsgCleanUp as the window goes.
func cleanUpCustomDefinition(of model: WindowModel) {
    guard let procedure = procedures.removeValue(forKey: model.address) else { return }
    _ = procedure.call(procedure.variation, OpaquePointer(bitPattern: model.address), Message.cleanUp, 0)
    (model.window.definition as? CustomWindowDefinition)?.forget(model.window)
}

/// A window with a definition function, told to initialize itself and then
/// asked for its shape.
private func make(_ address: UInt, variation: Int16, windowClass: GraphiteWindows.WindowClass,
                  attributes: GraphiteWindows.WindowAttributes, content: GraphiteCore.Rect,
                  title: PascalString = PascalString()) -> WindowModel? {
    let definition = CustomWindowDefinition(messages: messages())
    guard let function = UnsafeRawPointer(bitPattern: address),
          case .success(let model) = Windows.make(windowClass: windowClass, attributes: attributes, content: content,
                                                  title: title, definition: definition) else { return nil }
    procedures[model.address] = (unsafeBitCast(function, to: WindowDefinitionProc.self), variation)
    _ = send(model.window, Message.initialize, 0)
    reshape(model, definition)
    return model
}

/// NewCWindow for a procID with a registered definition: a document window,
/// with a close box if it is to have one.
func makeRegisteredWindow(procID: Int16, content: GraphiteCore.Rect, title: PascalString, goAway: Bool) -> WindowModel? {
    guard let found = registered.definition(procID: procID) else { return nil }
    return make(found.procedure, variation: found.variation, windowClass: .document, attributes: goAway ? .closeBox : [],
                content: content, title: title)
}

/// RegisterWindowDefinition: the function NewCWindow, NewWindow and the
/// 'WIND' calls use for a procID with this resource ID that isn't a
/// standard one. NULL forgets it.
@c(RegisterWindowDefinition)
public func registerWindowDefinition(_ id: Int16, _ specification: UnsafeRawPointer?) -> Int32 {
    guard let specification else {
        registered.register(id, procedure: 0)
        return noError
    }
    switch specification.loadUnaligned(as: UInt32.self) {
    case 0:
        let address = specification.loadUnaligned(fromByteOffset: 4, as: UInt.self)
        guard address != 0 else { return parameterError }
        registered.register(id, procedure: address)
        return noError
    case 1:
        return unimplementedError
    default:
        return parameterError
    }
}

/// CreateCustomWindow: a window of a class whose frame a WindowDefSpec
/// gives, a function (kWindowDefProcPtr) or a classic procID
/// (kWindowDefProcID). Object classes and views are not supported yet.
@c(CreateCustomWindow)
public func createCustomWindow(_ specification: UnsafeRawPointer?, _ windowClass: UInt32, _ attributes: UInt32,
                               _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                               _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let specification, let bounds, let output else { return parameterError }
    output.pointee = nil
    guard let kind = GraphiteWindows.WindowClass(rawValue: windowClass) else { return WindowStatus.parameter }
    let content = GraphiteCore.Rect(top: bounds.pointee.top, left: bounds.pointee.left,
                                    bottom: bounds.pointee.bottom, right: bounds.pointee.right)
    let attributes = GraphiteWindows.WindowAttributes(rawValue: attributes)
    // WindowDefSpec: the type, then a union of a function, a class, a
    // procID and a view.
    switch specification.load(as: UInt32.self) {
    case 0:
        let address = specification.load(fromByteOffset: 4, as: UInt.self)
        guard address != 0 else { return parameterError }
        guard let model = make(address, variation: 0, windowClass: kind, attributes: attributes, content: content) else { return parameterError }
        output.pointee = windowPointer(model)
        return noError
    case 2:
        let procID = specification.load(fromByteOffset: 4, as: Int16.self)
        guard ClassicWindowDefinition(procID: procID) != nil,
              case .success(let model) = Windows.make(windowClass: kind, attributes: attributes, content: content,
                                                      procID: procID) else { return parameterError }
        output.pointee = windowPointer(model)
        return noError
    case 1, 3:
        return unimplementedError
    default:
        return parameterError
    }
}

/// ReshapeCustomWindow: the definition is asked for the window's shape
/// again. The standard definitions' windows need nothing.
@c(ReshapeCustomWindow)
public func reshapeCustomWindow(_ window: OpaquePointer?) -> Int32 {
    guard let model = windowModel(window) else { return WindowStatus.invalidWindow }
    if let definition = model.window.definition as? CustomWindowDefinition { reshape(model, definition) }
    return noError
}

/// A UPP is the function itself.
@c(NewWindowDefUPP)
public func newWindowDefUPP(_ procedure: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { procedure }

@c(DisposeWindowDefUPP)
public func disposeWindowDefUPP(_ procedure: UnsafeMutableRawPointer?) {}

@c(InvokeWindowDefUPP)
public func invokeWindowDefUPP(_ variation: Int16, _ window: OpaquePointer?, _ message: Int16, _ parameter: Int,
                               _ procedure: UnsafeMutableRawPointer?) -> Int {
    guard let procedure else { return 0 }
    return unsafeBitCast(procedure, to: WindowDefinitionProc.self)(variation, window, message, parameter)
}
#endif
