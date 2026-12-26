// The HIView calls of the 32-bit HIToolbox, off Apple platforms, that say
// what is to be drawn again, and drawing it. HIToolboxPrivate's ViewDisplay
// keeps what is marked. A compositing window is drawn as the event loop is
// about to wait, by the toolbox, so a program gets no update events for it.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import Graphite2D
import GraphiteControls
import GraphiteViews
import GraphiteWindows
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50
private let memoryFullError: Int32 = -108

private var registry: ControlRegistry { .shared }

private func with(_ view: OpaquePointer?, _ body: (ControlModel) -> Int32) -> Int32 {
    guard let found = controlModel(view) else { return ViewStatus.noView }
    placeViews(ofWindow: found.window)
    return body(found)
}

/// A rectangle of a view's own coordinates in its window's content.
private func contentRect(_ rect: HIRect, of view: ControlModel) -> GraphiteCore.Rect {
    let corner = registry.contentPoint(.zero, of: view)
    return ViewRect(x: Double(rect.origin.x), y: Double(rect.origin.y), width: Double(rect.size.width), height: Double(rect.size.height))
        .pixels.offsetBy(dh: corner.h, dv: corner.v)
}

// MARK: Drawing

/// Draws a compositing window's marked views, or those in the part of it a
/// view is in, with what the window itself has to have drawn.
private func render(_ owner: WindowModel, within limit: Region? = nil) {
    guard registry.isCompositing(owner.address), owner.window.isVisible else { return }
    placeViews(ofWindow: owner.address)
    let origin = owner.window.uncollapsedContentBounds
    var exposed = owner.window.updateRegion.intersection(Region(rect: owner.portBounds.offsetBy(dh: origin.left, dv: origin.top)))
    if let limit { exposed = exposed.intersection(limit.offsetBy(dh: origin.left, dv: origin.top)) }
    let marked = registry.takeInvalid(of: owner.address, within: limit)
    owner.window.validate(limit == nil ? owner.window.updateRegion : exposed)
    let area = marked.union(exposed.offsetBy(dh: 0 &- origin.left, dv: 0 &- origin.top)).intersection(Region(rect: owner.portBounds))
    guard !area.isEmpty else { return }
    eraseContent(of: owner, area)
    drawViews(in: area, of: owner)
}

/// Draws the compositing windows that need it.
func renderCompositingWindows() {
    for owner in WindowList.shared.ordered where windowModel(windowPointer(owner)) === owner { render(owner) }
}

@c(HIViewRender)
public func renderView(_ view: OpaquePointer?) -> Int32 {
    with(view) { found in
        guard let owner = windowModel(OpaquePointer(bitPattern: found.window)), found.control.isVisibleInHierarchy,
              registry.isDrawingEnabled(found) else { return noError }
        if registry.isCompositing(owner.address) {
            render(owner, within: Region(rect: found.control.bounds))
        } else {
            // The view and all in it, whether or not it needs it.
            redrawControl(found)
        }
        return noError
    }
}

// MARK: Marking

@c(HIViewGetNeedsDisplay)
public func viewNeedsDisplay(_ view: OpaquePointer?) -> UInt8 {
    controlModel(view).map(registry.needsDisplay) == true ? 1 : 0
}

@c(HIViewSetNeedsDisplay)
public func setViewNeedsDisplay(_ view: OpaquePointer?, _ needs: UInt8) -> Int32 {
    with(view) { found in
        registry.setNeedsDisplay(needs != 0, in: Region(rect: found.control.bounds), of: found)
        return noError
    }
}

@c(HIViewSetNeedsDisplayInRect)
public func setViewNeedsDisplay(_ view: OpaquePointer?, in rect: UnsafePointer<HIRect>?, _ needs: UInt8) -> Int32 {
    with(view) { found in
        guard let rect else { return parameterError }
        registry.setNeedsDisplay(needs != 0, in: Region(rect: contentRect(rect.pointee, of: found)), of: found)
        return noError
    }
}

@c(HIViewSetNeedsDisplayInRegion)
public func setViewNeedsDisplay(_ view: OpaquePointer?, inRegion handle: RgnHandle?, _ needs: UInt8) -> Int32 {
    with(view) { found in
        guard let handle else { return parameterError }
        let corner = contentRect(HIRect(), of: found).topLeft
        registry.setNeedsDisplay(needs != 0, in: region(of: handle).offsetBy(dh: corner.h, dv: corner.v), of: found)
        return noError
    }
}

/// HIViewReshapeStructure: a view's structure is always its bounds here, so
/// there is only the drawing to do.
@c(HIViewReshapeStructure)
public func reshapeViewStructure(_ view: OpaquePointer?) -> Int32 { setViewNeedsDisplay(view, 1) }

/// HIViewRegionChanged: nothing is kept that goes by a view's regions.
@c(HIViewRegionChanged)
public func viewRegionChanged(_ view: OpaquePointer?, _ part: Int16) -> Int32 { with(view) { _ in noError } }

/// HIViewScrollRect: moves the pixels of part of a view, or of all of it for
/// NULL, and marks what that uncovers.
@c(HIViewScrollRect)
public func scrollView(_ view: OpaquePointer?, _ rect: UnsafePointer<HIRect>?, _ dx: ThemeFloat, _ dy: ThemeFloat) -> Int32 {
    with(view) { found in
        guard let window = OpaquePointer(bitPattern: found.window) else { return noError }
        let bounds = found.control.bounds
        let asked = rect.map { contentRect($0.pointee, of: found) } ?? bounds
        let area = Region(rect: asked).intersection(Region(rect: bounds)).bounds
        guard !area.isEmpty else { return noError }
        guard let uncovered = NewRgn() else { return memoryFullError }
        defer { DisposeRgn(uncovered) }
        var scrolled = HIToolboxHeaders.Rect(top: area.top, left: area.left, bottom: area.bottom, right: area.right)
        let distance = ViewRect(x: Double(dx), y: Double(dy), width: 0, height: 0).pixels.topLeft
        let status = scrollWindowRect(window, &scrolled, distance.h, distance.v, 0, uncovered)
        guard status == noError else { return status }
        if registry.isCompositing(found.window) {
            registry.setNeedsDisplay(true, in: region(of: uncovered), of: found)
            return noError
        }
        return invalWindowRgn(window, uncovered)
    }
}
#endif
