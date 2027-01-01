// The Drag Manager for the 32-bit HIToolbox off Apple platforms. A drag's
// items, flavors and state are GraphiteEvents' Drag, and its tracking
// messages come from DragTracker. Drags stay inside the application: a
// drop lands on one of its own windows or nowhere. No outline or image
// follows the mouse, and drag highlighting isn't drawn.

#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteCore
import GraphiteEvents
import GraphiteScrap
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int16 = 0
private let parameterError: Int16 = -50
/// userCanceledErr.
private let userCanceled: Int16 = -128
/// badDragRefErr.
private let badDrag: Int16 = -1850
/// cantGetFlavorErr.
private let cannotGetFlavor: Int16 = -1854
/// duplicateHandlerErr.
private let duplicateHandler: Int16 = -1855
/// handlerNotFoundErr.
private let handlerNotFound: Int16 = -1856
/// dragNotAcceptedErr.
private let notAccepted: Int16 = -1857

private func point(_ point: HIToolboxHeaders.Point) -> GraphiteCore.Point {
    GraphiteCore.Point(v: point.v, h: point.h)
}

private func point(_ point: GraphiteCore.Point) -> HIToolboxHeaders.Point {
    HIToolboxHeaders.Point(v: point.v, h: point.h)
}

/// A drag and the callbacks the application gave it.
private final class DragState {
    var model = Drag()
    var send: DragSendDataUPP?
    var sendRefCon: UnsafeMutableRawPointer?
    var input: DragInputUPP?
    var inputRefCon: UnsafeMutableRawPointer?
    var drawing: DragDrawingUPP?
    var drawingRefCon: UnsafeMutableRawPointer?
    var isHilited = false
    /// Where the receiver said the drop landed.
    var standardLocation = UInt32(kDragStandardDropLocationUnknown)
    /// The drag's own copy of the descriptor the receiver gave for where the drop landed; a null one until then.
    var location = AEDesc(descriptorType: nullType, dataHandle: nil)
    /// The pasteboard the drag holds a reference to: the one it was made with, or its own, made when first asked for.
    var pasteboard: OpaquePointer?
    /// What keeps the pasteboard's items and the drag's the same.
    var mirror: PasteboardMirror?
}

// HIServices' and Core Foundation's.
@_silgen_name("PasteboardCreate")
private func createPasteboard(_ name: UnsafeRawPointer?, _ output: UnsafeMutablePointer<OpaquePointer?>) -> Int32
@_silgen_name("PasteboardGetTypeID")
private func pasteboardType() -> UInt
@_silgen_name("PasteboardCopyName")
private func copyName(_ pasteboard: OpaquePointer, _ output: UnsafeMutablePointer<UnsafeRawPointer?>) -> Int32
@_silgen_name("CFGetTypeID")
private func type(of object: OpaquePointer) -> UInt
@_silgen_name("CFRetain")
private func retain(_ object: OpaquePointer) -> OpaquePointer
@_silgen_name("CFRelease")
private func release(_ object: OpaquePointer)

/// typeNull.
private let nullType: UInt32 = 0x6E75_6C6C

/// A tracking or receive handler, for one window or (window 0) for all.
private struct Handler<Procedure> {
    var identifier: Int
    var procedure: Procedure
    var window: UInt
    var refCon: UnsafeMutableRawPointer?
}

nonisolated(unsafe) private var drags: [UInt: DragState] = [:]
nonisolated(unsafe) private var nextDrag: UInt = 0x2000
nonisolated(unsafe) private var nextHandler = 0
nonisolated(unsafe) private var trackingHandlers: [Handler<DragTrackingHandlerUPP>] = []
nonisolated(unsafe) private var receiveHandlers: [Handler<DragReceiveHandlerUPP>] = []

private func state(_ drag: DragRef?) -> DragState? { drags[UInt(bitPattern: drag)] }

/// Runs work on a drag's model, giving the Drag Manager result.
private func with(_ drag: DragRef?, _ work: (DragState) throws(DragError) -> Void) -> Int16 {
    guard let found = state(drag) else { return badDrag }
    do throws(DragError) {
        try work(found)
        return noError
    } catch {
        return error.code
    }
}

private func same<P>(_ first: P, _ second: P) -> Bool {
    unsafeBitCast(first, to: UInt.self) == unsafeBitCast(second, to: UInt.self)
}

/// The handlers that cover a window: its own, then the application's.
private func covering<P>(_ handlers: [Handler<P>], _ window: UInt) -> [Handler<P>] {
    handlers.filter { $0.window == window } + handlers.filter { $0.window == 0 }
}

// MARK: Drags

/// NewDrag: an empty drag.
@c(NewDrag)
public func newDrag(_ output: UnsafeMutablePointer<DragRef?>?) -> Int16 {
    guard let output else { return parameterError }
    nextDrag += 0x10
    drags[nextDrag] = DragState()
    output.pointee = DragRef(bitPattern: nextDrag)
    return noError
}

/// DisposeDrag: the drag and its flavor data are gone.
@c(DisposeDrag)
public func disposeDrag(_ drag: DragRef?) -> Int16 {
    guard let found = drags.removeValue(forKey: UInt(bitPattern: drag)) else { return badDrag }
    _ = AEDisposeDesc(&found.location)
    found.mirror?.unlink()
    if let pasteboard = found.pasteboard { release(pasteboard) }
    return noError
}

/// kPasteboardFlavorPromised and flavorDataPromised, which the models set themselves.
private let promisedFlag: UInt32 = 1 << 9

/// Makes a drag's items and its pasteboard's the same from now on: what the pasteboard has already the drag gets,
/// then what the drag has the pasteboard gets, and after that what either is given. A pasteboard that is joined to
/// something already, as the clipboard is to the scrap, is only held.
private func join(_ found: DragState, _ drag: DragRef?, to pasteboard: OpaquePointer) {
    var name: UnsafeRawPointer?
    guard found.mirror == nil, copyName(pasteboard, &name) == 0, let name else { return }
    defer { release(OpaquePointer(name)) }
    guard let text = swiftString(name) else { return }
    // What the drag had before the pasteboard's items came.
    var own: [(item: UInt, type: UInt32, bytes: [UInt8]?, flags: UInt32)] = []
    for index in 1 ..< found.model.itemCount + 1 {
        guard let item = try? found.model.itemReference(at: index), let count = try? found.model.flavorCount(item: item) else { continue }
        for place in 1 ..< count + 1 {
            guard let type = try? found.model.flavorType(item: item, at: place), let flags = try? found.model.flavorFlags(item: item, type: type),
                  let waiting = try? found.model.isAwaitingData(item: item, type: type) else { continue }
            let bytes = waiting ? nil : try? found.model.flavorData(item: item, type: type, offset: 0, count: .max)
            own.append((item, type.rawValue, bytes, flags.rawValue & ~promisedFlag))
        }
    }
    found.mirror = PasteboardMirror(pasteboard: text, put: { [unowned found] item, type, bytes, flags in
        let code = FourCharCode(rawValue: type)
        if (try? found.model.flavorFlags(item: item, type: code)) == nil {
            try? found.model.addFlavor(item: item, type: code, data: bytes, flags: DragFlavorFlags(rawValue: flags & ~promisedFlag))
        } else if let bytes, (try? found.model.isAwaitingData(item: item, type: code)) == true {
            try? found.model.setFlavorData(item: item, type: code, bytes: bytes, offset: 0)
        }
    }, clear: { [unowned found] in
        found.model.removeItems()
    }, keep: { [unowned found] item, type in
        // The sender's procedure gives the data with SetDragItemFlavorData.
        guard let send = found.send, send(type, found.sendRefCon, DragItemRef(bitPattern: item), drag) == noError,
              (try? found.model.isAwaitingData(item: item, type: FourCharCode(rawValue: type))) == false else { return nil }
        return try? found.model.flavorData(item: item, type: FourCharCode(rawValue: type), offset: 0, count: .max)
    })
    for flavor in own { found.mirror?.put(item: flavor.item, type: flavor.type, bytes: flavor.bytes, flags: flavor.flags) }
}

// MARK: Where the drop landed

/// NewDragWithPasteboard: an empty drag that holds the sender's pasteboard, kept until the drag is disposed of.
@c(NewDragWithPasteboard)
public func newDragWithPasteboard(_ pasteboard: OpaquePointer?, _ output: UnsafeMutablePointer<DragRef?>?) -> Int32 {
    guard let output else { return Int32(parameterError) }
    output.pointee = nil
    guard let pasteboard, type(of: pasteboard) == pasteboardType() else { return Int32(parameterError) }
    let result = newDrag(output)
    guard result == noError, let made = state(output.pointee) else { return Int32(result) }
    made.pasteboard = retain(pasteboard)
    join(made, output.pointee, to: pasteboard)
    return 0
}

/// GetDragPasteboard: the pasteboard the drag holds, which stays the drag's. A drag made without one gets a
/// pasteboard of its own, of a unique name, the first time.
@c(GetDragPasteboard)
public func getDragPasteboard(_ drag: DragRef?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output else { return Int32(parameterError) }
    output.pointee = nil
    guard let found = state(drag) else { return Int32(badDrag) }
    if found.pasteboard == nil {
        var made: OpaquePointer?
        let result = createPasteboard(nil, &made)
        guard result == 0 else { return result }
        found.pasteboard = made
        if let made { join(found, drag, to: made) }
    }
    output.pointee = found.pasteboard
    return 0
}

/// SetDropLocation: the drag keeps a copy of the descriptor, in place of the one it had.
@c(SetDropLocation)
public func setDropLocation(_ drag: DragRef?, _ location: UnsafePointer<AEDesc>?) -> Int16 {
    guard let found = state(drag) else { return badDrag }
    guard let location else { return parameterError }
    var copy = AEDesc(descriptorType: nullType, dataHandle: nil)
    let result = AEDuplicateDesc(location, &copy)
    guard result == noError else { return result }
    _ = AEDisposeDesc(&found.location)
    found.location = copy
    return noError
}

/// GetDropLocation: a copy of the descriptor the receiver set, for the caller to dispose of; a null
/// descriptor when none was set.
@c(GetDropLocation)
public func getDropLocation(_ drag: DragRef?, _ output: UnsafeMutablePointer<AEDesc>?) -> Int16 {
    guard let found = state(drag) else { return badDrag }
    guard let output else { return parameterError }
    output.pointee = AEDesc(descriptorType: nullType, dataHandle: nil)
    guard found.location.dataHandle != nil else { return noError }
    return AEDuplicateDesc(&found.location, output)
}

@c(SetStandardDropLocation)
public func setStandardDropLocation(_ drag: DragRef?, _ location: UInt32) -> Int32 {
    guard let found = state(drag) else { return Int32(badDrag) }
    found.standardLocation = location
    return 0
}

/// GetStandardDropLocation: kDragStandardDropLocationUnknown until it is set.
@c(GetStandardDropLocation)
public func getStandardDropLocation(_ drag: DragRef?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let found = state(drag) else { return Int32(badDrag) }
    guard let output else { return Int32(parameterError) }
    output.pointee = found.standardLocation
    return 0
}

// MARK: Zooming outlines

/// ZoomRects: like a drag's outline, the rectangles on the way aren't drawn.
@c(ZoomRects)
public func zoomRects(_ from: UnsafePointer<HIToolboxHeaders.Rect>?, _ to: UnsafePointer<HIToolboxHeaders.Rect>?,
                      _ steps: Int16, _ acceleration: Int16) -> Int16 {
    from == nil || to == nil ? parameterError : noError
}

@c(ZoomRegion)
public func zoomRegion(_ region: RgnHandle?, _ distance: HIToolboxHeaders.Point, _ steps: Int16, _ acceleration: Int16) -> Int16 {
    region == nil ? parameterError : noError
}

// MARK: Items and flavors

/// AddDragItemFlavor: adds a flavor to an item, making the item if this
/// is its first; a null data pointer promises the data.
@c(AddDragItemFlavor)
public func addDragItemFlavor(_ drag: DragRef?, _ item: DragItemRef?, _ type: UInt32, _ data: UnsafeRawPointer?,
                              _ size: Int, _ flags: UInt32) -> Int16 {
    guard data == nil || size >= 0 else { return parameterError }
    let bytes = data.map { [UInt8](UnsafeRawBufferPointer(start: $0, count: size)) }
    return with(drag) { found throws(DragError) in
        try found.model.addFlavor(item: UInt(bitPattern: item), type: FourCharCode(rawValue: type), data: bytes,
                                  flags: DragFlavorFlags(rawValue: flags))
        found.mirror?.put(item: UInt(bitPattern: item), type: type, bytes: bytes, flags: flags & ~promisedFlag)
    }
}

/// SetDragItemFlavorData: puts bytes into a flavor's data at an offset.
@c(SetDragItemFlavorData)
public func setDragItemFlavorData(_ drag: DragRef?, _ item: DragItemRef?, _ type: UInt32, _ data: UnsafeRawPointer?,
                                  _ size: Int, _ offset: UInt32) -> Int16 {
    guard let data, size >= 0 else { return parameterError }
    let bytes = [UInt8](UnsafeRawBufferPointer(start: data, count: size))
    return with(drag) { found throws(DragError) in
        try found.model.setFlavorData(item: UInt(bitPattern: item), type: FourCharCode(rawValue: type), bytes: bytes, offset: Int(offset))
        // The pasteboard gets the data as it stands, each time more of it is given.
        let whole = try found.model.flavorData(item: UInt(bitPattern: item), type: FourCharCode(rawValue: type), offset: 0, count: .max)
        found.mirror?.put(item: UInt(bitPattern: item), type: type, bytes: whole, flags: 0)
    }
}

/// CountDragItems: the number of items.
@c(CountDragItems)
public func countDragItems(_ drag: DragRef?, _ count: UnsafeMutablePointer<UInt16>?) -> Int16 {
    guard let count else { return parameterError }
    return with(drag) { found throws(DragError) in count.pointee = UInt16(truncatingIfNeeded: found.model.itemCount) }
}

/// GetDragItemReferenceNumber: the reference number of the item at an
/// index from 1.
@c(GetDragItemReferenceNumber)
public func getDragItemReferenceNumber(_ drag: DragRef?, _ index: UInt16, _ item: UnsafeMutablePointer<DragItemRef?>?) -> Int16 {
    guard let item else { return parameterError }
    return with(drag) { found throws(DragError) in
        item.pointee = DragItemRef(bitPattern: try found.model.itemReference(at: Int(index)))
    }
}

/// CountDragItemFlavors: the number of flavors of an item.
@c(CountDragItemFlavors)
public func countDragItemFlavors(_ drag: DragRef?, _ item: DragItemRef?, _ count: UnsafeMutablePointer<UInt16>?) -> Int16 {
    guard let count else { return parameterError }
    return with(drag) { found throws(DragError) in
        count.pointee = UInt16(truncatingIfNeeded: try found.model.flavorCount(item: UInt(bitPattern: item)))
    }
}

/// GetFlavorType: the type of an item's flavor at an index from 1.
@c(GetFlavorType)
public func getFlavorType(_ drag: DragRef?, _ item: DragItemRef?, _ index: UInt16, _ type: UnsafeMutablePointer<UInt32>?) -> Int16 {
    guard let type else { return parameterError }
    return with(drag) { found throws(DragError) in
        type.pointee = try found.model.flavorType(item: UInt(bitPattern: item), at: Int(index)).rawValue
    }
}

/// GetFlavorFlags: the flags of a flavor.
@c(GetFlavorFlags)
public func getFlavorFlags(_ drag: DragRef?, _ item: DragItemRef?, _ type: UInt32, _ flags: UnsafeMutablePointer<UInt32>?) -> Int16 {
    guard let flags else { return parameterError }
    return with(drag) { found throws(DragError) in
        flags.pointee = try found.model.flavorFlags(item: UInt(bitPattern: item), type: FourCharCode(rawValue: type)).rawValue
    }
}

/// Asks the drag's send data procedure for a promised flavor's data, if
/// it hasn't been supplied yet.
private func fulfil(_ found: DragState, _ drag: DragRef?, _ item: DragItemRef?, _ type: UInt32) throws(DragError) {
    guard try found.model.isAwaitingData(item: UInt(bitPattern: item), type: FourCharCode(rawValue: type)) else { return }
    // A flavor the pasteboard's owner promised is its keeper's to give.
    if let bytes = found.mirror?.keep(item: UInt(bitPattern: item), type: type) {
        try found.model.setFlavorData(item: UInt(bitPattern: item), type: FourCharCode(rawValue: type), bytes: bytes, offset: 0)
        return
    }
    guard let send = found.send, send(type, found.sendRefCon, item, drag) == noError else { throw .cannotGetFlavor }
}

/// GetFlavorDataSize: the size of a flavor's data, asking for promised
/// data first.
@c(GetFlavorDataSize)
public func getFlavorDataSize(_ drag: DragRef?, _ item: DragItemRef?, _ type: UInt32, _ size: UnsafeMutablePointer<Int>?) -> Int16 {
    guard let size else { return parameterError }
    return with(drag) { found throws(DragError) in
        try fulfil(found, drag, item, type)
        size.pointee = try found.model.flavorDataSize(item: UInt(bitPattern: item), type: FourCharCode(rawValue: type))
    }
}

/// GetFlavorData: copies up to the given number of bytes of a flavor's
/// data from an offset, and reports how many were copied.
@c(GetFlavorData)
public func getFlavorData(_ drag: DragRef?, _ item: DragItemRef?, _ type: UInt32, _ buffer: UnsafeMutableRawPointer?,
                          _ size: UnsafeMutablePointer<Int>?, _ offset: UInt32) -> Int16 {
    guard let buffer, let size, size.pointee >= 0 else { return parameterError }
    return with(drag) { found throws(DragError) in
        try fulfil(found, drag, item, type)
        let bytes = try found.model.flavorData(item: UInt(bitPattern: item), type: FourCharCode(rawValue: type),
                                               offset: Int(offset), count: size.pointee)
        bytes.withUnsafeBytes { source in
            if let base = source.baseAddress { buffer.copyMemory(from: base, byteCount: source.count) }
        }
        size.pointee = bytes.count
    }
}

/// GetDragItemBounds: where an item is now, in global coordinates.
@c(GetDragItemBounds)
public func getDragItemBounds(_ drag: DragRef?, _ item: DragItemRef?, _ bounds: UnsafeMutablePointer<HIToolboxHeaders.Rect>?) -> Int16 {
    guard let bounds else { return parameterError }
    return with(drag) { found throws(DragError) in
        let at = try found.model.bounds(item: UInt(bitPattern: item))
        bounds.pointee = HIToolboxHeaders.Rect(top: at.top, left: at.left, bottom: at.bottom, right: at.right)
    }
}

/// SetDragItemBounds: where an item is when the drag starts.
@c(SetDragItemBounds)
public func setDragItemBounds(_ drag: DragRef?, _ item: DragItemRef?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?) -> Int16 {
    guard let bounds else { return parameterError }
    let at = GraphiteCore.Rect(top: bounds.pointee.top, left: bounds.pointee.left,
                               bottom: bounds.pointee.bottom, right: bounds.pointee.right)
    return with(drag) { found throws(DragError) in try found.model.setBounds(at, item: UInt(bitPattern: item)) }
}

// MARK: The state of a drag

/// GetDragAttributes: where the drag is relative to where it started.
@c(GetDragAttributes)
public func getDragAttributes(_ drag: DragRef?, _ flags: UnsafeMutablePointer<UInt32>?) -> Int16 {
    guard let flags else { return parameterError }
    return with(drag) { found throws(DragError) in flags.pointee = found.model.attributes.rawValue }
}

/// GetDragMouse: the mouse and the pinned mouse, in global coordinates.
@c(GetDragMouse)
public func getDragMouse(_ drag: DragRef?, _ mouse: UnsafeMutablePointer<HIToolboxHeaders.Point>?,
                         _ pinned: UnsafeMutablePointer<HIToolboxHeaders.Point>?) -> Int16 {
    with(drag) { found throws(DragError) in
        mouse?.pointee = point(found.model.mouse)
        pinned?.pointee = point(found.model.pinnedMouse)
    }
}

/// SetDragMouse: constrains where the dragged items are.
@c(SetDragMouse)
public func setDragMouse(_ drag: DragRef?, _ pinned: HIToolboxHeaders.Point) -> Int16 {
    with(drag) { found throws(DragError) in found.model.pinnedMouse = point(pinned) }
}

/// GetDragOrigin: where the mouse went down.
@c(GetDragOrigin)
public func getDragOrigin(_ drag: DragRef?, _ origin: UnsafeMutablePointer<HIToolboxHeaders.Point>?) -> Int16 {
    guard let origin else { return parameterError }
    return with(drag) { found throws(DragError) in origin.pointee = point(found.model.origin) }
}

/// GetDragModifiers: the modifier keys now, at mouse down and at mouse up.
@c(GetDragModifiers)
public func getDragModifiers(_ drag: DragRef?, _ now: UnsafeMutablePointer<Int16>?, _ down: UnsafeMutablePointer<Int16>?,
                             _ up: UnsafeMutablePointer<Int16>?) -> Int16 {
    with(drag) { found throws(DragError) in
        now?.pointee = found.model.modifiers
        down?.pointee = found.model.mouseDownModifiers
        up?.pointee = found.model.mouseUpModifiers
    }
}

/// GetDragAllowableActions: what a receiver in this application may do.
@c(GetDragAllowableActions)
public func getDragAllowableActions(_ drag: DragRef?, _ actions: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let actions else { return Int32(parameterError) }
    return Int32(with(drag) { found throws(DragError) in actions.pointee = found.model.localActions })
}

/// SetDragAllowableActions: what local or remote receivers may do.
@c(SetDragAllowableActions)
public func setDragAllowableActions(_ drag: DragRef?, _ actions: UInt32, _ isLocal: UInt8) -> Int32 {
    Int32(with(drag) { found throws(DragError) in
        if isLocal != 0 { found.model.localActions = actions } else { found.model.remoteActions = actions }
    })
}

/// GetDragDropAction: what the receiver did.
@c(GetDragDropAction)
public func getDragDropAction(_ drag: DragRef?, _ action: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let action else { return Int32(parameterError) }
    return Int32(with(drag) { found throws(DragError) in action.pointee = found.model.dropAction })
}

/// SetDragDropAction: a receiver says what it did.
@c(SetDragDropAction)
public func setDragDropAction(_ drag: DragRef?, _ action: UInt32) -> Int32 {
    Int32(with(drag) { found throws(DragError) in found.model.dropAction = action })
}

/// ChangeDragBehaviors: sets some behaviors and clears others.
@c(ChangeDragBehaviors)
public func changeDragBehaviors(_ drag: DragRef?, _ set: UInt32, _ clear: UInt32) -> Int16 {
    with(drag) { found throws(DragError) in found.model.behaviors = (found.model.behaviors | set) & ~clear }
}

// MARK: Callbacks

/// SetDragSendProc: the procedure that supplies promised data.
@c(SetDragSendProc)
public func setDragSendProc(_ drag: DragRef?, _ procedure: DragSendDataUPP?, _ refCon: UnsafeMutableRawPointer?) -> Int16 {
    with(drag) { found throws(DragError) in
        found.send = procedure
        found.sendRefCon = refCon
    }
}

/// SetDragInputProc: the procedure that can change the mouse and
/// modifiers a drag sees.
@c(SetDragInputProc)
public func setDragInputProc(_ drag: DragRef?, _ procedure: DragInputUPP?, _ refCon: UnsafeMutableRawPointer?) -> Int16 {
    with(drag) { found throws(DragError) in
        found.input = procedure
        found.inputRefCon = refCon
    }
}

/// SetDragDrawingProc: kept, and never called, nothing being drawn.
@c(SetDragDrawingProc)
public func setDragDrawingProc(_ drag: DragRef?, _ procedure: DragDrawingUPP?, _ refCon: UnsafeMutableRawPointer?) -> Int16 {
    with(drag) { found throws(DragError) in
        found.drawing = procedure
        found.drawingRefCon = refCon
    }
}

/// SetDragImage: accepted; no image follows the mouse.
@c(SetDragImage)
public func setDragImage(_ drag: DragRef?, _ image: PixMapHandle?, _ region: RgnHandle?, _ offset: HIToolboxHeaders.Point,
                         _ flags: UInt32) -> Int16 {
    with(drag) { _ throws(DragError) in }
}

/// SetDragImageWithCGImage: accepted; no image follows the mouse.
@c(SetDragImageWithCGImage)
public func setDragImageWithCGImage(_ drag: DragRef?, _ image: OpaquePointer?, _ offset: UnsafePointer<HIPoint>?,
                                    _ flags: UInt32) -> Int32 {
    Int32(with(drag) { _ throws(DragError) in })
}

// MARK: Handlers

private func install<P>(_ procedure: P?, _ window: WindowRef?, _ refCon: UnsafeMutableRawPointer?,
                        in handlers: inout [Handler<P>]) -> Int16 {
    guard let procedure else { return parameterError }
    let key = UInt(bitPattern: window)
    guard !handlers.contains(where: { $0.window == key && same($0.procedure, procedure) }) else { return duplicateHandler }
    nextHandler += 1
    handlers.append(Handler(identifier: nextHandler, procedure: procedure, window: key, refCon: refCon))
    return noError
}

private func remove<P>(_ procedure: P?, _ window: WindowRef?, from handlers: inout [Handler<P>]) -> Int16 {
    guard let procedure else { return parameterError }
    let key = UInt(bitPattern: window)
    guard let index = handlers.firstIndex(where: { $0.window == key && same($0.procedure, procedure) }) else { return handlerNotFound }
    handlers.remove(at: index)
    return noError
}

/// InstallTrackingHandler: a handler told as drags move over a window, or
/// over any window for a null one.
@c(InstallTrackingHandler)
public func installTrackingHandler(_ procedure: DragTrackingHandlerUPP?, _ window: WindowRef?, _ refCon: UnsafeMutableRawPointer?) -> Int16 {
    install(procedure, window, refCon, in: &trackingHandlers)
}

/// InstallReceiveHandler: a handler that takes drops on a window, or on
/// any window for a null one.
@c(InstallReceiveHandler)
public func installReceiveHandler(_ procedure: DragReceiveHandlerUPP?, _ window: WindowRef?, _ refCon: UnsafeMutableRawPointer?) -> Int16 {
    install(procedure, window, refCon, in: &receiveHandlers)
}

/// RemoveTrackingHandler: removes a handler installed for the same window.
@c(RemoveTrackingHandler)
public func removeTrackingHandler(_ procedure: DragTrackingHandlerUPP?, _ window: WindowRef?) -> Int16 {
    remove(procedure, window, from: &trackingHandlers)
}

/// RemoveReceiveHandler: removes a handler installed for the same window.
@c(RemoveReceiveHandler)
public func removeReceiveHandler(_ procedure: DragReceiveHandlerUPP?, _ window: WindowRef?) -> Int16 {
    remove(procedure, window, from: &receiveHandlers)
}

// MARK: Dragging

/// The window of this application under a global point.
private func window(at location: GraphiteCore.Point) -> UInt {
    var found: OpaquePointer?
    _ = findWindow(point(location), &found)
    return UInt(bitPattern: found)
}

/// TrackDrag: follows the mouse until the button comes up, telling the
/// tracking handlers of the window under it, then gives the drop to the
/// receive handlers of that window. A drop no handler takes is
/// dragNotAcceptedErr, and one a handler refuses userCanceledErr.
@c(TrackDrag)
public func trackDrag(_ drag: DragRef?, _ event: UnsafePointer<EventRecord>?, _ region: RgnHandle?) -> Int16 {
    guard let found = state(drag) else { return badDrag }
    guard let event else { return parameterError }
    let start = point(event.pointee.where)
    let sender = window(at: start)
    var tracker = DragTracker<UInt, Int>()
    var isUp = false

    func step(to location: GraphiteCore.Point) {
        guard !isUp else { return }
        var mouse = point(location)
        var modifiers = Int16(truncatingIfNeeded: Hardware.modifiers)
        if let input = found.input, input(&mouse, &modifiers, found.inputRefCon, drag) == noError {
            // The button bit of an event record's modifiers is set when
            // the button is up.
            if modifiers & 0x80 != 0 { isUp = true }
        }
        let over = window(at: point(mouse))
        found.model.move(to: point(mouse), modifiers: modifiers, insideApplication: over != 0,
                         insideSenderWindow: over != 0 && over == sender)
        let covering = over == 0 ? [] : covering(trackingHandlers, over)
        for step in tracker.move(to: over == 0 ? nil : over, handlers: covering.map(\.identifier)) {
            send(step)
        }
    }

    func send(_ step: DragTracker<UInt, Int>.Step) {
        guard let handler = trackingHandlers.first(where: { $0.identifier == step.handler }) else { return }
        let procedure: DragTrackingHandlerUPP = handler.procedure
        _ = procedure(step.message.rawValue, WindowRef(bitPattern: step.window), handler.refCon, drag)
    }

    found.model.begin(at: start, modifiers: Int16(truncatingIfNeeded: event.pointee.modifiers))
    step(to: start)
    _ = followMouse(from: start) { location in step(to: location) }
    found.model.end(modifiers: Int16(truncatingIfNeeded: Hardware.modifiers))

    let target = tracker.current ?? 0
    var result = notAccepted
    let receivers = target == 0 ? [] : covering(receiveHandlers, target)
    if !receivers.isEmpty {
        var saved: GrafPtr?
        GetPort(&saved)
        setPortWindowPort(OpaquePointer(bitPattern: target))
        result = noError
        for receiver in receivers {
            let procedure: DragReceiveHandlerUPP = receiver.procedure
            if procedure(WindowRef(bitPattern: target), receiver.refCon, drag) != noError { result = userCanceled }
        }
        SetPort(saved)
    }
    for step in tracker.finish() { send(step) }
    return result
}

/// WaitMouseMoved: whether the mouse leaves a global point before the
/// button comes up.
@c(WaitMouseMoved)
public func waitMouseMoved(_ initial: HIToolboxHeaders.Point) -> UInt8 {
    mouseLeaves(point(initial)) ? 1 : 0
}

// MARK: Highlighting

// Drag highlighting isn't drawn; the calls keep whether it is shown.

/// ShowDragHilite: marks the drag as highlighting part of a window.
@c(ShowDragHilite)
public func showDragHilite(_ drag: DragRef?, _ frame: RgnHandle?, _ inside: UInt8) -> Int16 {
    with(drag) { found throws(DragError) in found.isHilited = true }
}

/// HideDragHilite: the drag highlights nothing.
@c(HideDragHilite)
public func hideDragHilite(_ drag: DragRef?) -> Int16 {
    with(drag) { found throws(DragError) in found.isHilited = false }
}

/// DragPreScroll: before a window scrolls under a highlight; there is
/// nothing drawn to take away.
@c(DragPreScroll)
public func dragPreScroll(_ drag: DragRef?, _ horizontal: Int16, _ vertical: Int16) -> Int16 {
    with(drag) { _ throws(DragError) in }
}

/// DragPostScroll: after a window scrolled under a highlight.
@c(DragPostScroll)
public func dragPostScroll(_ drag: DragRef?) -> Int16 {
    with(drag) { _ throws(DragError) in }
}

/// UpdateDragHilite: after part of a highlighted window was redrawn.
@c(UpdateDragHilite)
public func updateDragHilite(_ drag: DragRef?, _ update: RgnHandle?) -> Int16 {
    with(drag) { _ throws(DragError) in }
}
#endif
