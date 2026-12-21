#if os(macOS)
import Foundation
import CoreGraphics

/// The settings a save and restore keep.
private struct GraphicsState {
    var antialias = true
    var interpolation = NSImageInterpolation.default
    var phase = NSPoint()
    var operation = NSCompositingOperation.sourceOver
    var fill: NSColor?
    var stroke: NSColor?
}

private enum ContextState {
    nonisolated(unsafe) static var current: NSGraphicsContext?
    /// Entries pushed by the class-level save: the context that was current.
    nonisolated(unsafe) static var saved: [NSGraphicsContext?] = []
}

/// The CoreGraphics blend mode for a compositing operation. The Porter-Duff operations, clear through plus lighter, are the modes numbered 16 up, apart from source over, which is the normal mode, and highlight, which draws as source over; the blend modes, multiply through luminosity, are the modes numbered 1 to 15.
func blendMode(for operation: NSCompositingOperation) -> CGBlendMode {
    switch operation.rawValue {
    case 0, 1: return CGBlendMode(rawValue: Int32(operation.rawValue) + 16) ?? .normal
    case 3...11: return CGBlendMode(rawValue: Int32(operation.rawValue) + 15) ?? .normal
    case 13: return .plusLighter
    case 14...28: return CGBlendMode(rawValue: Int32(operation.rawValue) - 13) ?? .normal
    default: return .normal
    }
}

/// A context over a one pixel bitmap, for a context that has no surface of its own.
private func makeScratchContext() -> CGContext {
    CGContext(data: nil, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
}

@objc @implementation
extension NSGraphicsContext {
    private var contextFlipped = false
    private var contextScreen = false
    /// The window a window's context draws for, for its attributes.
    @nonobjc final weak var contextWindow: NSWindow?
    @nonobjc private var contextCG: CGContext?
    /// The bitmap whose pixels the context draws into, kept alive for as long as the context is.
    private var contextBitmap: NSBitmapImageRep?
    @nonobjc private var contextState = GraphicsState()
    @nonobjc private var contextStack: [GraphicsState] = []

    /// Makes a context over a one pixel bitmap, not flipped, not for the screen.
    @objc override init() {
        super.init()
        contextCG = makeScratchContext()
    }

    /// A context for the window's backing bitmap.
    @objc(graphicsContextWithWindow:) class func graphicsContext(window: NSWindow) -> NSGraphicsContext { NSGraphicsContext(window: window) }

    /// A context for the window's backing bitmap.
    @objc(initWithWindow:) convenience init(window: NSWindow) {
        self.init()
        let bitmap = window._compatBackingBitmap()
        if let context = bitmap.makeCGContext() {
            contextCG = context
            contextBitmap = bitmap
        }
        contextScreen = true
        contextWindow = window
    }

    /// A context that draws into the CoreGraphics context.
    @objc(graphicsContextWithCGContext:flipped:) class func graphicsContext(cgContext: CGContext, flipped: Bool) -> NSGraphicsContext {
        NSGraphicsContext(cgContext: cgContext, flipped: flipped)
    }

    /// A context that draws into the CoreGraphics context.
    @objc(initWithCGContext:flipped:) convenience init(cgContext: CGContext, flipped: Bool) {
        self.init()
        contextCG = cgContext
        contextFlipped = flipped
    }

    /// A context that draws into the bitmap's pixels.
    @objc(graphicsContextWithBitmapImageRep:) class func graphicsContext(bitmapImageRep: NSBitmapImageRep) -> NSGraphicsContext? {
        NSGraphicsContext(bitmapImageRep: bitmapImageRep)
    }

    /// A context that draws into the bitmap's pixels, or nothing if they cannot be drawn into.
    @objc(initWithBitmapImageRep:) convenience init?(bitmapImageRep: NSBitmapImageRep) {
        guard let context = bitmapImageRep.makeCGContext() else { return nil }
        self.init()
        contextCG = context
        contextBitmap = bitmapImageRep
    }

    /// A context over a one pixel bitmap with the orientation and nothing else.
    @objc(_compatGraphicsContextFlipped:) class func _compatContext(flipped: Bool) -> NSGraphicsContext {
        let context = NSGraphicsContext()
        context.contextFlipped = flipped
        return context
    }

    /// The current context.
    @objc(currentContext) class var current: NSGraphicsContext? {
        get { ContextState.current }
        set { ContextState.current = newValue }
    }

    /// Whether the current context draws to the screen.
    @objc class func currentContextDrawingToScreen() -> Bool { ContextState.current?.contextScreen ?? false }

    /// Saves the state of the current context, and remembers it is the current one.
    /// QUIRK: a class-level save keeps the context that is current and its settings; the restore makes that context current again with those settings, even if another context was made current in between. Observed on macOS 27.0.1 with contexts over bitmaps; pinned by ColorTests. A restore with nothing saved traps there and does nothing here.
    @objc class func saveGraphicsState() {
        ContextState.saved.append(ContextState.current)
        ContextState.current?.saveGraphicsState()
    }

    /// Makes the context the last save kept current, with the state it had.
    @objc class func restoreGraphicsState() {
        guard let context = ContextState.saved.popLast() else { return }
        ContextState.current = context
        context?.restoreGraphicsState()
    }

    /// The CoreGraphics context drawing goes to.
    @objc(CGContext) var cgContext: CGContext { @objc(CGContext) get { contextCG ?? makeScratchContext() } }

    /// Whether it draws to the screen.
    @objc(drawingToScreen) var isDrawingToScreen: Bool { @objc(isDrawingToScreen) get { contextScreen } }
    /// Keeps a copy of the settings, and saves the CoreGraphics state.
    @objc func saveGraphicsState() {
        contextStack.append(contextState)
        contextCG?.saveGState()
    }
    /// Puts back the settings saved last, and the CoreGraphics state.
    @objc func restoreGraphicsState() {
        guard let state = contextStack.popLast() else { return }
        contextState = state
        contextCG?.restoreGState()
    }
    /// Nothing is pending: drawing goes to the pixels at once.
    @objc func flushGraphics() {}
    /// Whether the y axis points down.
    @objc(flipped) var isFlipped: Bool { @objc(isFlipped) get { contextFlipped } }

    /// Whether edges are smoothed.
    @objc var shouldAntialias: Bool {
        get { contextState.antialias }
        set {
            contextState.antialias = newValue
            contextCG?.setShouldAntialias(newValue)
        }
    }
    /// How scaled images are resampled.
    @objc var imageInterpolation: NSImageInterpolation {
        get { contextState.interpolation }
        set {
            contextState.interpolation = newValue
            contextCG?.interpolationQuality = CGInterpolationQuality(rawValue: Int32(newValue.rawValue)) ?? .default
        }
    }
    /// Where patterns start.
    @objc var patternPhase: NSPoint {
        get { contextState.phase }
        set {
            contextState.phase = newValue
            contextCG?.setPatternPhase(CGSize(width: newValue.x, height: newValue.y))
        }
    }
    /// How drawing combines.
    @objc var compositingOperation: NSCompositingOperation {
        get { contextState.operation }
        set {
            contextState.operation = newValue
            contextCG?.setBlendMode(blendMode(for: newValue))
        }
    }

    /// The fill color; black until set.
    @objc var _compatFillColor: NSColor { contextState.fill ?? NSColor.black }
    /// The stroke color; black until set.
    @objc var _compatStrokeColor: NSColor { contextState.stroke ?? NSColor.black }
    /// Records the fill color and makes it the CoreGraphics fill.
    @objc(_compatSetFillColor:) func _compatSetFill(_ color: NSColor) {
        contextState.fill = color
        contextCG?.setFillColor(color.cgColor)
    }
    /// Records the stroke color and makes it the CoreGraphics stroke.
    @objc(_compatSetStrokeColor:) func _compatSetStroke(_ color: NSColor) {
        contextState.stroke = color
        contextCG?.setStrokeColor(color.cgColor)
    }
}
#endif
