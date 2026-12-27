// HITextView's calls of the 32-bit HIToolbox, off Apple platforms: a view
// whose text is a Multilingual Text Engine object, which MLTE32 draws. The
// background color is kept, but nothing here reads a CGColorRef: one draws
// as white, and none leaves what is behind the view.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteCore
import GraphiteControls
import GraphiteEvents
import GraphiteViews
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50
private let memoryFullError: Int32 = -108

private var registry: ControlRegistry { .shared }

/// The text views, whose text objects and colors go with them.
private enum TextViews {
    nonisolated(unsafe) static var models: [UInt: ControlModel] = [:]
    static let setUp: Void = addToolboxObjectFinalizer { address in
        guard let gone = models.removeValue(forKey: address) else { return }
        txnDeleteObject(object(of: gone))
        release(gone.textBackground)
        gone.textObject = 0
        gone.textBackground = 0
    }
}

private func object(of model: ControlModel) -> HIToolboxHeaders.TXNObject? { OpaquePointer(bitPattern: model.textObject) }

private func find(_ view: OpaquePointer?) -> ControlModel? { controlModel(view).flatMap { $0.isTextView ? $0 : nil } }

/// A call about a text view: the HIView calls' result for no view, and
/// paramErr for another kind of view.
private func with(_ view: OpaquePointer?, _ body: (ControlModel) -> Void) -> Int32 {
    guard controlModel(view) != nil else { return ViewStatus.noView }
    guard let found = find(view) else { return parameterError }
    body(found)
    return noError
}

/// Brings the text up to date with where the view is now.
private func place(_ model: ControlModel) {
    placeText(model.textObject, window: OpaquePointer(bitPattern: model.window), view: model.control.bounds,
              isFocused: model.window != 0 && registry.focus(of: model.window) === model)
}

// MARK: Scrolling

private func scrollEvent(_ kind: UInt32) -> GraphiteEvents.EventType { GraphiteEvents.EventType(eventClass: "scrl", kind: kind) }

private func pair(_ first: Double, _ second: Double) -> [UInt8] {
    [ThemeFloat(first), ThemeFloat(second)].withUnsafeBytes { Array($0) }
}

/// Tells the scroll view the view is in, if any, that the text has another
/// size or place.
private func tellScrollView(_ model: ControlModel) {
    guard let owner = model.control.superControl.flatMap(registry.model(of:)), owner.scrollView != nil else { return }
    var event = CarbonEvent(type: scrollEvent(ScrollEvent.infoChanged), time: currentEventTime())
    event.setParameter("----", type: "ctrl", bytes: withUnsafeBytes(of: owner.address) { Array($0) })
    _ = HIObjectInstance.at(owner.address)?.target.send(EventReference(event))
}

/// What a scroll view asks of the view in it.
private func answerScrollView(_ model: ControlModel, _ asked: EventReference) -> Bool {
    place(model)
    if asked.event.type == scrollEvent(ScrollEvent.scrollTo) {
        guard let bytes = asked.event.parameter("orgn")?.bytes, bytes.count == 2 * MemoryLayout<ThemeFloat>.size else { return false }
        let point = bytes.withUnsafeBytes {
            ViewPoint(x: Double($0.loadUnaligned(as: ThemeFloat.self)),
                      y: Double($0.loadUnaligned(fromByteOffset: MemoryLayout<ThemeFloat>.size, as: ThemeFloat.self)))
        }
        scrollText(model.textObject, to: point)
        return true
    }
    guard let extent = textExtent(model.textObject) else { return false }
    asked.event.setParameter("imsz", type: "hisz", bytes: pair(extent.image.width, extent.image.height))
    asked.event.setParameter("vwsz", type: "hisz", bytes: pair(extent.view.width, extent.view.height))
    asked.event.setParameter("lnsz", type: "hisz", bytes: pair(extent.line.width, extent.line.height))
    asked.event.setParameter("orgn", type: "hipt", bytes: pair(extent.origin.x, extent.origin.y))
    return true
}

// MARK: The view's work

/// Draws a text view, whose window's port is there already.
func drawTextView(_ model: ControlModel) {
    place(model)
    drawHostedText(model.textObject)
}

/// An event record for the text object, from a place in the window's content.
private func record(_ what: UInt16, message: UInt32 = 0, at point: HIToolboxHeaders.Point = HIToolboxHeaders.Point(), modifiers: UInt16) -> EventRecord {
    var made = EventRecord()
    made.what = .init(what)
    made.message = .init(message)
    made.when = .init(UInt32(truncatingIfNeeded: Int64(currentEventTime() * 60)))
    made.where = point
    made.modifiers = .init(modifiers)
    return made
}

/// Selects the text the mouse is dragged over.
func trackTextView(_ model: ControlModel, from start: HIToolboxHeaders.Point, modifiers: UInt16) -> Int16 {
    guard let owner = windowModel(OpaquePointer(bitPattern: model.window)) else { return 0 }
    place(model)
    let origin = owner.window.uncollapsedContentBounds
    var click = record(1, at: HIToolboxHeaders.Point(v: start.v &+ origin.top, h: start.h &+ origin.left), modifiers: modifiers)
    txnClick(object(of: model), &click)
    return ControlPart.editText.rawValue
}

/// A key typed into the view: the part that took it, or 0 for a key held with
/// Command.
func typeIntoTextView(_ model: ControlModel, _ character: UInt8, _ modifiers: UInt16) -> Int16 {
    guard modifiers & 0x0100 == 0 else { return 0 }
    place(model)
    let object = object(of: model), before = txnGetChangeCount(object)
    var key = record(3, message: UInt32(character), modifiers: modifiers)
    txnKeyDown(object, &key)
    if txnGetChangeCount(object) != before { model.hasTypedText = true }
    return ControlPart.editText.rawValue
}

/// Blinks the caret of the view with the focus.
func idleTextView(_ model: ControlModel) {
    guard model.isTextView, model.control.isVisibleInHierarchy else { return }
    place(model)
    txnIdle(object(of: model))
}

// MARK: Data

/// What GetControlData answers for a tag; nil for another kind of control.
func textViewData(for tag: UInt32, of model: ControlModel) -> [UInt8]? {
    guard model.isTextView else { return nil }
    switch tag {
    case EditTextTag.selection: return TextViewTag.record(textSelection(model.textObject))
    case EditTextTag.characterCount: return withUnsafeBytes(of: UInt32(textUnits(model.textObject).count)) { Array($0) }
    case ControlDataTag.cfString:
        // A new string the caller releases.
        let text = UInt(bitPattern: createString(String(decoding: textUnits(model.textObject), as: UTF16.self)))
        return withUnsafeBytes(of: text) { Array($0) }
    default: return nil
    }
}

/// SetControlData for a setting of a fixed size: the selection only.
func setTextViewData(_ bytes: [UInt8], for tag: UInt32, of model: ControlModel) -> Int16 {
    guard tag == EditTextTag.selection, let range = TextViewTag.range(bytes) else { return Int16(ControlDataTag.notSupported) }
    place(model)
    let end = textUnits(model.textObject).count
    return Int16(truncatingIfNeeded: txnSetSelection(object(of: model), UInt32(min(range.lowerBound, end)), UInt32(min(range.upperBound, end))))
}

/// SetControlData for a string: all of the text, or what is selected.
func setTextViewText(_ text: String?, for tag: UInt32, of model: ControlModel) -> Int16 {
    guard let text else { return Int16(parameterError) }
    place(model)
    let units = Array(text.utf16), whole = tag == ControlDataTag.cfString
    let chosen = whole ? 0 ..< textUnits(model.textObject).count : textSelection(model.textObject)
    let status = units.withUnsafeBytes {
        txnSetData(object(of: model), 0x7574_7874, $0.baseAddress, UInt($0.count), UInt32(chosen.lowerBound), UInt32(chosen.upperBound)) // 'utxt'
    }
    return Int16(truncatingIfNeeded: status)
}

// MARK: The calls

/// HITextViewCreate: there are no options yet, so any is an error.
@c(HITextViewCreate)
public func createTextView(_ bounds: UnsafePointer<HIRect>?, _ options: UInt32, _ frameOptions: UInt32,
                           _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output, options == 0 else { return parameterError }
    _ = TextViews.setUp
    var frame = HIRect(), text: HIToolboxHeaders.TXNObject?
    guard txnCreateObject(&frame, frameOptions, &text) == noError, let text else { return memoryFullError }
    guard let made = makeHiddenView(.textView, frame: bounds) else {
        txnDeleteObject(text)
        return memoryFullError
    }
    let address = made.address
    made.textObject = UInt(bitPattern: UnsafeRawPointer(text))
    made.control.takesFocus = true
    TextViews.models[address] = made
    hostText(made.textObject, TextHost(redraw: {
        guard let model = controlModel(at: address) else { return }
        redrawControlText(model)
    }, seen: {
        guard let model = controlModel(at: address), model.control.isVisibleInHierarchy else { return nil }
        return registry.visibleBounds(of: model)
    }, moved: {
        if let model = controlModel(at: address) { tellScrollView(model) }
    }))
    _ = HIObjectInstance.at(address)?.target.install(key: EventHandlerKey(procedure: UInt.max, userData: address),
                                                     types: [scrollEvent(ScrollEvent.getInfo), scrollEvent(ScrollEvent.scrollTo)]) { asked, _ in
        guard let model = controlModel(at: address), answerScrollView(model, asked) else { return .notHandled }
        return .handled
    }
    place(made)
    output.pointee = OpaquePointer(bitPattern: address)
    return noError
}

@c(HITextViewGetTXNObject)
public func textViewObject(_ view: OpaquePointer?) -> HIToolboxHeaders.TXNObject? {
    guard let found = find(view) else { return nil }
    place(found)
    return object(of: found)
}

/// HITextViewSetBackgroundColor: none leaves what is behind the view.
@c(HITextViewSetBackgroundColor)
public func setTextViewBackground(_ view: OpaquePointer?, _ color: OpaquePointer?) -> Int32 {
    with(view) { found in
        let old = found.textBackground
        found.textBackground = UInt(bitPattern: color)
        // The new one first: it may be the old one.
        retain(found.textBackground)
        release(old)
        setTextErases(found.textObject, color != nil)
        redrawControlText(found)
    }
}

/// HITextViewCopyBackgroundColor: the color the program gave, which the
/// caller releases, or NULL.
@c(HITextViewCopyBackgroundColor)
public func copyTextViewBackground(_ view: OpaquePointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output else { return parameterError }
    return with(view) { found in
        retain(found.textBackground)
        output.pointee = OpaquePointer(bitPattern: found.textBackground)
    }
}
#endif
