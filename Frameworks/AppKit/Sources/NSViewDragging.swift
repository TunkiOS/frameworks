#if os(macOS)
import Foundation
import ObjectiveC

// Drag and drop inside the application, as a view's dragImage: call starts
// it: the drag follows the mouse events of the source's window until the
// button comes up or escape is pressed, asking the views and windows under
// the pointer that registered for the pasteboard's types what they would do
// with it, and telling the source where the image went.

private let registeredTypesKey = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)

/// The pasteboard types a view or window takes in drops.
enum DragRegistry {
    static func types(of object: AnyObject) -> [NSPasteboard.PasteboardType] {
        (objc_getAssociatedObject(object, registeredTypesKey) as? [NSPasteboard.PasteboardType]) ?? []
    }

    static func register(_ types: [NSPasteboard.PasteboardType], for object: AnyObject) {
        var merged = self.types(of: object)
        for type in types where !merged.contains(type) { merged.append(type) }
        objc_setAssociatedObject(object, registeredTypesKey, merged, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }

    static func unregister(_ object: AnyObject) {
        objc_setAssociatedObject(object, registeredTypesKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }
}

/// What destinations are told about the drag.
private final class DragInfo: NSObject, NSDraggingInfo {
    var window: NSWindow?
    var location = NSPoint.zero
    var imageLocation = NSPoint.zero
    var sourceMask: NSDragOperation = []
    var image: NSImage?
    var pasteboard = NSPasteboard.general
    var source: AnyObject?
    var sequence = 0
    var formation = NSDraggingFormation.default
    var animates = true
    var validItems = 0

    var draggingDestinationWindow: NSWindow? { window }
    var draggingSourceOperationMask: NSDragOperation { sourceMask }
    var draggingLocation: NSPoint { location }
    var draggedImageLocation: NSPoint { imageLocation }
    var draggedImage: NSImage? { image }
    var draggingPasteboard: NSPasteboard { pasteboard }
    var draggingSource: Any? { source }
    var draggingSequenceNumber: Int { sequence }
    func slideDraggedImage(to screenPoint: NSPoint) {}
    func namesOfPromisedFilesDropped(atDestination dropDestination: URL) -> [String]? { nil }
    var draggingFormation: NSDraggingFormation {
        get { formation }
        set { formation = newValue }
    }
    var animatesToDestination: Bool {
        get { animates }
        set { animates = newValue }
    }
    var numberOfValidItemsForDrop: Int {
        get { validItems }
        set { validItems = newValue }
    }
    /// Each object the pasteboard reads as one of the classes, as an item.
    func enumerateDraggingItems(options enumOpts: NSDraggingItemEnumerationOptions = [], for view: NSView?, classes classArray: [AnyClass],
                                searchOptions: [NSPasteboard.ReadingOptionKey: Any] = [:],
                                using block: @escaping (NSDraggingItem, Int, UnsafeMutablePointer<ObjCBool>) -> Void) {
        let objects = pasteboard.readObjects(forClasses: classArray, options: searchOptions) ?? []
        var stop: ObjCBool = false
        for (index, object) in objects.enumerated() {
            guard let writer = object as? NSPasteboardWriting else { continue }
            block(NSDraggingItem(pasteboardWriter: writer), index, &stop)
            if stop.boolValue { break }
        }
    }
    var springLoadingHighlight: NSSpringLoadingHighlight { .none }
    func resetSpringLoading() {}
}

/// What a drag tells whoever started it, and what that allows.
struct DragReports {
    var mask: NSDragOperation
    var began: (NSPoint) -> Void
    var moved: (NSPoint) -> Void
    var ended: (NSPoint, NSDragOperation) -> Void
}

/// Runs a drag of the image from a point in the view, started by the mouse-down event.
func runViewDrag(from view: NSView, image: NSImage?, at origin: NSPoint, offset: NSSize, event: NSEvent,
                 pasteboard: NSPasteboard, source: AnyObject?) {
    let reports = DragReports(mask: sourceMask(source),
                              began: { tellSource(source, "draggedImage:beganAt:", image, $0) },
                              moved: { tellSource(source, "draggedImage:movedTo:", image, $0) },
                              ended: { tellSourceEnded(source, image, $0, $1) })
    runDrag(from: view, image: image, at: origin, offset: offset, event: event, pasteboard: pasteboard, source: source, reports: reports)
}

/// Follows the mouse events of the view's window until the button comes up or escape is
/// pressed, asking the destinations under the pointer, and reports to the source.
private func runDrag(from view: NSView, image: NSImage?, at origin: NSPoint, offset: NSSize, event: NSEvent,
                     pasteboard: NSPasteboard, source: AnyObject?, reports: DragReports,
                     session: NSDraggingSession? = nil) {
    guard let sourceWindow = view.window else { return }
    let info = DragInfo()
    info.source = source
    info.image = image
    info.pasteboard = pasteboard
    info.sequence = event.eventNumber
    info.sourceMask = reports.mask
    if let session { info.formation = session.draggingFormation }
    let imageOrigin = view.convert(origin, to: nil)
    let imageOffset = NSPoint(x: imageOrigin.x - event.locationInWindow.x + offset.width, y: imageOrigin.y - event.locationInWindow.y + offset.height)
    var target: NSObject?
    var operation: NSDragOperation = []
    var screenPoint = sourceWindow.convertPoint(toScreen: event.locationInWindow)
    session?.dragLocation = screenPoint
    reports.began(screenPoint)
    let mask: NSEvent.EventTypeMask = [.leftMouseDragged, .leftMouseUp, .keyDown]
    while let next = sourceWindow.nextEvent(matching: mask, until: .distantFuture, inMode: RunLoop.Mode("NSEventTrackingRunLoopMode"), dequeue: true) {
        if next.type == .keyDown {
            if next.keyCode == 53 { break }
            continue
        }
        let destination = next.window ?? sourceWindow
        info.window = destination
        info.location = next.locationInWindow
        info.imageLocation = NSPoint(x: info.location.x + imageOffset.x, y: info.location.y + imageOffset.y)
        screenPoint = destination.convertPoint(toScreen: info.location)
        session?.dragLocation = screenPoint
        let current = dropTarget(in: destination, at: info.location, for: pasteboard)
        if current !== target {
            (target as? NSDraggingDestination)?.draggingExited?(info)
            target = current
            operation = (target as? NSDraggingDestination)?.draggingEntered?(info) ?? []
        } else if let updated = (target as? NSDraggingDestination)?.draggingUpdated?(info) {
            operation = updated
        }
        operation = operation.intersection(info.sourceMask)
        if next.type == .leftMouseUp {
            if !operation.isEmpty, let target = target as? NSDraggingDestination, finishDrop(on: target, info) {
                target.draggingEnded?(info)
                reports.ended(screenPoint, operation)
                return
            }
            break
        }
        reports.moved(screenPoint)
    }
    (target as? NSDraggingDestination)?.draggingExited?(info)
    reports.ended(screenPoint, [])
}

/// Starts a drag of the items from the mouse-down event. The drag runs once control is back
/// in the run loop, as the caller's mouse-down handling has returned.
func beginSessionDrag(from view: NSView, items: [NSDraggingItem], event: NSEvent, source: NSDraggingSource) -> NSDraggingSession {
    let pasteboard = NSPasteboard.pasteboard(withName: .drag)
    pasteboard.clearContents()
    pasteboard.writeObjects(items.compactMap { $0.item as? NSPasteboardWriting })
    let session = NSDraggingSession()
    session.dragPasteboard = pasteboard
    session.dragSequence = event.eventNumber
    let image = (items.first?.imageComponents?.first?.contents as? NSImage)
    let origin = items.first?.draggingFrame.origin ?? view.convert(event.locationInWindow, from: nil)
    RunLoop.current.perform(inModes: [.default, RunLoop.Mode("NSEventTrackingRunLoopMode"), RunLoop.Mode("NSModalPanelRunLoopMode")]) {
        let context: NSDraggingContext = .withinApplication
        let reports = DragReports(
            mask: source.draggingSession(session, sourceOperationMaskFor: context),
            began: { source.draggingSession?(session, willBeginAt: $0) },
            moved: { source.draggingSession?(session, movedTo: $0) },
            ended: { source.draggingSession?(session, endedAt: $0, operation: $1) })
        runDrag(from: view, image: image, at: origin, offset: .zero, event: event, pasteboard: pasteboard,
                source: source, reports: reports, session: session)
    }
    return session
}

/// The view under the point, or one of its superviews, or the window, that takes drops of a type on the pasteboard.
private func dropTarget(in window: NSWindow, at point: NSPoint, for pasteboard: NSPasteboard) -> NSObject? {
    let entered = #selector(NSDraggingDestination.draggingEntered(_:))
    var view = window.contentView?.hitTest(point)
    while let candidate = view {
        let types = DragRegistry.types(of: candidate)
        if candidate.responds(to: entered), !types.isEmpty, pasteboard.availableType(from: types) != nil { return candidate }
        view = candidate.superview
    }
    let types = DragRegistry.types(of: window)
    if window.responds(to: entered), !types.isEmpty, pasteboard.availableType(from: types) != nil { return window }
    return nil
}

private func finishDrop(on target: NSDraggingDestination, _ info: DragInfo) -> Bool {
    if target.responds(to: #selector(NSDraggingDestination.prepareForDragOperation(_:))), !target.prepareForDragOperation!(info) { return false }
    guard target.responds(to: #selector(NSDraggingDestination.performDragOperation(_:))), target.performDragOperation!(info) else { return false }
    target.concludeDragOperation?(info)
    return true
}

/// The operations the source allows inside the application; all of them when it does not say.
private func sourceMask(_ source: AnyObject?) -> NSDragOperation {
    let selector = NSSelectorFromString("draggingSourceOperationMaskForLocal:")
    guard let source = source as? NSObject, source.responds(to: selector) else { return .every }
    typealias Call = @convention(c) (AnyObject, Selector, Bool) -> UInt
    return NSDragOperation(rawValue: unsafeBitCast(source.method(for: selector), to: Call.self)(source, selector, true))
}

private func tellSource(_ source: AnyObject?, _ name: String, _ image: NSImage?, _ point: NSPoint) {
    let selector = NSSelectorFromString(name)
    guard let source = source as? NSObject, source.responds(to: selector) else { return }
    typealias Call = @convention(c) (AnyObject, Selector, NSImage?, NSPoint) -> Void
    unsafeBitCast(source.method(for: selector), to: Call.self)(source, selector, image, point)
}

private func tellSourceEnded(_ source: AnyObject?, _ image: NSImage?, _ point: NSPoint, _ operation: NSDragOperation) {
    let selector = NSSelectorFromString("draggedImage:endedAt:operation:")
    guard let source = source as? NSObject, source.responds(to: selector) else { return }
    typealias Call = @convention(c) (AnyObject, Selector, NSImage?, NSPoint, UInt) -> Void
    unsafeBitCast(source.method(for: selector), to: Call.self)(source, selector, image, point, operation.rawValue)
}

@objc(NSDraggingSessions) @implementation
extension NSView {
    /// Starts the drag from the event that the gesture's window is handling.
    @objc(beginDraggingSessionWithItems:gesture:source:)
    func beginDraggingSession(items: [NSDraggingItem], gesture: NSGestureRecognizer, source: any NSDraggingSource) -> NSDraggingSession? {
        guard let window = gesture.view?.window ?? self.window, let event = window.currentEvent ?? NSApplication.shared.currentEvent else { return nil }
        return beginSessionDrag(from: self, items: items, event: event, source: source)
    }

    @objc(beginDraggingSessionWithItems:event:source:)
    func beginDraggingSession(with items: [NSDraggingItem], event: NSEvent, source: any NSDraggingSource) -> NSDraggingSession {
        beginSessionDrag(from: self, items: items, event: event, source: source)
    }
}
#endif
