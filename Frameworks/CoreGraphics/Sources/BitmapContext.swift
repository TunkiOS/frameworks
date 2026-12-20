import CoreGraphicsPrivate
import Foundation
import Silica

private final class NativeBitmapContext: NSObject {
    let storage: BitmapStorage
    let colorSpace: NativeColorSpace
    var fillSpace = NativeColorSpace(.device(model: 0)!)
    var strokeSpace = NativeColorSpace(.device(model: 0)!)
    var colorSpaceStack: [(fill: NativeColorSpace, stroke: NativeColorSpace)] = []
    @objc(_cfTypeID) func cfTypeID() -> UInt { NativeGraphicsTypeID.context }

    init(storage: BitmapStorage, colorSpace: NativeColorSpace) {
        self.storage = storage
        self.colorSpace = colorSpace
    }
}

private final class NativeImage: NSObject {
    let image: Silica.Image
    let colorSpace: NativeColorSpace
    let bytesPerRow: Int
    let bitmapInfo: UInt32
    @objc(_cfTypeID) func cfTypeID() -> UInt { NativeGraphicsTypeID.image }

    init(image: Silica.Image, source: NativeBitmapContext) {
        self.image = image
        colorSpace = source.colorSpace
        bytesPerRow = source.storage.bytesPerRow
        bitmapInfo = source.storage.bitmapInfo
    }
}

private func image(_ value: OpaquePointer?) -> NativeImage? {
    value.map { Unmanaged<NativeImage>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
}

private func bitmap(_ value: OpaquePointer?) -> NativeBitmapContext? {
    value.map { Unmanaged<NativeBitmapContext>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
}

private func retained<T: AnyObject>(_ value: T) -> OpaquePointer {
    OpaquePointer(Unmanaged.passRetained(value).toOpaque())
}

/// Creates a bitmap context with a caller-provided or allocated buffer.
@c(CGBitmapContextCreate)
public func bitmapCreate(_ data: UnsafeMutableRawPointer?, _ width: Int, _ height: Int,
                         _ bits: Int, _ row: Int, _ space: OpaquePointer?, _ info: UInt32) -> OpaquePointer? {
    bitmapCreateWithData(data, width, height, bits, row, space, info, nil, nil)
}

/// Creates a bitmap context with a custom buffer release callback.
@c(CGBitmapContextCreateWithData)
public func bitmapCreateWithData(_ data: UnsafeMutableRawPointer?, _ width: Int, _ height: Int,
                                 _ bits: Int, _ row: Int, _ space: OpaquePointer?, _ info: UInt32,
                                 _ callback: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Void)?,
                                 _ releaseInfo: UnsafeMutableRawPointer?) -> OpaquePointer? {
    guard bits == 8, let space = colorSpace(space), space.descriptor.model == 1 else { return nil }
    let release: ((UnsafeMutableRawPointer) -> Void)? = callback.map { function in
        { buffer in function(releaseInfo, buffer) }
    }
    guard let storage = BitmapStorage(data: data, width: width, height: height, bytesPerRow: row,
                                      bitmapInfo: info, release: release) else { return nil }
    return retained(NativeBitmapContext(storage: storage, colorSpace: space))
}

/// Returns the stable drawing buffer.
@c(CGBitmapContextGetData)
public func bitmapGetData(_ value: OpaquePointer?) -> UnsafeMutableRawPointer? { bitmap(value)?.storage.data }

/// Returns the bitmap width.
@c(CGBitmapContextGetWidth)
public func bitmapGetWidth(_ value: OpaquePointer?) -> Int { bitmap(value)?.storage.width ?? 0 }

/// Returns the bitmap height.
@c(CGBitmapContextGetHeight)
public func bitmapGetHeight(_ value: OpaquePointer?) -> Int { bitmap(value)?.storage.height ?? 0 }

/// Returns bits per component.
@c(CGBitmapContextGetBitsPerComponent)
public func bitmapGetBitsPerComponent(_ value: OpaquePointer?) -> Int { value == nil ? 0 : 8 }

/// Returns bits per pixel.
@c(CGBitmapContextGetBitsPerPixel)
public func bitmapGetBitsPerPixel(_ value: OpaquePointer?) -> Int { value == nil ? 0 : 32 }

/// Returns the bitmap's row stride.
@c(CGBitmapContextGetBytesPerRow)
public func bitmapGetBytesPerRow(_ value: OpaquePointer?) -> Int { bitmap(value)?.storage.bytesPerRow ?? 0 }

/// Returns the context's retained color space as a borrowed reference.
@c(CGBitmapContextGetColorSpace)
public func bitmapGetColorSpace(_ value: OpaquePointer?) -> OpaquePointer? {
    bitmap(value).map { OpaquePointer(Unmanaged.passUnretained($0.colorSpace).toOpaque()) }
}

/// Returns the alpha layout.
@c(CGBitmapContextGetAlphaInfo)
public func bitmapGetAlphaInfo(_ value: OpaquePointer?) -> UInt32 { bitmapGetInfo(value) & 31 }

/// Returns the bitmap information.
@c(CGBitmapContextGetBitmapInfo)
public func bitmapGetInfo(_ value: OpaquePointer?) -> UInt32 { bitmap(value)?.storage.bitmapInfo ?? 0 }

/// Returns the context's Core Foundation identity.
@c(CGContextGetTypeID)
public func graphicsContextTypeID() -> UInt { NativeGraphicsTypeID.context }

/// Retains a graphics context.
@c(CGContextRetain)
public func retainContext(_ value: OpaquePointer?) -> OpaquePointer? { bitmap(value).map { retained($0) } }

/// Releases a graphics context.
@c(CGContextRelease)
public func releaseContext(_ value: OpaquePointer?) {
    if let value { Unmanaged<NativeBitmapContext>.fromOpaque(UnsafeRawPointer(value)).release() }
}

private func rect(_ value: CGRect) -> Silica.Rect {
    Silica.Rect(x: value.origin.x, y: value.origin.y, width: value.size.width, height: value.size.height)
}

private func context(_ value: OpaquePointer?) -> GraphicsContext? { bitmap(value)?.storage.bitmap.graphics }

func drawBitmapContext(_ value: OpaquePointer?, _ operation: (GraphicsContext) -> Void) {
    bitmap(value)?.storage.draw(operation)
}

/// Saves the drawing state.
@c(CGContextSaveGState)
public func contextSave(_ value: OpaquePointer?) {
    guard let bitmap = bitmap(value) else { return }
    bitmap.colorSpaceStack.append((bitmap.fillSpace, bitmap.strokeSpace))
    bitmap.storage.bitmap.graphics.saveGState()
}

/// Restores drawing state.
@c(CGContextRestoreGState)
public func contextRestore(_ value: OpaquePointer?) {
    guard let bitmap = bitmap(value), let spaces = bitmap.colorSpaceStack.popLast() else { return }
    bitmap.fillSpace = spaces.fill
    bitmap.strokeSpace = spaces.stroke
    bitmap.storage.bitmap.graphics.restoreGState()
}

private func setContextColor(_ bitmap: NativeBitmapContext, space: NativeColorSpace, color: ColorValue, isFill: Bool) {
    if isFill { bitmap.fillSpace = space } else { bitmap.strokeSpace = space }
    guard let (red, green, blue, alpha) = color.rgba(indexedTable: space.table, base: space.base?.descriptor) else { return }
    let rendered = bitmapColor(Color(red: red, green: green, blue: blue, alpha: alpha))
    if isFill { bitmap.storage.bitmap.graphics.fillColor = rendered }
    else { bitmap.storage.bitmap.graphics.strokeColor = rendered }
}

private func setComponents(_ context: OpaquePointer?, _ space: NativeColorSpace, _ components: [Double], isFill: Bool) {
    guard let bitmap = bitmap(context), let color = colorValue(in: space, components: components) else { return }
    setContextColor(bitmap, space: space, color: color, isFill: isFill)
}

/// Sets the RGB fill color and switches the current fill space to device RGB.
@c(CGContextSetRGBFillColor)
public func contextSetRGBFill(_ value: OpaquePointer?, _ r: Double, _ g: Double, _ b: Double, _ a: Double) {
    setComponents(value, NativeColorSpace(.device(model: 1)!), [r, g, b, a], isFill: true)
}

/// Sets the RGB stroke color and switches the current stroke space to device RGB.
@c(CGContextSetRGBStrokeColor)
public func contextSetRGBStroke(_ value: OpaquePointer?, _ r: Double, _ g: Double, _ b: Double, _ a: Double) {
    setComponents(value, NativeColorSpace(.device(model: 1)!), [r, g, b, a], isFill: false)
}

/// Sets a device-gray fill color.
@c(CGContextSetGrayFillColor)
public func contextSetGrayFill(_ value: OpaquePointer?, _ gray: Double, _ alpha: Double) {
    setComponents(value, NativeColorSpace(.device(model: 0)!), [gray, alpha], isFill: true)
}

/// Sets a device-gray stroke color.
@c(CGContextSetGrayStrokeColor)
public func contextSetGrayStroke(_ value: OpaquePointer?, _ gray: Double, _ alpha: Double) {
    setComponents(value, NativeColorSpace(.device(model: 0)!), [gray, alpha], isFill: false)
}

/// Sets a device-CMYK fill color.
@c(CGContextSetCMYKFillColor)
public func contextSetCMYKFill(_ value: OpaquePointer?, _ c: Double, _ m: Double, _ y: Double, _ k: Double, _ alpha: Double) {
    setComponents(value, NativeColorSpace(.device(model: 2)!), [c, m, y, k, alpha], isFill: true)
}

/// Sets a device-CMYK stroke color.
@c(CGContextSetCMYKStrokeColor)
public func contextSetCMYKStroke(_ value: OpaquePointer?, _ c: Double, _ m: Double, _ y: Double, _ k: Double, _ alpha: Double) {
    setComponents(value, NativeColorSpace(.device(model: 2)!), [c, m, y, k, alpha], isFill: false)
}

/// Uses the supplied color and its space for fills.
@c(CGContextSetFillColorWithColor)
public func contextSetFillColor(_ value: OpaquePointer?, _ color: OpaquePointer?) {
    guard let bitmap = bitmap(value), let color = graphicsColor(color), color.pattern == nil else { return }
    setContextColor(bitmap, space: color.space, color: color.value, isFill: true)
}

/// Uses the supplied color and its space for strokes.
@c(CGContextSetStrokeColorWithColor)
public func contextSetStrokeColor(_ value: OpaquePointer?, _ color: OpaquePointer?) {
    guard let bitmap = bitmap(value), let color = graphicsColor(color), color.pattern == nil else { return }
    setContextColor(bitmap, space: color.space, color: color.value, isFill: false)
}

private func defaultComponents(_ space: NativeColorSpace) -> [Double] {
    space.descriptor.model == 2 ? [0, 0, 0, 1, 1] : Array(repeating: 0, count: space.components) + [1]
}

/// Changes the fill color space and resets its color.
@c(CGContextSetFillColorSpace)
public func contextSetFillSpace(_ value: OpaquePointer?, _ space: OpaquePointer?) {
    guard let space = colorSpace(space) else { return }
    setComponents(value, space, defaultComponents(space), isFill: true)
}

/// Changes the stroke color space and resets its color.
@c(CGContextSetStrokeColorSpace)
public func contextSetStrokeSpace(_ value: OpaquePointer?, _ space: OpaquePointer?) {
    guard let space = colorSpace(space) else { return }
    setComponents(value, space, defaultComponents(space), isFill: false)
}

/// Sets the components in the selected fill color space.
@c(CGContextSetFillColor)
public func contextSetFillComponents(_ value: OpaquePointer?, _ components: UnsafePointer<Double>?) {
    guard let bitmap = bitmap(value), let components, bitmap.fillSpace.descriptor.model != 6 else { return }
    let space = bitmap.fillSpace
    setComponents(value, space, Array(UnsafeBufferPointer(start: components, count: space.components + 1)), isFill: true)
}

/// Sets the components in the selected stroke color space.
@c(CGContextSetStrokeColor)
public func contextSetStrokeComponents(_ value: OpaquePointer?, _ components: UnsafePointer<Double>?) {
    guard let bitmap = bitmap(value), let components, bitmap.strokeSpace.descriptor.model != 6 else { return }
    let space = bitmap.strokeSpace
    setComponents(value, space, Array(UnsafeBufferPointer(start: components, count: space.components + 1)), isFill: false)
}

/// Sets global opacity.
@c(CGContextSetAlpha)
public func contextSetAlpha(_ value: OpaquePointer?, _ alpha: Double) {
    context(value)?.alpha = alpha
}

/// Sets stroke width.
@c(CGContextSetLineWidth)
public func contextSetLineWidth(_ value: OpaquePointer?, _ width: Double) {
    context(value)?.lineWidth = width
}

/// Sets antialiasing.
@c(CGContextSetShouldAntialias)
public func contextSetAntialias(_ value: OpaquePointer?, _ enabled: Bool) {
    context(value)?.shouldAntialias = enabled
}

/// Paints a filled rectangle.
@c(CGContextFillRect)
public func contextFill(_ value: OpaquePointer?, _ r: CGRect) {
    bitmap(value)?.storage.draw { $0.fill(rect(r)) }
}

/// Paints a stroked rectangle.
@c(CGContextStrokeRect)
public func contextStroke(_ value: OpaquePointer?, _ r: CGRect) {
    bitmap(value)?.storage.draw { $0.stroke(rect(r)) }
}

/// Clears a rectangle.
@c(CGContextClearRect)
public func contextClear(_ value: OpaquePointer?, _ r: CGRect) {
    bitmap(value)?.storage.draw { $0.clear(rect(r)) }
}

/// Concatenates a transformation.
@c(CGContextConcatCTM)
public func contextConcat(_ value: OpaquePointer?, _ t: CGAffineTransform) {
    context(value)?.concatenate(Silica.AffineTransform(a: t.a, b: t.b, c: t.c, d: t.d, tx: t.tx, ty: t.ty))
}

/// Translates user space.
@c(CGContextTranslateCTM)
public func contextTranslate(_ value: OpaquePointer?, _ x: Double, _ y: Double) {
    context(value)?.translateBy(x: x, y: y)
}

/// Scales user space.
@c(CGContextScaleCTM)
public func contextScale(_ value: OpaquePointer?, _ x: Double, _ y: Double) {
    context(value)?.scaleBy(x: x, y: y)
}

/// Rotates user space.
@c(CGContextRotateCTM)
public func contextRotate(_ value: OpaquePointer?, _ angle: Double) {
    context(value)?.rotate(by: angle)
}

/// Starts an empty path.
@c(CGContextBeginPath)
public func contextBeginPath(_ value: OpaquePointer?) {
    context(value)?.beginPath()
}

/// Closes the current subpath.
@c(CGContextClosePath)
public func contextClosePath(_ value: OpaquePointer?) {
    context(value)?.closePath()
}

/// Starts a subpath.
@c(CGContextMoveToPoint)
public func contextMove(_ value: OpaquePointer?, _ x: Double, _ y: Double) {
    context(value)?.move(to: Point(x: x, y: y))
}

/// Adds a straight line.
@c(CGContextAddLineToPoint)
public func contextLine(_ value: OpaquePointer?, _ x: Double, _ y: Double) {
    context(value)?.addLine(to: Point(x: x, y: y))
}

/// Adds a cubic curve.
@c(CGContextAddCurveToPoint)
public func contextCurve(_ value: OpaquePointer?, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x: Double, _ y: Double) {
    context(value)?.addCurve(to: Point(x: x, y: y), control1: Point(x: x1, y: y1), control2: Point(x: x2, y: y2))
}

/// Adds a quadratic curve.
@c(CGContextAddQuadCurveToPoint)
public func contextQuad(_ value: OpaquePointer?, _ cx: Double, _ cy: Double, _ x: Double, _ y: Double) {
    context(value)?.addQuadCurve(to: Point(x: x, y: y), control: Point(x: cx, y: cy))
}

/// Adds a rectangle to the current path.
@c(CGContextAddRect)
public func contextAddRect(_ value: OpaquePointer?, _ r: CGRect) {
    context(value)?.addRect(rect(r))
}

/// Adds an ellipse to the current path.
@c(CGContextAddEllipseInRect)
public func contextAddEllipse(_ value: OpaquePointer?, _ r: CGRect) {
    context(value)?.addEllipse(in: rect(r))
}

/// Appends rectangles to the current path.
@c(CGContextAddRects)
public func contextAddRects(_ value: OpaquePointer?, _ rectangles: UnsafePointer<CGRect>?, _ count: Int) {
    guard let rectangles, count > 0 else { return }
    context(value)?.addRects(UnsafeBufferPointer(start: rectangles, count: count).map(rect))
}

/// Appends connected points.
@c(CGContextAddLines)
public func contextAddLines(_ value: OpaquePointer?, _ points: UnsafePointer<CGPoint>?, _ count: Int) {
    guard let points, count > 0 else { return }
    context(value)?.addLines(between: UnsafeBufferPointer(start: points, count: count).map { Point(x: $0.x, y: $0.y) })
}

/// Adds an arc around a center.
@c(CGContextAddArc)
public func contextAddArc(_ value: OpaquePointer?, _ x: Double, _ y: Double, _ radius: Double,
                          _ start: Double, _ end: Double, _ clockwise: Int32) {
    context(value)?.addArc(center: Point(x: x, y: y), radius: radius, startAngle: start, endAngle: end, clockwise: clockwise != 0)
}

/// Adds a tangent arc.
@c(CGContextAddArcToPoint)
public func contextAddArcToPoint(_ value: OpaquePointer?, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ radius: Double) {
    context(value)?.addArc(tangent1End: Point(x: x1, y: y1), tangent2End: Point(x: x2, y: y2), radius: radius)
}

/// Appends a path in user coordinates.
@c(CGContextAddPath)
public func contextAddPath(_ value: OpaquePointer?, _ path: OpaquePointer?) {
    guard let path = pathValue(path) else { return }
    context(value)?.addPath(path)
}

/// Reports whether the current path is empty.
@c(CGContextIsPathEmpty)
public func contextIsPathEmpty(_ value: OpaquePointer?) -> Bool { context(value)?.isPathEmpty ?? true }

/// Returns the current path position.
@c(CGContextGetPathCurrentPoint)
public func contextCurrentPoint(_ value: OpaquePointer?) -> CGPoint {
    let point = context(value)?.currentPoint ?? .zero
    return CGPoint(x: point.x, y: point.y)
}

/// Returns the bounds including control points.
@c(CGContextGetPathBoundingBox)
public func contextPathBounds(_ value: OpaquePointer?) -> CGRect {
    guard let graphics = context(value), !graphics.isPathEmpty else {
        return CGRect(origin: CGPoint(x: .infinity, y: .infinity), size: CGSize(width: 0, height: 0))
    }
    let bounds = graphics.path.controlPointBounds
    return CGRect(origin: CGPoint(x: bounds.origin.x, y: bounds.origin.y), size: CGSize(width: bounds.size.width, height: bounds.size.height))
}

/// Makes an immutable copy of the current path.
@c(CGContextCopyPath)
public func contextCopyPath(_ value: OpaquePointer?) -> OpaquePointer? {
    guard let graphics = context(value), !graphics.isPathEmpty else { return nil }
    return makePath(graphics.path)
}

private func drawMode(_ mode: CGPathDrawingMode) -> Silica.DrawingMode? {
    Silica.DrawingMode(rawValue: UInt8(clamping: mode.rawValue))
}

/// Tests the filled or stroked area of the current path.
@c(CGContextPathContainsPoint)
public func contextContainsPoint(_ value: OpaquePointer?, _ point: CGPoint, _ mode: CGPathDrawingMode) -> Bool {
    guard let graphics = context(value), let mode = drawMode(mode) else { return false }
    let position = Point(x: point.x, y: point.y)
    switch mode {
    case .fill: return graphics.pathContains(position)
    case .evenOddFill: return graphics.pathContains(position, using: .evenOdd)
    case .stroke: return graphics.path.strokedPath(graphics.strokeStyle).contains(position)
    case .fillStroke:
        return graphics.pathContains(position) || graphics.path.strokedPath(graphics.strokeStyle).contains(position)
    case .evenOddFillStroke:
        return graphics.pathContains(position, using: .evenOdd) || graphics.path.strokedPath(graphics.strokeStyle).contains(position)
    }
}

/// Paints the current path.
@c(CGContextDrawPath)
public func contextDrawPath(_ value: OpaquePointer?, _ mode: CGPathDrawingMode) {
    guard let mode = drawMode(mode) else { return }
    bitmap(value)?.storage.draw { $0.drawPath(using: mode) }
}

/// Uses the even-odd interior as the clipping region.
@c(CGContextEOClip)
public func contextEOClip(_ value: OpaquePointer?) {
    context(value)?.clip(using: .evenOdd)
}

/// Replaces the current path with its stroked outline.
@c(CGContextReplacePathWithStrokedPath)
public func contextStrokeOutline(_ value: OpaquePointer?) {
    guard let graphics = context(value) else { return }
    let outline = graphics.path.strokedPath(graphics.strokeStyle)
    graphics.beginPath()
    graphics.addPath(outline)
}

/// Fills a path using nonzero winding.
@c(CGContextFillPath)
public func contextFillPath(_ value: OpaquePointer?) {
    bitmap(value)?.storage.draw { $0.fillPath(using: .winding) }
}

/// Fills a path using even-odd winding.
@c(CGContextEOFillPath)
public func contextEOFillPath(_ value: OpaquePointer?) {
    bitmap(value)?.storage.draw { $0.fillPath(using: .evenOdd) }
}

/// Strokes the current path.
@c(CGContextStrokePath)
public func contextStrokePath(_ value: OpaquePointer?) {
    bitmap(value)?.storage.draw { $0.strokePath() }
}

/// Clips to the current path.
@c(CGContextClip)
public func contextClip(_ value: OpaquePointer?) {
    context(value)?.clip(using: .winding)
}

/// Clips to a rectangle.
@c(CGContextClipToRect)
public func contextClipRect(_ value: OpaquePointer?, _ r: CGRect) {
    context(value)?.clip(to: rect(r))
}

/// Returns the current transformation matrix.
@c(CGContextGetCTM)
public func contextGetCTM(_ value: OpaquePointer?) -> CGAffineTransform {
    let t = context(value)?.ctm ?? .identity
    return CGAffineTransform(a: t.a, b: t.b, c: t.c, d: t.d, tx: t.tx, ty: t.ty)
}

/// Returns the clip's bounding box.
@c(CGContextGetClipBoundingBox)
public func contextClipBounds(_ value: OpaquePointer?) -> CGRect {
    let r = context(value)?.clipBoundingBox ?? .zero
    return CGRect(origin: CGPoint(x: r.origin.x, y: r.origin.y), size: CGSize(width: r.size.width, height: r.size.height))
}

/// Captures an immutable snapshot of the drawing buffer.
@c(CGBitmapContextCreateImage)
public func bitmapCreateImage(_ value: OpaquePointer?) -> OpaquePointer? {
    guard let bitmap = bitmap(value), let snapshot = bitmap.storage.image() else { return nil }
    return retained(NativeImage(image: snapshot, source: bitmap))
}

/// Draws a snapshot into another graphics context.
@c(CGContextDrawImage)
public func contextDrawImage(_ value: OpaquePointer?, _ destination: CGRect, _ source: OpaquePointer?) {
    guard let source = image(source) else { return }
    bitmap(value)?.storage.draw { $0.draw(source.image, in: rect(destination)) }
}

/// Returns the image's Core Foundation identity.
@c(CGImageGetTypeID)
public func imageTypeID() -> UInt { NativeGraphicsTypeID.image }

/// Retains the image.
@c(CGImageRetain)
public func retainImage(_ value: OpaquePointer?) -> OpaquePointer? { image(value).map { retained($0) } }

/// Releases the image.
@c(CGImageRelease)
public func releaseImage(_ value: OpaquePointer?) {
    if let value { Unmanaged<NativeImage>.fromOpaque(UnsafeRawPointer(value)).release() }
}

/// Returns the image width.
@c(CGImageGetWidth)
public func imageWidth(_ value: OpaquePointer?) -> Int { image(value)?.image.width ?? 0 }

/// Returns the image height.
@c(CGImageGetHeight)
public func imageHeight(_ value: OpaquePointer?) -> Int { image(value)?.image.height ?? 0 }

/// Returns the bits per component.
@c(CGImageGetBitsPerComponent)
public func imageBitsPerComponent(_ value: OpaquePointer?) -> Int { value == nil ? 0 : 8 }

/// Returns the bits per pixel.
@c(CGImageGetBitsPerPixel)
public func imageBitsPerPixel(_ value: OpaquePointer?) -> Int { value == nil ? 0 : 32 }

/// Returns the original bitmap's row stride.
@c(CGImageGetBytesPerRow)
public func imageBytesPerRow(_ value: OpaquePointer?) -> Int { image(value)?.bytesPerRow ?? 0 }

/// Returns the image's borrowed color space.
@c(CGImageGetColorSpace)
public func imageColorSpace(_ value: OpaquePointer?) -> OpaquePointer? {
    image(value).map { OpaquePointer(Unmanaged.passUnretained($0.colorSpace).toOpaque()) }
}

/// Returns the image alpha layout.
@c(CGImageGetAlphaInfo)
public func imageAlphaInfo(_ value: OpaquePointer?) -> UInt32 { imageBitmapInfo(value) & 31 }

/// Returns the image bitmap information.
@c(CGImageGetBitmapInfo)
public func imageBitmapInfo(_ value: OpaquePointer?) -> UInt32 { image(value)?.bitmapInfo ?? 0 }
