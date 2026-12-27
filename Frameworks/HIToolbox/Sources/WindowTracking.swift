// Following the mouse in a window's frame, its regions, and the calls with
// HIGeometry arguments, in the 32-bit HIToolbox off Apple platforms. The
// tracking calls take the mouse events the main queue holds until the
// button comes up, and hand each position to GraphiteWindows' trackers.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import CoreFoundation
import GraphiteCore
import Graphite2D
import GraphiteWindows
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50

private func rect(_ rect: HIToolboxHeaders.Rect) -> GraphiteCore.Rect {
    GraphiteCore.Rect(top: rect.top, left: rect.left, bottom: rect.bottom, right: rect.right)
}

private func rect(_ rect: GraphiteCore.Rect) -> HIToolboxHeaders.Rect {
    HIToolboxHeaders.Rect(top: rect.top, left: rect.left, bottom: rect.bottom, right: rect.right)
}

private func point(_ point: HIToolboxHeaders.Point) -> GraphiteCore.Point {
    GraphiteCore.Point(v: point.v, h: point.h)
}

// MARK: Following the mouse

/// The mouse's next report: a mouse event from the main queue, or, when
/// none comes within a moment, the button's state now. With no host
/// reporting input the button is up, so tracking ends where it began.
private func nextSample(after last: GraphiteCore.Point) -> MouseSample {
    switch HIToolboxPrivate.EventLoop.main.receive(matching: MouseFollowing.eventTypes, timeout: 0.02, pull: true) {
    case .event(let reference):
        return MouseFollowing.sample(of: reference.event, last: last)
    case .timedOut:
        return Hardware.buttons & 1 == 0 ? .released(last) : .moved(last)
    case .quit:
        return .released(last)
    }
}

func followMouse(from start: GraphiteCore.Point, moved: (GraphiteCore.Point) -> Void = { _ in }) -> GraphiteCore.Point {
    var last = start
    return MouseFollowing.follow(from: start, next: {
        let sample = nextSample(after: last)
        switch sample {
        case .moved(let point), .released(let point): last = point
        }
        return sample
    }, moved: moved)
}

/// Whether the mouse leaves a global point before the button comes up. The
/// reports after that are left for whoever follows it next.
func mouseLeaves(_ start: GraphiteCore.Point) -> Bool {
    MouseFollowing.leaves(start) { nextSample(after: start) }
}

/// DragWindow: the window moves as far as the mouse did, if it was let go
/// within the bounds, and is selected unless Command was held.
@c(DragWindow)
public func dragWindow(_ window: OpaquePointer?, _ start: HIToolboxHeaders.Point, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?) {
    guard let model = windowModel(window) else { return }
    let limit = bounds.map { rect($0.pointee) } ?? WindowList.shared.manager.desktopRegion.bounds
    let drag = WindowDrag(window: model.window, start: point(start), limit: limit)
    let end = followMouse(from: point(start))
    drag.end(at: end, select: Hardware.modifiers & 0x0100 == 0)
}

private func grow(_ model: WindowModel, _ start: HIToolboxHeaders.Point, _ limits: UnsafePointer<HIToolboxHeaders.Rect>?) -> WindowGrow {
    let bounds = limits.map { rect($0.pointee) } ?? GraphiteCore.Rect(
        top: Int16(clamping: Int(model.minimumSize.height)), left: Int16(clamping: Int(model.minimumSize.width)),
        bottom: Int16(clamping: Int(model.maximumSize.height)), right: Int16(clamping: Int(model.maximumSize.width)))
    return WindowGrow(window: model.window, start: point(start), limits: bounds)
}

/// GrowWindow: the size the mouse dragged the grow box to, the height in
/// the high word and the width in the low; 0 for no change. The program
/// sizes the window itself.
@c(GrowWindow)
public func growWindow(_ window: OpaquePointer?, _ start: HIToolboxHeaders.Point, _ limits: UnsafePointer<HIToolboxHeaders.Rect>?) -> Int {
    guard let model = windowModel(window) else { return 0 }
    let tracker = grow(model, start, limits)
    return Int(tracker.result(at: followMouse(from: point(start))))
}

/// ResizeWindow: the window takes the size as the mouse drags; whether it
/// changed, and its new content bounds.
@c(ResizeWindow)
public func resizeWindow(_ window: OpaquePointer?, _ start: HIToolboxHeaders.Point, _ limits: UnsafePointer<HIToolboxHeaders.Rect>?,
                         _ output: UnsafeMutablePointer<HIToolboxHeaders.Rect>?) -> UInt8 {
    guard let model = windowModel(window) else { return 0 }
    let tracker = grow(model, start, limits)
    let changed = tracker.end(at: followMouse(from: point(start)))
    output?.pointee = rect(model.window.uncollapsedContentBounds)
    return changed ? 1 : 0
}

/// Whether the button comes up over the box it went down in.
private func track(_ window: OpaquePointer?, _ start: HIToolboxHeaders.Point, _ box: WindowRegion) -> UInt8 {
    guard let model = windowModel(window) else { return 0 }
    return model.window.isTracking(box, at: followMouse(from: point(start))) ? 1 : 0
}

@c(TrackGoAway)
public func trackGoAway(_ window: OpaquePointer?, _ start: HIToolboxHeaders.Point) -> UInt8 { track(window, start, .closeBox) }

/// TrackBox: the parts are inGoAway (6), inZoomIn and inZoomOut (7 and 8),
/// inCollapseBox (11) and inToolbarButton (13).
@c(TrackBox)
public func trackBox(_ window: OpaquePointer?, _ start: HIToolboxHeaders.Point, _ part: Int16) -> UInt8 {
    let box: WindowRegion
    switch part {
    case 6: box = .closeBox
    case 7, 8: box = .zoomBox
    case 11: box = .collapseBox
    case 13: box = .toolbarButton
    default: return 0
    }
    return track(window, start, box)
}

// MARK: Regions

/// A QD region of a Graphite region's rectangles.
func copyRegion(_ region: Region, into output: RgnHandle) {
    SetEmptyRgn(output)
    guard let piece = NewRgn() else { return }
    for var rectangle in region.rectangles.map(rect) {
        RectRgn(piece, &rectangle)
        UnionRgn(output, piece, output)
    }
    DisposeRgn(piece)
}

/// GetWindowRegion: a region of the window, in global coordinates, into
/// the caller's region.
@c(GetWindowRegion)
public func getWindowRegion(_ window: OpaquePointer?, _ code: UInt16, _ output: RgnHandle?) -> Int32 {
    guard let model = windowModel(window) else { return WindowStatus.invalidWindow }
    guard let output else { return parameterError }
    guard let region = WindowRegion(rawValue: code) else { return WindowStatus.regionCodeInvalid }
    copyRegion(model.window.region(region), into: output)
    return noError
}

private enum Desktop {
    /// GetGrayRgn's region, which the Window Manager owns.
    nonisolated(unsafe) static let region: RgnHandle? = NewRgn()
}

/// GetGrayRgn: the desktop, the screens without the menu bar, in global
/// coordinates; the Window Manager's region, brought up to date each call.
@c(GetGrayRgn)
public func getGrayRgn() -> RgnHandle? {
    guard let region = Desktop.region else { return nil }
    copyRegion(WindowList.shared.manager.desktopRegion, into: region)
    return region
}

/// PinRect: a point moved into a rectangle, as (v << 16) | h.
@c(PinRect)
public func pinRect(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ where_: HIToolboxHeaders.Point) -> Int {
    guard let bounds else { return 0 }
    return Int(pinned(point(where_), in: rect(bounds.pointee)))
}

// MARK: HIGeometry

/// The coordinate spaces: kHICoordSpace72DPIGlobal (1) and
/// kHICoordSpaceScreenPixel (2) are global, the screen being at 72 dots an
/// inch; kHICoordSpaceWindow (3) is from the structure's top left.
func coordinateOrigin(of model: WindowModel, space: UInt32) -> (h: Double, v: Double)? {
    switch space {
    case 1, 2: return (0, 0)
    case 3:
        let structure = model.window.structureBounds
        return (Double(structure.left), Double(structure.top))
    default: return nil
    }
}

func hiRect(_ rect: GraphiteCore.Rect, from origin: (h: Double, v: Double)) -> HIRect {
    HIRect(origin: HIPoint(x: ThemeFloat(Double(rect.left) - origin.h), y: ThemeFloat(Double(rect.top) - origin.v)),
           size: HISize(width: ThemeFloat(rect.width), height: ThemeFloat(rect.height)))
}

func quickDrawRect(_ rect: HIRect, from origin: (h: Double, v: Double)) -> GraphiteCore.Rect {
    func coordinate(_ value: Double) -> Int16 { Int16(clamping: Int(value.rounded())) }
    let left = Double(rect.origin.x) + origin.h, top = Double(rect.origin.y) + origin.v
    return GraphiteCore.Rect(top: coordinate(top), left: coordinate(left),
                             bottom: coordinate(top + Double(rect.size.height)), right: coordinate(left + Double(rect.size.width)))
}

@c(HIWindowGetBounds)
public func hiWindowGetBounds(_ window: OpaquePointer?, _ code: UInt16, _ space: UInt32, _ output: UnsafeMutablePointer<HIRect>?) -> Int32 {
    guard let model = windowModel(window) else { return WindowStatus.invalidWindow }
    guard let output, let from = coordinateOrigin(of: model, space: space) else { return parameterError }
    do throws(ToolboxStatus) { output.pointee = hiRect(try model.bounds(of: code), from: from) } catch { return error.status }
    return noError
}

@c(HIWindowSetBounds)
public func hiWindowSetBounds(_ window: OpaquePointer?, _ code: UInt16, _ space: UInt32, _ bounds: UnsafePointer<HIRect>?) -> Int32 {
    guard let model = windowModel(window) else { return WindowStatus.invalidWindow }
    guard let bounds, let from = coordinateOrigin(of: model, space: space) else { return parameterError }
    do throws(ToolboxStatus) { try model.setBounds(quickDrawRect(bounds.pointee, from: from), of: code) } catch { return error.status }
    return noError
}

@c(HIWindowIsInStandardState)
public func hiWindowIsInStandardState(_ window: OpaquePointer?, _ idealSize: UnsafePointer<HISize>?, _ space: UInt32,
                                      _ output: UnsafeMutablePointer<HIRect>?) -> UInt8 {
    guard let model = windowModel(window) else { return 0 }
    if let from = coordinateOrigin(of: model, space: space) { output?.pointee = hiRect(model.window.standardState, from: from) }
    return model.window.isInStandardState ? 1 : 0
}

/// SetWindowAlpha: the window's opacity, from 0 to 1, kept for the host
/// that shows it.
@c(SetWindowAlpha)
public func setWindowAlpha(_ window: OpaquePointer?, _ alpha: ThemeFloat) -> Int32 {
    guard let model = windowModel(window) else { return WindowStatus.invalidWindow }
    guard (0...1).contains(Double(alpha)) else { return parameterError }
    model.alpha = Double(alpha)
    return noError
}

@c(GetWindowAlpha)
public func getWindowAlpha(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<ThemeFloat>?) -> Int32 {
    guard let model = windowModel(window) else { return WindowStatus.invalidWindow }
    guard let output else { return parameterError }
    output.pointee = ThemeFloat(model.alpha)
    return noError
}

/// SetWindowResizeLimits: the smallest and largest content sizes the user
/// may give the window; either may be NULL to leave it.
@c(SetWindowResizeLimits)
public func setWindowResizeLimits(_ window: OpaquePointer?, _ minimum: UnsafePointer<HISize>?, _ maximum: UnsafePointer<HISize>?) -> Int32 {
    guard let model = windowModel(window) else { return WindowStatus.invalidWindow }
    if let minimum { model.minimumSize = (Double(minimum.pointee.width), Double(minimum.pointee.height)) }
    if let maximum { model.maximumSize = (Double(maximum.pointee.width), Double(maximum.pointee.height)) }
    return noError
}

@c(GetWindowResizeLimits)
public func getWindowResizeLimits(_ window: OpaquePointer?, _ minimum: UnsafeMutablePointer<HISize>?,
                                  _ maximum: UnsafeMutablePointer<HISize>?) -> Int32 {
    guard let model = windowModel(window) else { return WindowStatus.invalidWindow }
    minimum?.pointee = HISize(width: ThemeFloat(model.minimumSize.width), height: ThemeFloat(model.minimumSize.height))
    maximum?.pointee = HISize(width: ThemeFloat(model.maximumSize.width), height: ThemeFloat(model.maximumSize.height))
    return noError
}

#endif
