// The HIView calls of the 32-bit HIToolbox, off Apple platforms, about what
// a view shows: its best size, how its text is laid out and its image.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteCore
import GraphiteControls
import GraphiteEvents
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50
/// unimpErr: there is no Core Text on 32-bit to make a font.
private let unimplemented: Int32 = -4
private let eventNotHandled: Int32 = -9874

private func with(_ view: OpaquePointer?, _ body: (ControlModel) -> Int32) -> Int32 {
    guard let found = controlModel(view) else { return ViewStatus.noView }
    placeViews(ofWindow: found.window)
    return body(found)
}

/// Sends a view an event of the control class that asks it something: its
/// handlers' answer, and the event with what they said.
private func ask(_ view: ControlModel, _ kind: UInt32) -> (result: EventHandlingResult, event: CarbonEvent) {
    var event = CarbonEvent(type: GraphiteEvents.EventType(eventClass: "cntl", kind: kind), time: currentEventTime())
    event.setParameter("----", type: "ctrl", bytes: withUnsafeBytes(of: view.address) { Array($0) })
    let sent = EventReference(event)
    let result = HIObjectInstance.at(view.address)?.target.send(sent) ?? .notHandled
    return (result, sent.event)
}

private func value<Value>(_ name: GraphiteCore.FourCharCode, in event: CarbonEvent, as type: Value.Type) -> Value? {
    guard let bytes = event.parameter(name)?.bytes, bytes.count == MemoryLayout<Value>.size else { return nil }
    return bytes.withUnsafeBytes { $0.loadUnaligned(as: type) }
}

// MARK: Sizes

/// HIViewGetSizeConstraints: what the view's handlers of
/// kEventControlGetSizeConstraints say.
@c(HIViewGetSizeConstraints)
public func viewSizeConstraints(_ view: OpaquePointer?, _ minimum: UnsafeMutablePointer<HISize>?, _ maximum: UnsafeMutablePointer<HISize>?) -> Int32 {
    with(view) { found in
        let (result, event) = ask(found, 105)
        switch result {
        case .notHandled: return eventNotHandled
        case .error(let status): return status
        case .handled: break
        }
        if let size = value("mnsz", in: event, as: HISize.self) { minimum?.pointee = size }
        if let size = value("mxsz", in: event, as: HISize.self) { maximum?.pointee = size }
        return noError
    }
}

/// HIViewGetOptimalBounds: what the view's handlers of
/// kEventControlGetOptimalBounds say, or its size from GetBestControlRect.
@c(HIViewGetOptimalBounds)
public func viewOptimalBounds(_ view: OpaquePointer?, _ output: UnsafeMutablePointer<HIRect>?, _ baseline: UnsafeMutablePointer<ThemeFloat>?) -> Int32 {
    with(view) { found in
        let (result, event) = ask(found, 1003)
        if case .error(let status) = result { return status }
        var bounds = HIRect()
        var offset = ThemeFloat(0)
        let frame = ControlRegistry.shared.frame(of: found)
        bounds.origin.x = .init(frame.origin.x)
        bounds.origin.y = .init(frame.origin.y)
        if case .handled = result {
            bounds = value("cobn", in: event, as: HIRect.self) ?? bounds
            // The header gives it as an SInt16.
            offset = value("cobo", in: event, as: Int16.self).map { ThemeFloat($0) } ?? value("cobo", in: event, as: ThemeFloat.self) ?? offset
        } else if let best = definedBestSize(of: found) {
            bounds.size.width = .init(best.width)
            bounds.size.height = .init(best.height)
            offset = ThemeFloat(best.baseline)
        } else if !found.hasNoOptimalSize {
            bounds.size.width = .init(frame.size.width)
            bounds.size.height = .init(frame.size.height)
        }
        output?.pointee = bounds
        baseline?.pointee = offset
        return noError
    }
}

// MARK: Text

@c(HIViewSetTextHorizontalFlush)
public func setViewTextHorizontalFlush(_ view: OpaquePointer?, _ part: Int16, _ flush: UInt32) -> Int32 {
    with(view) { found in
        guard found.setTextFlush(flush) else { return ControlDataTag.notSupported }
        redrawControlText(found)
        return noError
    }
}

/// HIViewSetTextVerticalFlush: taken, but the controls here place their text
/// from top to bottom themselves.
@c(HIViewSetTextVerticalFlush)
public func setViewTextVerticalFlush(_ view: OpaquePointer?, _ part: Int16, _ flush: UInt32) -> Int32 {
    with(view) { $0.hasTextLayout ? noError : ControlDataTag.notSupported }
}

/// HIViewSetTextTruncation: taken, but the controls here don't truncate.
@c(HIViewSetTextTruncation)
public func setViewTextTruncation(_ view: OpaquePointer?, _ part: Int16, _ truncation: UInt32) -> Int32 {
    with(view) { $0.hasTextLayout ? noError : ControlDataTag.notSupported }
}

/// HIViewSetTextFont: NULL gives a view its own font again. A font is a
/// CTFont, which there is none of here.
@c(HIViewSetTextFont)
public func setViewTextFont(_ view: OpaquePointer?, _ part: Int16, _ font: UnsafeRawPointer?) -> Int32 {
    with(view) { found in
        guard found.hasTextLayout else { return ControlDataTag.notSupported }
        guard font == nil, found.resetTextFont() else { return unimplemented }
        redrawControlText(found)
        return noError
    }
}

// MARK: Images

private func contentRecord(_ content: UnsafeRawPointer) -> ControlContent? {
    ControlContent(bytes: Array(UnsafeRawBufferPointer(start: content, count: ControlContent.size)))
}

/// Retains the object a content names, if it names one.
func retainObject(of content: ControlContent) {
    if let object = UnsafeRawPointer(bitPattern: content.object) { _ = Unmanaged<CFTypeRef>.fromOpaque(object).retain() }
}

/// Releases the object a content names, if it names one.
func releaseObject(of content: ControlContent) {
    if let object = UnsafeRawPointer(bitPattern: content.object) { Unmanaged<CFTypeRef>.fromOpaque(object).release() }
}

/// The content SetControlData gave each control, whose object the control
/// owns until it has another or goes.
enum KeptContent {
    nonisolated(unsafe) private static var contents: [UInt: ControlContent] = [:]
    private static let setUp: Void = addToolboxObjectFinalizer { address in
        if let gone = contents.removeValue(forKey: address) { releaseObject(of: gone) }
    }

    static func keep(_ bytes: [UInt8], for control: UInt) {
        _ = setUp
        guard let content = ControlContent(bytes: bytes) else { return }
        retainObject(of: content)
        if let old = contents.updateValue(content, forKey: control) { releaseObject(of: old) }
    }
}

/// HIViewSetImageContent: kControlContentTag's data; NULL is no content.
// QUIRK: Mac OS X 10.5.8 (PowerPC) took no content (kHIViewContentNone) for a
// push button too. Observed through HIViewSetImageContent
// (HIViewControls-macos-10.5.8-ppc.txt in Graphite's ReferenceTests); pinned
// by Load32.c. Push buttons here show no image, so they take no other.
@c(HIViewSetImageContent)
public func setViewImageContent(_ view: OpaquePointer?, _ part: Int16, _ content: UnsafeRawPointer?) -> Int32 {
    with(view) { found in
        let bytes = content.map { Array(UnsafeRawBufferPointer(start: $0, count: ControlContent.size)) } ?? ControlContent.none
        guard let new = ControlContent(bytes: bytes) else { return parameterError }
        if new.type == 0, found.custom == nil, case .button = found.control.kind { return noError }
        guard new.isWhole else { return ControlDataTag.notSupported }
        return Int32(bytes.withUnsafeBytes { setControlData(view, part, ControlDataTag.content, $0.count, $0.baseAddress) })
    }
}

/// HIViewCopyImageContentWithSize: the content, with its object retained.
@c(HIViewCopyImageContentWithSize)
public func copyViewImageContent(_ view: OpaquePointer?, _ part: Int16, _ size: UInt, _ output: UnsafeMutableRawPointer?) -> Int32 {
    with(view) { _ in
        guard let output, size >= UInt(ControlContent.size) else { return parameterError }
        let status = getControlData(view, part, ControlDataTag.content, ControlContent.size, output, nil)
        if status == 0, let content = contentRecord(output) { retainObject(of: content) }
        return Int32(status)
    }
}

/// HIViewRetainImageContent: retains the object, for content that is one. An
/// IconRef isn't: there is no Icon Services here to own it.
@c(HIViewRetainImageContent)
public func retainViewImageContent(_ content: UnsafeRawPointer?) {
    if let content = content.flatMap(contentRecord) { retainObject(of: content) }
}

/// HIViewReleaseImageContent: releases the object, and the record is then of
/// no content.
@c(HIViewReleaseImageContent)
public func releaseViewImageContent(_ content: UnsafeMutableRawPointer?) {
    guard let content, let found = contentRecord(content) else { return }
    releaseObject(of: found)
    content.storeBytes(of: 0, as: Int16.self)
}
#endif
