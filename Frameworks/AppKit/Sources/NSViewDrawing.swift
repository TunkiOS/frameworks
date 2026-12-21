#if os(macOS)
import Foundation
import CoreGraphics

/// Draws view trees. Each view is drawn on its own, with a context set up from the matrix that takes its coordinates to those of the surface, so a subview is not limited by its superview's bounds.
enum ViewRenderer {
    /// The view being sent drawRect:, and the rectangle it was asked to draw.
    nonisolated(unsafe) private(set) static var drawing: (view: NSView, dirty: NSRect)?

    /// The matrix from the view's coordinates to those of `base`, or to the window's when `base` is nil. Views map points by an affine map, so three points give it.
    static func transform(of view: NSView, to base: NSView?) -> CGAffineTransform {
        func map(_ point: NSPoint) -> NSPoint {
            if let base { return base.convert(point, from: view) }
            return view.convert(point, to: nil)
        }
        let origin = map(.zero), x = map(NSPoint(x: 1, y: 0)), y = map(NSPoint(x: 0, y: 1))
        return CGAffineTransform(a: x.x - origin.x, b: x.y - origin.y, c: y.x - origin.x, d: y.y - origin.y, tx: origin.x, ty: origin.y)
    }

    /// Whether the rectangle overlaps what the view is drawing now.
    static func needsToDraw(_ rect: NSRect, in view: NSView) -> Bool {
        guard let drawing, drawing.view === view else { return true }
        return drawing.dirty.intersects(rect)
    }

    /// Draws the view and those below it into the CoreGraphics context, whose coordinates are those of `base` (nil for the window's). Only the part inside `region` is drawn.
    static func draw(_ view: NSView, base: NSView?, into cg: CGContext, region: CGRect) {
        guard !view.isHidden else { return }
        let matrix = transform(of: view, to: base)
        cg.saveGState()
        cg.clip(to: region)
        let group = view.alphaValue < 1
        if group {
            cg.setAlpha(max(view.alphaValue, 0))
            cg.beginTransparencyLayer(auxiliaryInfo: nil)
        }
        let determinant = matrix.a * matrix.d - matrix.b * matrix.c
        if determinant != 0, view.bounds.applying(matrix).intersects(region) {
            let dirty = region.applying(matrix.inverted()).intersection(view.bounds)
            if !dirty.isNull, !dirty.isEmpty {
                cg.saveGState()
                cg.concatenate(matrix)
                cg.clip(to: view.bounds)
                send(view, dirty: dirty, into: cg)
                cg.restoreGState()
            }
        }
        for subview in view.subviews { draw(subview, base: base, into: cg, region: region) }
        if group { cg.endTransparencyLayer() }
        cg.restoreGState()
    }

    /// Makes a context for the view current and sends drawRect: to it.
    private static func send(_ view: NSView, dirty: NSRect, into cg: CGContext) {
        let previous = NSGraphicsContext.current
        let outer = drawing
        cg.setFillColor(NSColor.black.cgColor)
        cg.setStrokeColor(NSColor.black.cgColor)
        NSGraphicsContext.current = NSGraphicsContext(cgContext: cg, flipped: view.isFlipped)
        drawing = (view, dirty)
        view.viewWillDraw()
        view.effectiveAppearance.perform(asCurrentDrawingAppearance: { view.draw(dirty) })
        drawing = outer
        NSGraphicsContext.current = previous
    }

    /// Every view from this one down that is not hidden, outer ones first.
    private static func tree(_ view: NSView) -> [NSView] {
        view.isHidden ? [] : [view] + view.subviews.flatMap { tree($0) }
    }

    /// The part of the view that is marked, as a box in the window's coordinates.
    private static func markedBox(_ view: NSView) -> CGRect {
        let dirty = view.drawingDirtyRect.intersection(view.bounds)
        return dirty.isNull || dirty.isEmpty ? .null : dirty.applying(transform(of: view, to: nil))
    }

    /// Paints the window's background and then its views into the backing bitmap, inside the region, given in window coordinates.
    private static func paint(_ window: NSWindow, region: CGRect) {
        guard let cg = window._compatBackingBitmap().makeCGContext() else { return }
        cg.saveGState()
        cg.clip(to: region)
        cg.setBlendMode(.copy)
        cg.setFillColor(window.backgroundColor.cgColor)
        cg.fill(region)
        cg.restoreGState()
        if let content = window.contentView { draw(content, base: nil, into: cg, region: region) }
    }

    /// The whole of the window's content, in window coordinates.
    private static func wholeRegion(_ window: NSWindow) -> CGRect {
        CGRect(origin: .zero, size: window._compatBackingBitmap().size)
    }

    /// Draws the part of a view's window that the request covers: the rectangle of the view (all of it for nil), limited to what is marked when `onlyMarked` is set, and clears the marks of what was drawn.
    static func display(_ view: NSView, rect: NSRect?, onlyMarked: Bool) {
        guard let window = view.window else { return }
        let stale = window.backingIsStale
        let views = tree(view)
        var region: CGRect
        if stale {
            region = wholeRegion(window)
        } else if onlyMarked {
            region = views.filter { $0.needsDisplay }.reduce(CGRect.null) { $0.union(markedBox($1)) }
            if let rect { region = region.intersection(rect.intersection(view.bounds).applying(transform(of: view, to: nil))) }
        } else {
            let part = (rect ?? view.bounds).intersection(view.bounds)
            region = part.isNull ? .null : part.applying(transform(of: view, to: nil))
        }
        if !region.isNull, !region.isEmpty {
            // Whole pixels, so that a redraw of part of the bitmap meets what is around it.
            let scale = window.backingScaleFactor
            region = region.applying(CGAffineTransform(scaleX: scale, y: scale)).integral
                .applying(CGAffineTransform(scaleX: 1 / scale, y: 1 / scale))
            window.backingIsStale = false
            paint(window, region: region)
        }
        for marked in views where marked.needsDisplay {
            let box = markedBox(marked)
            if box.isNull || region.insetBy(dx: -0.5, dy: -0.5).contains(box) { marked.clearDisplayMark() }
        }
    }

    /// Brings the backing bitmap of a window up to date whether it is visible or not.
    static func render(_ window: NSWindow) {
        if let content = window.contentView {
            content.layoutSubtreeIfNeeded()
            display(content, rect: nil, onlyMarked: true)
        } else if window.backingIsStale {
            window.backingIsStale = false
            paint(window, region: wholeRegion(window))
        }
    }
}

@objc(NSViewDrawing) @implementation
extension NSView {
    /// Draws part of the view if the window is visible.
    @objc(displayRect:) func display(_ rect: NSRect) {
        guard window?.isVisible == true else { return }
        layoutSubtreeIfNeeded()
        ViewRenderer.display(self, rect: rect, onlyMarked: false)
    }

    /// Draws the marked part of the view inside the rectangle if the window is visible.
    @objc(displayIfNeededInRect:) func displayIfNeeded(_ rect: NSRect) {
        guard window?.isVisible == true else { return }
        layoutSubtreeIfNeeded()
        ViewRenderer.display(self, rect: rect, onlyMarked: true)
    }

    /// Whether the view is in a window.
    @objc var canDraw: Bool { window != nil }

    /// The bounds cut to what the ancestors' bounds cover.
    @objc var visibleRect: NSRect {
        var rect = bounds
        if let superview { rect = rect.intersection(convert(superview.visibleRect, from: superview)) }
        return rect.isNull ? .zero : rect
    }

    /// Whether the rectangle is part of what is being drawn.
    @objc(needsToDrawRect:) func needsToDraw(_ rect: NSRect) -> Bool { ViewRenderer.needsToDraw(rect, in: self) }

    /// Makes a context over the window's bitmap current, set up for this view.
    @objc func lockFocus() {
        guard let window, let cg = window._compatBackingBitmap().makeCGContext() else { return }
        NSGraphicsContext.saveGraphicsState()
        let context = NSGraphicsContext(cgContext: cg, flipped: isFlipped)
        NSGraphicsContext.current = context
        context.saveGraphicsState()
        cg.concatenate(ViewRenderer.transform(of: self, to: nil))
        cg.clip(to: bounds)
    }

    /// Ends what lockFocus began.
    @objc func unlockFocus() {
        guard window != nil else { return }
        NSGraphicsContext.current?.restoreGraphicsState()
        NSGraphicsContext.restoreGraphicsState()
    }

    /// A bitmap for the rectangle at the window's scale.
    @objc(bitmapImageRepForCachingDisplayInRect:) func bitmapImageRepForCachingDisplay(in rect: NSRect) -> NSBitmapImageRep? {
        guard rect.width > 0, rect.height > 0 else { return nil }
        let scale = window?.backingScaleFactor ?? NSScreen.main?.backingScaleFactor ?? 1
        guard let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int((rect.width * scale).rounded(.up)),
                                            pixelsHigh: Int((rect.height * scale).rounded(.up)), bitsPerSample: 8, samplesPerPixel: 4,
                                            hasAlpha: true, isPlanar: false,
                                            colorSpaceName: NSColorSpaceName(rawValue: "NSCalibratedRGBColorSpace"),
                                            bytesPerRow: 0, bitsPerPixel: 0) else { return nil }
        bitmap.spaceOverride = CGColorSpace(name: CGColorSpace.sRGB)
        bitmap.isOpaque = false
        bitmap.size = rect.size
        return bitmap
    }

    /// Draws the rectangle of the view and the views below it into the bitmap.
    @objc(cacheDisplayInRect:toBitmapImageRep:) func cacheDisplay(in rect: NSRect, to bitmapImageRep: NSBitmapImageRep) {
        guard rect.width > 0, rect.height > 0, let cg = bitmapImageRep.makeCGContext() else { return }
        let size = bitmapImageRep.size
        layoutSubtreeIfNeeded()
        cg.saveGState()
        cg.clear(CGRect(origin: .zero, size: size))
        if isFlipped {
            cg.translateBy(x: 0, y: size.height)
            cg.scaleBy(x: 1, y: -1)
        }
        cg.scaleBy(x: size.width / rect.width, y: size.height / rect.height)
        cg.translateBy(x: -rect.minX, y: -rect.minY)
        ViewRenderer.draw(self, base: self, into: cg, region: rect)
        cg.restoreGState()
    }
}
#endif
