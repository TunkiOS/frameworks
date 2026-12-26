// A window's content in the 32-bit HIToolbox, off Apple platforms: what it
// is erased with (a color, a pattern or the program's own procedure) and
// scrolling it. HIToolboxPrivate's WindowContent has the rules.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import Graphite2D
import GraphiteWindows
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50
private let memoryFullError: Int32 = -108

/// The device, the port to paint in, the window, the region to paint, the
/// one left to the system, and the program's reference.
private typealias PaintProcedure = @convention(c) (GDHandle?, CGrafPtr?, OpaquePointer?, RgnHandle?, RgnHandle?, UnsafeMutableRawPointer?) -> Int32

private func with(_ window: OpaquePointer?, _ body: (WindowModel) -> Int32) -> Int32 {
    guard let found = windowModel(window) else { return WindowStatus.invalidWindow }
    return body(found)
}

/// Runs a call with a window's port current and clipped to a region, and
/// the port as it was afterwards.
private func inPort(_ port: CGrafPtr, clippedTo region: RgnHandle?, _ body: () -> Void) {
    var previous: GrafPtr?
    GetPort(&previous)
    SetPort(port)
    let clip = NewRgn()
    GetClip(clip)
    if let region { SetClip(region) }
    body()
    if let clip {
        SetClip(clip)
        DisposeRgn(clip)
    }
    if let previous { SetPort(previous) }
}

// MARK: Erasing

/// The content pattern a window is erased with, if one was set.
func contentPattern(of model: WindowModel) -> PixPatHandle? {
    model.content.usesPattern ? PixPatHandle(bitPattern: model.content.pattern) : nil
}

/// Frees the window's copy of its content pattern as the window goes.
func disposeContentPattern(of model: WindowModel) {
    if let pattern = PixPatHandle(bitPattern: model.content.pattern) { DisposePixPat(pattern) }
    model.content = WindowContent()
}

/// Fills a region with the content pattern or color. The port's own
/// background stays as it is.
private func eraseBySystem(_ model: WindowModel, _ region: RgnHandle, in port: CGrafPtr) {
    inPort(port, clippedTo: region) {
        if let pattern = contentPattern(of: model) { return FillCRgn(region, pattern) }
        let content = model.relations.contentColor
        var color = HIToolboxHeaders.RGBColor(red: content.red, green: content.green, blue: content.blue)
        var previous = HIToolboxHeaders.RGBColor()
        var solid = HIToolboxHeaders.Pattern(pat: (255, 255, 255, 255, 255, 255, 255, 255))
        GetForeColor(&previous)
        RGBForeColor(&color)
        FillRgn(region, &solid)
        RGBForeColor(&previous)
    }
}

/// Erases part of a window's content, in local coordinates: with the
/// program's paint procedure, and then what it left, or all of it without
/// one, with the content pattern or color.
func eraseContent(of model: WindowModel, _ area: Region) {
    guard let port = windowPort(model), let asked = NewRgn() else { return }
    defer { DisposeRgn(asked) }
    let exposed = area.intersection(Region(rect: model.portBounds))
    guard !exposed.isEmpty else { return }
    copyRegion(exposed, into: asked)
    guard let address = UnsafeRawPointer(bitPattern: model.content.paintProcedure), let left = NewRgn() else {
        return eraseBySystem(model, asked, in: port)
    }
    defer { DisposeRgn(left) }
    let procedure = unsafeBitCast(address, to: PaintProcedure.self)
    let window = windowPointer(model)
    var status = noError
    inPort(port, clippedTo: nil) {
        status = procedure(GetMainDevice(), port, window, asked, left, UnsafeMutableRawPointer(bitPattern: model.content.paintReference))
    }
    // The procedure may have disposed of the window.
    guard windowModel(window) === model else { return }
    guard let rest = NewRgn() else { return }
    defer { DisposeRgn(rest) }
    copyRegion(WindowContent.systemRegion(asked: region(of: asked), status: status, left: region(of: left)), into: rest)
    eraseBySystem(model, rest, in: port)
}

/// SetWindowContentPattern: the window's own copy of the pattern. NULL goes
/// back to the content color, which is our choice.
@c(SetWindowContentPattern)
public func setWindowContentPattern(_ window: OpaquePointer?, _ pattern: PixPatHandle?) -> Int32 {
    with(window) { found in
        guard let pattern else {
            found.content.usesPattern = false
            return noError
        }
        if found.content.pattern == 0 { found.content.pattern = UInt(bitPattern: NewPixPat()) }
        guard let copy = PixPatHandle(bitPattern: found.content.pattern) else { return memoryFullError }
        CopyPixPat(pattern, copy)
        found.content.usesPattern = true
        return noError
    }
}

/// GetWindowContentPattern: copies the pattern into the program's, which is
/// left alone when the window has none.
@c(GetWindowContentPattern)
public func getWindowContentPattern(_ window: OpaquePointer?, _ output: PixPatHandle?) -> Int32 {
    with(window) { found in
        guard let output else { return parameterError }
        if let pattern = contentPattern(of: found) { CopyPixPat(pattern, output) }
        return noError
    }
}

/// InstallWindowContentPaintProc: the procedure that erases the content
/// when PaintOne or PaintBehind exposes it. NULL removes it.
@c(InstallWindowContentPaintProc)
public func installWindowContentPaintProc(_ window: OpaquePointer?, _ procedure: UnsafeRawPointer?, _ options: UInt32,
                                          _ reference: UnsafeMutableRawPointer?) -> Int32 {
    with(window) { found in
        found.content.paintProcedure = UInt(bitPattern: procedure)
        found.content.paintReference = UInt(bitPattern: reference)
        return noError
    }
}

// MARK: Scrolling

/// Moves the pixels of a rectangle, those in the region if one is given.
/// QD's ScrollRect erases the part uncovered to the port's background,
/// whether or not kScrollWindowEraseToPortBackground (2) asks for it.
private func scroll(_ model: WindowModel, _ bounds: HIToolboxHeaders.Rect, within region: RgnHandle?, _ h: Int16, _ v: Int16,
                    _ options: UInt32, _ exposed: RgnHandle?) -> Int32 {
    guard let port = windowPort(model), let uncovered = NewRgn() else { return memoryFullError }
    defer { DisposeRgn(uncovered) }
    inPort(port, clippedTo: nil) {
        if let region, let clip = NewRgn() {
            GetClip(clip)
            SectRgn(clip, region, clip)
            SetClip(clip)
            DisposeRgn(clip)
        }
        var bounds = bounds
        ScrollRect(&bounds, h, v, uncovered)
    }
    if WindowContent.scrollingInvalidates(options: options, givesRegion: exposed != nil) {
        _ = invalWindowRgn(windowPointer(model), uncovered)
    }
    if let exposed { CopyRgn(uncovered, exposed) }
    return noError
}

@c(ScrollWindowRect)
public func scrollWindowRect(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ h: Int16, _ v: Int16,
                             _ options: UInt32, _ exposed: RgnHandle?) -> Int32 {
    with(window) { found in
        guard let bounds = bounds?.pointee else { return parameterError }
        return scroll(found, bounds, within: nil, h, v, options, exposed)
    }
}

/// ScrollWindowRegion: ScrollWindowRect for a region; pixels outside it
/// neither move nor change.
@c(ScrollWindowRegion)
public func scrollWindowRegion(_ window: OpaquePointer?, _ area: RgnHandle?, _ h: Int16, _ v: Int16,
                               _ options: UInt32, _ exposed: RgnHandle?) -> Int32 {
    with(window) { found in
        guard let area else { return parameterError }
        let bounds = region(of: area).bounds
        return scroll(found, HIToolboxHeaders.Rect(top: bounds.top, left: bounds.left, bottom: bounds.bottom, right: bounds.right),
                      within: area, h, v, options, exposed)
    }
}

// MARK: References

/// CloneWindow: the older name of RetainWindow.
@c(CloneWindow)
public func cloneWindow(_ window: OpaquePointer?) -> Int32 { retainWindow(window) }
#endif
