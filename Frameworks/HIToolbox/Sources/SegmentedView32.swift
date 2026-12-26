// HISegmentedView's calls of the 32-bit HIToolbox, off Apple platforms, over
// HIToolboxPrivate's segments. Images are kept and given back, but aren't
// drawn: nothing here draws an IconRef or a CGImageRef.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteCore
import GraphiteControls
import GraphiteViews
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50
private let memoryFullError: Int32 = -108

/// The segmented views, whose images are released when they go.
private enum SegmentedViews {
    nonisolated(unsafe) static var models: [UInt: ControlModel] = [:]
    static let setUp: Void = addToolboxObjectFinalizer { address in
        guard let gone = models.removeValue(forKey: address) else { return }
        for image in gone.setSegmentCount(0) { releaseObject(of: image) }
    }
}

/// A call about a segmented view: the HIView calls' result for no view, and
/// paramErr for another kind of view.
private func with(_ view: OpaquePointer?, _ body: (ControlModel) -> Int32) -> Int32 {
    guard let found = controlModel(view) else { return ViewStatus.noView }
    return found.isSegmented ? body(found) : parameterError
}

/// A call that changes how the view looks: it is drawn again.
private func change(_ view: OpaquePointer?, _ body: (ControlModel) -> Int32) -> Int32 {
    with(view) { found in
        let status = body(found)
        if status == noError { redrawControlText(found) }
        return status
    }
}

private func segment(_ view: OpaquePointer?, _ number: UInt32) -> Segments.Segment? { controlModel(view)?.segment(number) }

// MARK: Making one

@c(HISegmentedViewCreate)
public func createSegmentedView(_ bounds: UnsafePointer<HIRect>?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output else { return parameterError }
    _ = Controls.setUp
    _ = SegmentedViews.setUp
    guard let object = makeToolboxObject(classIdentifier: "com.apple.HIView") else { return memoryFullError }
    let model = ControlModel(address: object.address, window: 0, control: GraphiteControls.Control(kind: .segmented, bounds: .zero))
    model.control.hide()
    ControlRegistry.shared.addOutsideWindows(model)
    SegmentedViews.models[object.address] = model
    if let bounds = bounds?.pointee {
        ControlRegistry.shared.setFrame(ViewRect(x: Double(bounds.origin.x), y: Double(bounds.origin.y),
                                                 width: Double(bounds.size.width), height: Double(bounds.size.height)), of: model)
    }
    output.pointee = OpaquePointer(bitPattern: object.address)
    return noError
}

@c(HISegmentedViewSetSegmentCount)
public func setSegmentCount(_ view: OpaquePointer?, _ count: UInt32) -> Int32 {
    change(view) { found in
        for image in found.setSegmentCount(count) { releaseObject(of: image) }
        return noError
    }
}

@c(HISegmentedViewGetSegmentCount)
public func segmentCount(_ view: OpaquePointer?) -> UInt32 {
    guard let found = controlModel(view), found.isSegmented else { return 0 }
    return UInt32(found.control.segments.count)
}

// MARK: What a segment does

@c(HISegmentedViewSetSegmentBehavior)
public func setSegmentBehavior(_ view: OpaquePointer?, _ number: UInt32, _ behavior: UInt32) -> Int32 {
    change(view) { $0.setSegmentBehavior(behavior, of: number) }
}

@c(HISegmentedViewGetSegmentBehavior)
public func segmentBehavior(_ view: OpaquePointer?, _ number: UInt32) -> UInt32 { segment(view, number)?.behavior.rawValue ?? 0 }

@c(HISegmentedViewChangeSegmentAttributes)
public func changeSegmentAttributes(_ view: OpaquePointer?, _ number: UInt32, _ set: UInt32, _ clear: UInt32) -> Int32 {
    with(view) { $0.changeSegmentAttributes(of: number, set: set, clear: clear) }
}

@c(HISegmentedViewGetSegmentAttributes)
public func segmentAttributes(_ view: OpaquePointer?, _ number: UInt32) -> UInt32 { segment(view, number)?.attributes ?? 0 }

@c(HISegmentedViewSetSegmentValue)
public func setSegmentValue(_ view: OpaquePointer?, _ number: UInt32, _ value: Int32) -> Int32 {
    change(view) { $0.setSegmentValue(value, of: number) }
}

@c(HISegmentedViewGetSegmentValue)
public func segmentValue(_ view: OpaquePointer?, _ number: UInt32) -> Int32 { segment(view, number)?.value ?? 0 }

@c(HISegmentedViewSetSegmentEnabled)
public func setSegmentEnabled(_ view: OpaquePointer?, _ number: UInt32, _ isEnabled: UInt8) -> Int32 {
    change(view) { $0.changeSegment(number) { $0.isEnabled = isEnabled != 0 } }
}

@c(HISegmentedViewIsSegmentEnabled)
public func isSegmentEnabled(_ view: OpaquePointer?, _ number: UInt32) -> UInt8 { segment(view, number)?.isEnabled == true ? 1 : 0 }

@c(HISegmentedViewSetSegmentCommand)
public func setSegmentCommand(_ view: OpaquePointer?, _ number: UInt32, _ command: UInt32) -> Int32 {
    with(view) { $0.changeSegment(number) { $0.command = command } }
}

@c(HISegmentedViewGetSegmentCommand)
public func segmentCommand(_ view: OpaquePointer?, _ number: UInt32) -> UInt32 { segment(view, number)?.command ?? 0 }

// MARK: What a segment shows

@c(HISegmentedViewSetSegmentLabel)
public func setSegmentLabel(_ view: OpaquePointer?, _ number: UInt32, _ label: UnsafeRawPointer?) -> Int32 {
    change(view) { $0.changeSegment(number) { $0.label = string(label) ?? "" } }
}

@c(HISegmentedViewCopySegmentLabel)
public func copySegmentLabel(_ view: OpaquePointer?, _ number: UInt32, _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = nil
    return with(view) { found in
        guard let segment = found.segment(number) else { return parameterError }
        if !segment.label.isEmpty { output.pointee = createString(segment.label).map { UnsafeRawPointer($0) } }
        return noError
    }
}

@c(HISegmentedViewSetSegmentContentWidth)
public func setSegmentContentWidth(_ view: OpaquePointer?, _ number: UInt32, _ isAutomatic: UInt8, _ width: ThemeFloat) -> Int32 {
    change(view) { $0.changeSegment(number) { $0.contentWidth = isAutomatic != 0 ? nil : Double(width) } }
}

@c(HISegmentedViewGetSegmentContentWidth)
public func segmentContentWidth(_ view: OpaquePointer?, _ number: UInt32, _ isAutomatic: UnsafeMutablePointer<UInt8>?) -> ThemeFloat {
    guard let found = controlModel(view), let segment = found.segment(number) else { return 0 }
    isAutomatic?.pointee = segment.contentWidth == nil ? 1 : 0
    return ThemeFloat(found.control.segmentContentWidth(Int(number)))
}

@c(HISegmentedViewSetSegmentImage)
public func setSegmentImage(_ view: OpaquePointer?, _ number: UInt32, _ image: UnsafeRawPointer?) -> Int32 {
    with(view) { found in
        let content = image.flatMap { ControlContent(bytes: Array(UnsafeRawBufferPointer(start: $0, count: ControlContent.size))) }
        let (status, old) = found.setSegmentImage(content, of: number)
        guard status == noError else { return status }
        // Retained first: it may be the one it had.
        if let content { retainObject(of: content) }
        if let old { releaseObject(of: old) }
        return noError
    }
}

@c(HISegmentedViewGetSegmentImageContentType)
public func segmentImageContentType(_ view: OpaquePointer?, _ number: UInt32) -> Int16 {
    controlModel(view)?.segmentImages[Int(clamping: number)]?.type ?? 0
}

@c(HISegmentedViewCopySegmentImage)
public func copySegmentImage(_ view: OpaquePointer?, _ number: UInt32, _ record: UnsafeMutableRawPointer?) -> Int32 {
    guard let record else { return parameterError }
    return with(view) { found in
        let (status, content) = found.segmentImage(number, type: record.loadUnaligned(as: Int16.self))
        guard let content else { return status }
        retainObject(of: content)
        record.storeBytes(of: content.address, toByteOffset: 2, as: UInt.self)
        return noError
    }
}
#endif
