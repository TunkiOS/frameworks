// Window classes and their attributes, window numbers, changed features,
// and the settings the window server keeps on Mac OS X, in the 32-bit
// HIToolbox off Apple platforms: thin exports over HIToolboxPrivate's
// WindowSettings.swift and GraphiteWindows' class attributes. Also the
// classic visible-region and painting calls, which have nothing to do
// where Graphite keeps every window's visible region itself.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteCore
import Graphite2D
import GraphiteWindows
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50

private var list: WindowList { WindowList.shared }

private func with(_ window: OpaquePointer?, _ body: (WindowModel) -> Int32) -> Int32 {
    guard let found = windowModel(window) else { return WindowStatus.invalidWindow }
    return body(found)
}

private func status(_ body: () throws(ToolboxStatus) -> Void) -> Int32 {
    do { try body() } catch { return error.status }
    return noError
}

// MARK: Classes and attributes

@c(SetWindowClass)
public func setWindowClass(_ window: OpaquePointer?, _ windowClass: UInt32) -> Int32 {
    with(window) { found in status { () throws(ToolboxStatus) in try found.setClass(windowClass) } }
}

@c(HIWindowChangeClass)
public func hiWindowChangeClass(_ window: OpaquePointer?, _ windowClass: UInt32) -> Int32 {
    with(window) { found in status { () throws(ToolboxStatus) in try found.changeClass(windowClass) } }
}

@c(GetAvailableWindowAttributes)
public func getAvailableWindowAttributes(_ windowClass: UInt32) -> UInt32 {
    GraphiteWindows.WindowClass(rawValue: windowClass)?.availableAttributes.rawValue ?? 0
}

/// The attribute as a kHIWindowBit number: the 32 of WindowAttributes,
/// then the two above them (kHIWindowBitDoesNotHide and
/// kHIWindowBitAutoViewDragTracking), which every class can have.
@c(HIWindowIsAttributeAvailable)
public func hiWindowIsAttributeAvailable(_ windowClass: UInt32, _ attribute: Int32) -> UInt8 {
    guard let known = GraphiteWindows.WindowClass(rawValue: windowClass) else { return 0 }
    switch attribute {
    case 1...32:
        return known.availableAttributes.contains(GraphiteWindows.WindowAttributes(rawValue: 1 << UInt32(attribute - 1))) ? 1 : 0
    case 33, 34:
        return 1
    default:
        return 0
    }
}

@c(HIWindowChangeFeatures)
public func hiWindowChangeFeatures(_ window: OpaquePointer?, _ set: UInt64, _ clear: UInt64) -> Int32 {
    with(window) { found in
        found.settings.changeFeatures(add: set, remove: clear)
        return noError
    }
}

// MARK: Numbers and availability

@c(HIWindowGetCGWindowID)
public func hiWindowGetCGWindowID(_ window: OpaquePointer?) -> UInt32 {
    windowModel(window).map { list.number(of: $0) } ?? 0
}

@c(HIWindowFromCGWindowID)
public func hiWindowFromCGWindowID(_ number: UInt32) -> OpaquePointer? {
    windowPointer(list.window(numbered: number))
}

@c(HIWindowChangeAvailability)
public func hiWindowChangeAvailability(_ window: OpaquePointer?, _ set: UInt32, _ clear: UInt32) -> Int32 {
    with(window) { found in
        found.settings.changeAvailability(add: set, remove: clear)
        return noError
    }
}

@c(HIWindowGetAvailability)
public func hiWindowGetAvailability(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    with(window) { found in
        guard let output else { return parameterError }
        output.pointee = found.settings.availability
        return noError
    }
}

// MARK: The buffer and the frame

/// One pixel to the point: every window here is unscaled.
@c(HIWindowGetScaleMode)
public func hiWindowGetScaleMode(_ window: OpaquePointer?, _ mode: UnsafeMutablePointer<UInt32>?,
                                 _ factor: UnsafeMutableRawPointer?) -> Int32 {
    with(window) { _ in
        mode?.pointee = 0
        factor?.storeBytes(of: CGFloat(1), as: CGFloat.self)
        return noError
    }
}

@c(HIWindowGetSharingType)
public func hiWindowGetSharingType(_ window: OpaquePointer?) -> UInt32 {
    windowModel(window)?.settings.sharing.rawValue ?? 0
}

@c(HIWindowSetSharingType)
public func hiWindowSetSharingType(_ window: OpaquePointer?, _ type: UInt32) -> Int32 {
    with(window) { found in
        guard let sharing = WindowSharing(rawValue: type) else { return parameterError }
        found.settings.sharing = sharing
        return noError
    }
}

/// The buffer is in main memory, whatever the preference.
@c(HIWindowGetBackingLocation)
public func hiWindowGetBackingLocation(_ window: OpaquePointer?, _ preferred: UnsafeMutablePointer<UInt32>?) -> UInt32 {
    guard let found = windowModel(window) else { return 0 }
    preferred?.pointee = found.settings.backingLocation.rawValue
    return WindowBackingLocation.mainMemory.rawValue
}

@c(HIWindowSetBackingLocation)
public func hiWindowSetBackingLocation(_ window: OpaquePointer?, _ location: UInt32) -> Int32 {
    with(window) { found in
        guard let preference = WindowBackingLocation(rawValue: location) else { return parameterError }
        found.settings.backingLocation = preference
        return noError
    }
}

@c(HIWindowGetContentBorderThickness)
public func hiWindowGetContentBorderThickness(_ window: OpaquePointer?) -> HIContentBorderMetrics {
    let border = windowModel(window)?.settings.contentBorder ?? ContentBorder()
    return HIContentBorderMetrics(top: .init(border.top), left: .init(border.left),
                                  bottom: .init(border.bottom), right: .init(border.right))
}

@c(HIWindowSetContentBorderThickness)
public func hiWindowSetContentBorderThickness(_ window: OpaquePointer?, _ metrics: UnsafePointer<HIContentBorderMetrics>?) -> Int32 {
    with(window) { found in
        guard let metrics else { return parameterError }
        let border = ContentBorder(top: Double(metrics.pointee.top), left: Double(metrics.pointee.left),
                                   bottom: Double(metrics.pointee.bottom), right: Double(metrics.pointee.right))
        guard border.isValid else { return parameterError }
        found.settings.contentBorder = border
        return noError
    }
}

/// No shadow is drawn, so there is none to work out again.
@c(HIWindowInvalidateShadow)
public func hiWindowInvalidateShadow(_ window: OpaquePointer?) -> Int32 {
    with(window) { _ in noError }
}

/// No widget is pressed outside DragWindow, TrackBox and TrackGoAway,
/// which answer for themselves.
@c(GetWindowWidgetHilite)
public func getWindowWidgetHilite(_ window: OpaquePointer?, _ hilite: UnsafeMutablePointer<Int16>?) -> Int32 {
    with(window) { _ in
        guard let hilite else { return parameterError }
        hilite.pointee = 0
        return noError
    }
}

/// The frame isn't drawn here, so it has no drag highlight to show.
@c(HiliteWindowFrameForDrag)
public func hiliteWindowFrameForDrag(_ window: OpaquePointer?, _ hilited: UInt8) -> Int32 {
    with(window) { _ in noError }
}

/// The one screen: every window is most on it.
@c(GetWindowGreatestAreaDevice)
public func getWindowGreatestAreaDevice(_ window: OpaquePointer?, _ region: UInt16, _ device: UnsafeMutablePointer<GDHandle?>?,
                                        _ bounds: UnsafeMutablePointer<HIToolboxHeaders.Rect>?) -> Int32 {
    with(window) { _ in
        let main = GetMainDevice()
        device?.pointee = main
        if let bounds, let record = main?.pointee {
            bounds.pointee = record.pointee.gdRect
        }
        return noError
    }
}

// MARK: The window picture

@c(SetWindowPic)
public func setWindowPic(_ window: OpaquePointer?, _ picture: PicHandle?) {
    windowModel(window)?.settings.picture = picture.map { UInt(bitPattern: $0) } ?? 0
}

@c(GetWindowPic)
public func getWindowPic(_ window: OpaquePointer?) -> PicHandle? {
    windowModel(window).flatMap { PicHandle(bitPattern: $0.settings.picture) }
}

// MARK: Visible regions and painting

/// Graphite works out every window's visible region whenever a window
/// moves, shows, hides or changes order, so there is nothing to do.
@c(CalcVis)
public func calcVis(_ window: OpaquePointer?) {}

@c(CalcVisBehind)
public func calcVisBehind(_ window: OpaquePointer?, _ clobbered: RgnHandle?) {}

/// Like Mac OS X, which does nothing here.
@c(ClipAbove)
public func clipAbove(_ window: OpaquePointer?) {}

/// The frame draws the grow box with the rest of itself.
@c(DrawGrowIcon)
public func drawGrowIcon(_ window: OpaquePointer?) {}

/// The part of the clobbered region, in global coordinates, that the
/// window's content has: erased, and added to what the window must draw.
private func repaint(_ model: WindowModel, _ clobbered: Region) {
    let content = model.window.contentBounds
    let local = clobbered.offsetBy(dh: -content.left, dv: -content.top)
    eraseContent(of: model, local)
    guard windowModel(windowPointer(model)) === model else { return }
    for piece in local.rectangles { model.invalidateContent(piece) }
}

@c(PaintOne)
public func paintOne(_ window: OpaquePointer?, _ clobbered: RgnHandle?) {
    guard let found = windowModel(window), let clobbered else { return }
    repaint(found, region(of: clobbered))
}

/// The window and every one behind it.
@c(PaintBehind)
public func paintBehind(_ window: OpaquePointer?, _ clobbered: RgnHandle?) {
    guard let clobbered else { return }
    let area = region(of: clobbered)
    let windows = list.manager.windows
    let start = windowModel(window).flatMap { found in windows.firstIndex { $0 === found.window } } ?? 0
    for each in windows[start...] where each.isVisible {
        if let model = list.model(of: each) { repaint(model, area) }
    }
}
#endif
