#if os(macOS)
import Foundation
import AppKitPrivate
import CoreGraphics

/// Fills the rectangle in the current fill color, combining it with what is there as the operation says.
func graphicsFill(_ rect: NSRect, operation: NSCompositingOperation) {
    guard let context = NSGraphicsContext.current else { return }
    let cg = context.cgContext
    cg.saveGState()
    cg.setBlendMode(blendMode(for: operation))
    cg.fill(rect)
    cg.restoreGState()
}

/// Fills the rectangles in the current fill color, or each in its own color, which is then left set as with NSColor's set.
private func graphicsFill(_ rects: UnsafePointer<NSRect>, _ count: Int, colors: [NSColor]? = nil, operation: NSCompositingOperation) {
    guard count > 0 else { return }
    for index in 0..<count {
        if let colors { colors[index].setFill() }
        graphicsFill(rects[index], operation: operation)
    }
}

/// Draws a frame of the width inside the rectangle: the top and bottom edges, then the sides between them, so no pixel is covered twice.
private func graphicsFrame(_ rect: NSRect, width: CGFloat, operation: NSCompositingOperation) {
    guard width > 0, rect.width > 0, rect.height > 0 else { return }
    let w = min(width, rect.width / 2), h = min(width, rect.height / 2)
    graphicsFill(NSRect(x: rect.minX, y: rect.minY, width: rect.width, height: h), operation: operation)
    graphicsFill(NSRect(x: rect.minX, y: rect.maxY - h, width: rect.width, height: h), operation: operation)
    graphicsFill(NSRect(x: rect.minX, y: rect.minY + h, width: w, height: max(rect.height - 2 * h, 0)), operation: operation)
    graphicsFill(NSRect(x: rect.maxX - w, y: rect.minY + h, width: w, height: max(rect.height - 2 * h, 0)), operation: operation)
}

/// Intersects the clip of the current context with the union of the rectangles.
private func graphicsClip(_ rects: UnsafePointer<NSRect>, _ count: Int) {
    guard let context = NSGraphicsContext.current, count > 0 else { return }
    context.cgContext.clip(to: Array(UnsafeBufferPointer(start: rects, count: count)))
}

/// Fills the rectangle, replacing what is there.
@c @implementation
public func NSRectFill(_ rect: NSRect) { graphicsFill(rect, operation: .copy) }

/// Fills the rectangle in the operation.
@c @implementation
public func NSRectFillUsingOperation(_ rect: NSRect, _ op: NSCompositingOperation) { graphicsFill(rect, operation: op) }

/// Fills each rectangle, replacing what is there.
@c @implementation
public func NSRectFillList(_ rects: UnsafePointer<NSRect>, _ count: Int) { graphicsFill(rects, count, operation: .copy) }

/// Fills each rectangle in the operation.
@c @implementation
public func NSRectFillListUsingOperation(_ rects: UnsafePointer<NSRect>, _ count: Int, _ op: NSCompositingOperation) {
    graphicsFill(rects, count, operation: op)
}

/// Fills each rectangle with the color of the same index.
@_cdecl("NSRectFillListWithColors") @implementation
public func NSRectFillListWithColors(_ rects: UnsafePointer<NSRect>, _ colors: UnsafePointer<NSColor>, _ count: Int) {
    guard count > 0 else { return }
    graphicsFill(rects, count, colors: Array(UnsafeBufferPointer(start: colors, count: count)), operation: .copy)
}

/// Fills each rectangle with the color of the same index in the operation.
@_cdecl("NSRectFillListWithColorsUsingOperation") @implementation
public func NSRectFillListWithColorsUsingOperation(_ rects: UnsafePointer<NSRect>, _ colors: UnsafePointer<NSColor>, _ count: Int, _ op: NSCompositingOperation) {
    guard count > 0 else { return }
    graphicsFill(rects, count, colors: Array(UnsafeBufferPointer(start: colors, count: count)), operation: op)
}

/// Fills each rectangle with the gray of the same index.
@c @implementation
public func NSRectFillListWithGrays(_ rects: UnsafePointer<NSRect>, _ grays: UnsafePointer<CGFloat>, _ count: Int) {
    guard count > 0 else { return }
    graphicsFill(rects, count, colors: (0..<count).map { NSColor(deviceWhite: grays[$0], alpha: 1) }, operation: .copy)
}

/// Clips to the rectangle.
@c @implementation
public func NSRectClip(_ rect: NSRect) { NSGraphicsContext.current?.cgContext.clip(to: rect) }

/// Clips to the union of the rectangles.
@c @implementation
public func NSRectClipList(_ rects: UnsafePointer<NSRect>, _ count: Int) { graphicsClip(rects, count) }

/// Draws a one point frame.
@c @implementation
public func NSFrameRect(_ rect: NSRect) { graphicsFrame(rect, width: 1, operation: .copy) }

/// Draws a frame of the width.
@c @implementation
public func NSFrameRectWithWidth(_ rect: NSRect, _ frameWidth: CGFloat) { graphicsFrame(rect, width: frameWidth, operation: .copy) }

/// Draws a frame of the width in the operation.
@c @implementation
public func NSFrameRectWithWidthUsingOperation(_ rect: NSRect, _ frameWidth: CGFloat, _ op: NSCompositingOperation) {
    graphicsFrame(rect, width: frameWidth, operation: op)
}

/// Fills the rectangle with white.
@c @implementation
public func NSEraseRect(_ rect: NSRect) {
    guard let context = NSGraphicsContext.current else { return }
    let cg = context.cgContext
    cg.saveGState()
    cg.setFillColor(NSColor.white.cgColor)
    cg.setBlendMode(.copy)
    cg.fill(rect)
    cg.restoreGState()
}

/// Fills the rectangle with the window background color.
@c @implementation
public func NSDrawWindowBackground(_ rect: NSRect) {
    guard let context = NSGraphicsContext.current else { return }
    let cg = context.cgContext
    cg.saveGState()
    cg.setFillColor(NSColor.windowBackgroundColor.cgColor)
    cg.setBlendMode(.copy)
    cg.fill(rect)
    cg.restoreGState()
}

// The system's Swift overlay shows the functions above as methods of rectangles.

extension CGRect {
    /// Fills the rectangle with the current fill color, combining it as the operation says; source over unless the context says otherwise.
    public func fill(using operation: NSCompositingOperation = NSGraphicsContext.current?.compositingOperation ?? .sourceOver) {
        graphicsFill(self, operation: operation)
    }

    /// Draws a frame of the width just inside the rectangle in the current fill color.
    public func frame(withWidth width: CGFloat = 1.0, using operation: NSCompositingOperation = NSGraphicsContext.current?.compositingOperation ?? .sourceOver) {
        graphicsFrame(self, width: width, operation: operation)
    }

    /// Intersects the current clip with the rectangle.
    public func clip() { NSRectClip(self) }
}

// The depth functions are declared in the header with the Swift names the
// SDK gives them (properties of the depth), which an implementation written in
// Swift cannot take; NSGraphicsDepth.m defines them over these.

/// The depth nearest the color space and bits per sample asked for; writes whether it is exact.
@_cdecl("_AppKitBestDepth")
public func appKitBestDepth(_ colorSpace: UnsafePointer<CChar>, _ bitsPerSample: Int, _ exact: UnsafeMutablePointer<Bool>?) -> Int32 {
    let best = WindowDepth.best(colorSpaceName: String(cString: colorSpace), bitsPerSample: bitsPerSample)
    exact?.pointee = best.exact
    return best.depth
}

/// The depth's color space as a number: 0 black, 1 white, 2 RGB, or -1 for none.
@_cdecl("_AppKitDepthColorSpace")
public func appKitDepthColorSpace(_ depth: Int32) -> Int32 {
    switch WindowDepth.colorSpaceName(depth) {
    case "NSCalibratedBlackColorSpace": return 0
    case "NSCalibratedWhiteColorSpace": return 1
    case "NSCalibratedRGBColorSpace": return 2
    default: return -1
    }
}

/// Whether the depth is planar.
@_cdecl("_AppKitDepthIsPlanar")
public func appKitDepthIsPlanar(_ depth: Int32) -> Bool { WindowDepth.isPlanar(depth) }

/// The bits of a sample at the depth.
@_cdecl("_AppKitDepthBitsPerSample")
public func appKitDepthBitsPerSample(_ depth: Int32) -> Int { WindowDepth.bitsPerSample(depth) }

/// The bits of a pixel at the depth.
@_cdecl("_AppKitDepthBitsPerPixel")
public func appKitDepthBitsPerPixel(_ depth: Int32) -> Int { WindowDepth.bitsPerPixel(depth) }

/// The number of components of the named color space.
@_cdecl("_AppKitColorSpaceComponents")
public func appKitColorSpaceComponents(_ name: UnsafePointer<CChar>) -> Int { WindowDepth.numberOfColorComponents(String(cString: name)) }

private let availableDepths: UnsafeMutablePointer<Int32> = {
    let list = UnsafeMutablePointer<Int32>.allocate(capacity: WindowDepth.available.count)
    list.initialize(from: WindowDepth.available, count: WindowDepth.available.count)
    return list
}()

/// The list of depths a window may have, ended by 0.
@_cdecl("_AppKitAvailableDepths")
public func appKitAvailableDepths() -> UnsafePointer<Int32> { UnsafePointer(availableDepths) }

extension Sequence where Element == CGRect {
    /// Fills each rectangle with the current fill color.
    public func fill(using operation: NSCompositingOperation = NSGraphicsContext.current?.compositingOperation ?? .sourceOver) {
        for rect in self { graphicsFill(rect, operation: operation) }
    }

    /// Intersects the current clip with the union of the rectangles.
    public func clip() {
        guard let context = NSGraphicsContext.current else { return }
        context.cgContext.clip(to: Array(self))
    }
}

extension Sequence where Element == (CGRect, NSColor) {
    /// Fills each rectangle with its color, the last of which stays set.
    public func fill(using operation: NSCompositingOperation = NSGraphicsContext.current?.compositingOperation ?? .sourceOver) {
        for (rect, color) in self {
            color.setFill()
            graphicsFill(rect, operation: operation)
        }
    }
}

extension Sequence where Element == (CGRect, gray: CGFloat) {
    /// Fills each rectangle with its gray, the last of which stays set.
    public func fill(using operation: NSCompositingOperation = NSGraphicsContext.current?.compositingOperation ?? .sourceOver) {
        for (rect, gray) in self {
            NSColor(deviceWhite: gray, alpha: 1).setFill()
            graphicsFill(rect, operation: operation)
        }
    }
}
#endif
