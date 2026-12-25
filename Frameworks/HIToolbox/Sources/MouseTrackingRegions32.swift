// Mouse tracking regions for 32-bit programs: areas of a window that
// send kEventMouseEntered and kEventMouseExited as the mouse crosses
// them. The regions are GraphiteWindows', kept by MouseTrackingRegistry;
// the dispatcher looks for crossings at each mouse event it gets.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteCore
import Graphite2D
import GraphiteEvents
import GraphiteWindows
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50

private var registry: MouseTrackingRegistry { MouseTrackingRegistry.shared }

private func entry(_ reference: OpaquePointer?) -> MouseTrackingEntry? {
    reference.flatMap { registry.entry(at: UInt(bitPattern: UnsafeRawPointer($0))) }
}

private func with(_ reference: OpaquePointer?, _ body: (MouseTrackingEntry) -> Int32) -> Int32 {
    guard let found = entry(reference) else { return parameterError }
    return body(found)
}

private func withWindow(_ window: OpaquePointer?, _ body: (UInt) -> Void) -> Int32 {
    guard let model = windowModel(window) else { return WindowStatus.invalidWindow }
    body(model.address)
    return noError
}

private func code(_ value: UInt32) -> GraphiteCore.FourCharCode { GraphiteCore.FourCharCode(rawValue: value) }

/// The regions of a window that went with it.
enum MouseTrackingRegionDispatch {
    static let setUp: Void = {
        addToolboxObjectFinalizer { MouseTrackingRegistry.shared.removeAll(in: $0) }
    }()

    /// The dispatcher got a mouse event: each tracking region the mouse
    /// left or came into is told, at its own target or its window's, from
    /// where the event goes on as any other.
    static func mouseMoved(_ event: CarbonEvent) {
        guard let location = MouseFollowing.location(of: event) else { return }
        let over = WindowList.shared.manager.findWindow(at: location).window.flatMap { WindowList.shared.model(of: $0)?.address }
        let crossings = registry.mouseMoved(to: location, over: over) { address in
            guard let model = WindowList.shared.model(at: address), model.window.isVisible else { return nil }
            let content = model.window.uncollapsedContentBounds
            return (GraphiteCore.Point(v: content.top, h: content.left), model.window.contentRegion, model.window.structureRegion)
        }
        for crossing in crossings {
            guard let model = WindowList.shared.model(at: crossing.entry.window),
                  let target = crossing.entry.target ?? HIObjectInstance.at(model.address)?.target else { continue }
            let reference = withUnsafeBytes(of: crossing.entry.reference) { Array($0) }
            var told = CarbonEvent(type: GraphiteEvents.EventType(eventClass: "mous", kind: crossing.entered ? 8 : 9), time: event.time)
            for name in ["mloc", "kmod"] as [GraphiteCore.FourCharCode] {
                if let parameter = event.parameter(name) { told.setParameter(name, type: parameter.type, bytes: parameter.bytes) }
            }
            told.setParameter("mtrf", type: "mtrf", bytes: reference)
            told.setParameter("----", type: "mtrf", bytes: reference)
            told.setParameter("wind", type: "wind", bytes: withUnsafeBytes(of: model.address) { Array($0) })
            _ = target.sendThroughChain(EventReference(told))
        }
    }
}

// MARK: One region

/// CreateMouseTrackingRegion: a region of a window, in the window's
/// coordinates or the screen's (kMouseTrackingOptionsGlobalClip), with an
/// optional clip, an ID and the program's value. NULL for the target has
/// the window's told.
@c(CreateMouseTrackingRegion)
public func createMouseTrackingRegion(_ window: OpaquePointer?, _ area: RgnHandle?, _ clip: RgnHandle?, _ options: UInt32,
                                      _ id: HIToolboxHeaders.MouseTrackingRegionID, _ refCon: UnsafeMutableRawPointer?,
                                      _ target: OpaquePointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    output?.pointee = nil
    guard let model = windowModel(window) else { return WindowStatus.invalidWindow }
    guard let area, let output, options <= 1 else { return parameterError }
    _ = MouseTrackingRegionDispatch.setUp
    let told = target.map { Unmanaged<EventDispatchTarget>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
    let made = registry.create(window: model.address, id: GraphiteWindows.MouseTrackingRegionID(signature: code(id.signature), id: id.id),
                               region: region(of: area), clip: clip.map(region(of:)), coordinates: options == 1 ? .global : .local,
                               refCon: UInt(bitPattern: refCon), target: told)
    output.pointee = OpaquePointer(bitPattern: made.reference)
    return noError
}

/// RetainMouseTrackingRegion: one more owner.
@c(RetainMouseTrackingRegion)
public func retainMouseTrackingRegion(_ reference: OpaquePointer?) -> Int32 {
    guard let reference, registry.retain(UInt(bitPattern: UnsafeRawPointer(reference))) else { return parameterError }
    return noError
}

/// ReleaseMouseTrackingRegion: one owner fewer; the last disposes of it.
@c(ReleaseMouseTrackingRegion)
public func releaseMouseTrackingRegion(_ reference: OpaquePointer?) -> Int32 {
    guard let reference, registry.release(UInt(bitPattern: UnsafeRawPointer(reference))) else { return parameterError }
    return noError
}

/// ChangeMouseTrackingRegion: a new area, and a new clip if one is given.
@c(ChangeMouseTrackingRegion)
public func changeMouseTrackingRegion(_ reference: OpaquePointer?, _ area: RgnHandle?, _ clip: RgnHandle?) -> Int32 {
    with(reference) { found in
        guard let area else { return parameterError }
        found.region.region = region(of: area)
        if let clip { found.region.clip = region(of: clip) }
        return noError
    }
}

/// ClipMouseTrackingRegion: a new clip; NULL for the window's standard
/// clipping alone.
@c(ClipMouseTrackingRegion)
public func clipMouseTrackingRegion(_ reference: OpaquePointer?, _ clip: RgnHandle?) -> Int32 {
    with(reference) { found in
        found.region.clip = clip.map(region(of:))
        return noError
    }
}

/// GetMouseTrackingRegionID: the ID the region was made with.
@c(GetMouseTrackingRegionID)
public func getMouseTrackingRegionID(_ reference: OpaquePointer?, _ output: UnsafeMutablePointer<HIToolboxHeaders.MouseTrackingRegionID>?) -> Int32 {
    with(reference) { found in
        guard let output else { return parameterError }
        output.pointee = HIToolboxHeaders.MouseTrackingRegionID(signature: found.region.id.signature.rawValue, id: found.region.id.id)
        return noError
    }
}

/// GetMouseTrackingRegionRefCon: the program's value for the region.
@c(GetMouseTrackingRegionRefCon)
public func getMouseTrackingRegionRefCon(_ reference: OpaquePointer?, _ output: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    with(reference) { found in
        guard let output else { return parameterError }
        output.pointee = UnsafeMutableRawPointer(bitPattern: found.refCon)
        return noError
    }
}

/// MoveMouseTrackingRegion: the area moves, and takes a new clip if one
/// is given.
@c(MoveMouseTrackingRegion)
public func moveMouseTrackingRegion(_ reference: OpaquePointer?, _ deltaH: Int16, _ deltaV: Int16, _ clip: RgnHandle?) -> Int32 {
    with(reference) { found in
        found.region.region = found.region.region.offsetBy(dh: deltaH, dv: deltaV)
        if let clip { found.region.clip = region(of: clip) }
        return noError
    }
}

/// SetMouseTrackingRegionEnabled: a disabled region sends nothing.
@c(SetMouseTrackingRegionEnabled)
public func setMouseTrackingRegionEnabled(_ reference: OpaquePointer?, _ enabled: UInt8) -> Int32 {
    with(reference) { found in
        found.region.isEnabled = enabled != 0
        return noError
    }
}

// MARK: A window's regions of a signature

/// ClipWindowMouseTrackingRegions: a new clip for each; NULL for the
/// standard clipping alone.
@c(ClipWindowMouseTrackingRegions)
public func clipWindowMouseTrackingRegions(_ window: OpaquePointer?, _ signature: UInt32, _ clip: RgnHandle?) -> Int32 {
    withWindow(window) { registry.clip(window: $0, signature: code(signature), to: clip.map(region(of:))) }
}

/// MoveWindowMouseTrackingRegions: each moves and takes the clip; NULL
/// for the standard clipping alone.
@c(MoveWindowMouseTrackingRegions)
public func moveWindowMouseTrackingRegions(_ window: OpaquePointer?, _ signature: UInt32, _ deltaH: Int16, _ deltaV: Int16,
                                           _ clip: RgnHandle?) -> Int32 {
    withWindow(window) { registry.move(window: $0, signature: code(signature), dh: deltaH, dv: deltaV, clip: clip.map(region(of:))) }
}

/// SetWindowMouseTrackingRegionsEnabled: enables or disables each.
@c(SetWindowMouseTrackingRegionsEnabled)
public func setWindowMouseTrackingRegionsEnabled(_ window: OpaquePointer?, _ signature: UInt32, _ enabled: UInt8) -> Int32 {
    withWindow(window) { registry.setEnabled(enabled != 0, window: $0, signature: code(signature)) }
}

/// ReleaseWindowMouseTrackingRegions: releases each once.
@c(ReleaseWindowMouseTrackingRegions)
public func releaseWindowMouseTrackingRegions(_ window: OpaquePointer?, _ signature: UInt32) -> Int32 {
    withWindow(window) { registry.release(window: $0, signature: code(signature)) }
}
#endif
