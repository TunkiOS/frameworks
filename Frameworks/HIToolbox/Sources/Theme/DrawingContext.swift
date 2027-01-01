// HIToolbox is a macOS framework; the C interface also builds where there is no SDK.
#if os(macOS) || !canImport(Darwin)
import Foundation
import GraphiteCore
import GraphiteAppearance
import HIToolboxPrivate
#if canImport(HIToolboxHeaders)
import HIToolboxHeaders
#endif

// HITheme draws in the caller's CGContext through Core Graphics' C
// functions, and sets text through Core Text's. They are found by name in
// the process, which has them wherever a program can make a context to pass
// here; elsewhere, such as a test process with no Core Graphics library,
// drawing answers unimpErr.

let drawingParamErr: Int32 = -50
let drawingUnimplemented: Int32 = -4

/// The process's own symbol, or nil.
func drawingSymbol<Function>(_ name: String, as type: Function.Type) -> Function? {
    #if canImport(Darwin)
    let everywhere = UnsafeMutableRawPointer(bitPattern: -2)
    #else
    let everywhere: UnsafeMutableRawPointer? = nil
    #endif
    return dlsym(everywhere, name).map { unsafeBitCast($0, to: type) }
}

/// The Core Graphics functions HITheme calls.
enum DrawingGraphics {
    typealias State = @convention(c) (OpaquePointer?) -> Void
    typealias Rects = @convention(c) (OpaquePointer?, UnsafePointer<HIRect>?, Int) -> Void
    typealias Color = @convention(c) (OpaquePointer?, ThemeFloat, ThemeFloat, ThemeFloat, ThemeFloat) -> Void
    typealias MakeColor = @convention(c) (ThemeFloat, ThemeFloat, ThemeFloat, ThemeFloat) -> OpaquePointer?
    typealias Position = @convention(c) (OpaquePointer?, ThemeFloat, ThemeFloat) -> Void
    typealias SetMatrix = @convention(c) (OpaquePointer?, CGAffineTransform) -> Void
    typealias GetMatrix = @convention(c) (OpaquePointer?) -> CGAffineTransform

    static let saveState = drawingSymbol("CGContextSaveGState", as: State.self)
    static let restoreState = drawingSymbol("CGContextRestoreGState", as: State.self)
    static let fillRects = drawingSymbol("CGContextFillRects", as: Rects.self)
    static let clipToRects = drawingSymbol("CGContextClipToRects", as: Rects.self)
    static let setFillColor = drawingSymbol("CGContextSetRGBFillColor", as: Color.self)
    static let setStrokeColor = drawingSymbol("CGContextSetRGBStrokeColor", as: Color.self)
    static let makeColor = drawingSymbol("CGColorCreateGenericRGB", as: MakeColor.self)
        ?? drawingSymbol("CGColorCreateSRGB", as: MakeColor.self)
    static let setTextPosition = drawingSymbol("CGContextSetTextPosition", as: Position.self)
    static let setTextMatrix = drawingSymbol("CGContextSetTextMatrix", as: SetMatrix.self)
    static let textMatrix = drawingSymbol("CGContextGetTextMatrix", as: GetMatrix.self)
}

extension HIRect {
    init(_ rect: ThemeCanvasRect) {
        self.init()
        origin.x = .init(rect.x)
        origin.y = .init(rect.y)
        size.width = .init(rect.width)
        size.height = .init(rect.height)
    }

    /// The whole pixels the rectangle covers.
    var themePixels: GraphiteCore.Rect {
        ThemeCanvas.pixels(x: Double(origin.x), y: Double(origin.y), width: Double(size.width), height: Double(size.height))
    }

    init(themePixels rect: GraphiteCore.Rect) {
        self.init(ThemeCanvas.rect(rect))
    }
}

/// Sets a context's fill or stroke color.
func setDrawingColor(_ color: Theme.Color, stroke: Bool, in context: OpaquePointer) -> Int32 {
    guard let set = stroke ? DrawingGraphics.setStrokeColor : DrawingGraphics.setFillColor else { return drawingUnimplemented }
    set(context, ThemeFloat(color.red), ThemeFloat(color.green), ThemeFloat(color.blue), ThemeFloat(color.alpha))
    return 0
}

/// Makes the calls on the context: noErr, or unimpErr where there is no Core
/// Graphics to call.
func performDrawing(_ operations: [ThemeCanvasOperation], in context: OpaquePointer) -> Int32 {
    guard let save = DrawingGraphics.saveState, let restore = DrawingGraphics.restoreState, let fill = DrawingGraphics.fillRects,
          let clip = DrawingGraphics.clipToRects, let color = DrawingGraphics.setFillColor else { return drawingUnimplemented }
    for operation in operations {
        switch operation {
        case .saveState: save(context)
        case .restoreState: restore(context)
        case .setFillColor(let value): color(context, ThemeFloat(value.red), ThemeFloat(value.green), ThemeFloat(value.blue), ThemeFloat(value.alpha))
        case .fillRects(let rects):
            let boxes = rects.map(HIRect.init)
            boxes.withUnsafeBufferPointer { fill(context, $0.baseAddress, $0.count) }
        case .clipToRects(let rects):
            let boxes = rects.map(HIRect.init)
            boxes.withUnsafeBufferPointer { clip(context, $0.baseAddress, $0.count) }
        }
    }
    return 0
}

/// Paints a piece's areas for a rectangle: paramErr with no context.
func drawThemeFills(_ fills: [ThemeFill], area: GraphiteCore.Rect, _ context: OpaquePointer?, _ orientation: UInt32) -> Int32 {
    guard let context else { return drawingParamErr }
    return performDrawing(ThemeCanvas(area: area, orientation: orientation).operations(fills), in: context)
}

/// A C Boolean field, which Swift sees as Bool, DarwinBoolean or UInt8 by
/// platform: true if its byte is not zero.
func drawingTruth<Value>(_ value: Value) -> Bool {
    withUnsafeBytes(of: value) { $0.contains { $0 != 0 } }
}

/// A call's error as its status.
func drawingStatus(_ body: () throws(MacError) -> Int32) -> Int32 {
    do throws(MacError) { return try body() } catch { return error.code }
}
#endif
