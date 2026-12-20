#if os(macOS)
import Foundation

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
    /// Entries pushed by the class-level save: the context that was current, and its settings.
    nonisolated(unsafe) static var saved: [(NSGraphicsContext?, GraphicsState?)] = []
}

@objc @implementation
extension NSGraphicsContext {
    private var contextFlipped = false
    private var contextScreen = false
    @nonobjc private var contextState = GraphicsState()
    @nonobjc private var contextStack: [GraphicsState] = []

    /// Makes a context with no surface, not flipped, not for the screen.
    @objc override init() { super.init() }

    /// A context for the window.
    @objc(graphicsContextWithWindow:) class func graphicsContext(window: NSWindow) -> NSGraphicsContext { NSGraphicsContext(window: window) }

    /// A context for the window.
    @objc(initWithWindow:) convenience init(window: NSWindow) {
        self.init()
        contextScreen = true
    }

    /// A context with the orientation and nothing else.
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

    /// Pushes the current context and its settings.
    /// QUIRK: a class-level save pushes the context that is current and its settings; the restore puts both back, even if another context was made current in between. Observed on macOS 27.0.1 with contexts over bitmaps; pinned by ColorTests. A restore with nothing saved traps there and does nothing here.
    @objc class func saveGraphicsState() {
        ContextState.saved.append((ContextState.current, ContextState.current?.contextState))
    }

    /// Pops the context and settings the last save pushed.
    @objc class func restoreGraphicsState() {
        guard let (context, state) = ContextState.saved.popLast() else { return }
        ContextState.current = context
        if let context, let state { context.contextState = state }
    }

    /// Whether it draws to the screen.
    @objc(drawingToScreen) var isDrawingToScreen: Bool { @objc(isDrawingToScreen) get { contextScreen } }
    /// Keeps a copy of the settings.
    @objc func saveGraphicsState() { contextStack.append(contextState) }
    /// Puts back the settings saved last.
    @objc func restoreGraphicsState() {
        if let state = contextStack.popLast() { contextState = state }
    }
    /// Nothing is pending.
    @objc func flushGraphics() {}
    /// Whether the y axis points down.
    @objc(flipped) var isFlipped: Bool { @objc(isFlipped) get { contextFlipped } }

    /// Whether edges are smoothed.
    @objc var shouldAntialias: Bool {
        get { contextState.antialias }
        set { contextState.antialias = newValue }
    }
    /// How scaled images are resampled.
    @objc var imageInterpolation: NSImageInterpolation {
        get { contextState.interpolation }
        set { contextState.interpolation = newValue }
    }
    /// Where patterns start.
    @objc var patternPhase: NSPoint {
        get { contextState.phase }
        set { contextState.phase = newValue }
    }
    /// How drawing combines.
    @objc var compositingOperation: NSCompositingOperation {
        get { contextState.operation }
        set { contextState.operation = newValue }
    }

    /// The fill color; black until set.
    @objc var _compatFillColor: NSColor { contextState.fill ?? NSColor.black }
    /// The stroke color; black until set.
    @objc var _compatStrokeColor: NSColor { contextState.stroke ?? NSColor.black }
    /// Records the fill color.
    @objc(_compatSetFillColor:) func _compatSetFill(_ color: NSColor) { contextState.fill = color }
    /// Records the stroke color.
    @objc(_compatSetStrokeColor:) func _compatSetStroke(_ color: NSColor) { contextState.stroke = color }
}
#endif
