// The HIView and window calls of the 32-bit HIToolbox, off Apple platforms,
// that give or take HIServices' shapes. Views and windows keep their areas as
// regions; the shapes are made from those and read as them.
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
/// errInvalidPartCode.
private let invalidPart: Int32 = -30588

/// An HIShapeRef. Swift makes a class of the C name, which a function it exports to C can't take.
public typealias ShapeReference = UnsafeRawPointer

// HIServices' functions.
@_silgen_name("HIShapeCreateWithQDRgn")
private func makeShape(_ region: RgnHandle) -> ShapeReference?
@_silgen_name("HIShapeCreateWithRect")
private func makeShape(_ rect: UnsafePointer<HIRect>) -> ShapeReference?
@_silgen_name("HIShapeCreateMutable")
private func makeMutableShape() -> ShapeReference?
@_silgen_name("HIShapeUnionWithRect")
private func add(_ shape: ShapeReference, _ rect: UnsafePointer<HIRect>) -> Int32
@_silgen_name("HIShapeGetAsQDRgn")
private func read(_ shape: ShapeReference, _ region: RgnHandle) -> Int32

/// A new shape covering rectangles, the caller's to release.
func makeShape(covering rects: [HIRect]) -> ShapeReference? {
    if rects.count == 1 { return makeShape(rects) }
    guard let made = makeMutableShape() else { return nil }
    for rect in rects { _ = add(made, [rect]) }
    return made
}

private var registry: ControlRegistry { .shared }

private func with(_ view: OpaquePointer?, _ body: (ControlModel) -> Int32) -> Int32 {
    guard let found = controlModel(view) else { return ViewStatus.noView }
    placeViews(ofWindow: found.window)
    return body(found)
}

/// The whole pixels of a shape, or nil for none.
func region(ofShape shape: ShapeReference?) -> Region? {
    guard let shape, let handle = NewRgn() else { return nil }
    defer { DisposeRgn(handle) }
    return read(shape, handle) == noError ? region(of: handle) : nil
}

/// Gives the caller a new shape of a region, theirs to release.
private func give(_ region: Region, _ output: UnsafeMutablePointer<ShapeReference?>) -> Int32 {
    guard let handle = NewRgn() else { return memoryFullError }
    defer { DisposeRgn(handle) }
    copyRegion(region, into: handle)
    output.pointee = makeShape(handle)
    return output.pointee == nil ? memoryFullError : noError
}

// MARK: Views

// QUIRK: Mac OS X 10.5.8 (PowerPC) answered errInvalidPartCode, and no shape,
// for part 0 and part -5 without asking the view. Observed through
// HIViewCopyShape (HIView-macos-10.5.8-ppc.txt in Graphite's ReferenceTests);
// pinned by Load32.c.
/// HIViewCopyShape: a part's shape in the view's coordinates.
@c(HIViewCopyShape)
public func copyViewShape(_ view: OpaquePointer?, _ part: Int16, _ output: UnsafeMutablePointer<ShapeReference?>?) -> Int32 {
    with(view) { found in
        guard let output else { return parameterError }
        output.pointee = nil
        guard part != 0, part != -5 else { return invalidPart }
        let corner = registry.contentPoint(.zero, of: found)
        let area: Region
        if let custom = found.custom {
            guard let handle = NewRgn() else { return memoryFullError }
            defer { DisposeRgn(handle) }
            let status = definedRegion(of: found, custom, part: part, handle)
            guard status == noError else { return status }
            let answered = region(of: handle)
            // One in a compositing window answers in its own coordinates.
            area = registry.isCompositing(found.window) ? answered : answered.offsetBy(dh: 0 &- corner.h, dv: 0 &- corner.v)
        } else if let place = found.rect(ofPart: part) {
            area = Region(rect: place).offsetBy(dh: 0 &- corner.h, dv: 0 &- corner.v)
        } else {
            // No view here says what of it is opaque.
            guard part == -3 else { return invalidPart }
            area = Region()
        }
        return give(area, output)
    }
}

private func mark(_ view: OpaquePointer?, _ shape: ShapeReference?, _ body: (ControlModel, Region) -> Void) -> Int32 {
    with(view) { found in
        guard let area = region(ofShape: shape) else { return parameterError }
        let corner = registry.contentPoint(.zero, of: found)
        body(found, area.offsetBy(dh: corner.h, dv: corner.v))
        return noError
    }
}

@c(HIViewSetNeedsDisplayInShape)
public func setViewNeedsDisplay(_ view: OpaquePointer?, inShape shape: ShapeReference?, _ needs: UInt8) -> Int32 {
    mark(view, shape) { registry.setNeedsDisplay(needs != 0, in: $1, of: $0) }
}

@c(HIViewSetSubviewsNeedDisplayInShape)
public func setSubviewsNeedDisplay(_ view: OpaquePointer?, inShape shape: ShapeReference?, _ needs: UInt8) -> Int32 {
    mark(view, shape) { registry.setSubviewsNeedDisplay(needs != 0, in: $1, of: $0) }
}

// MARK: Windows

/// HIWindowCopyShape: a region of a window as a shape, in global coordinates
/// or from the window's top left.
@c(HIWindowCopyShape)
public func copyWindowShape(_ window: OpaquePointer?, _ code: UInt16, _ space: UInt32, _ output: UnsafeMutablePointer<ShapeReference?>?) -> Int32 {
    guard let found = windowModel(window) else { return WindowStatus.invalidWindow }
    guard let output else { return parameterError }
    output.pointee = nil
    guard let origin = coordinateOrigin(of: found, space: space) else { return parameterError }
    guard let part = WindowRegion(rawValue: code) else { return WindowStatus.regionCodeInvalid }
    return give(found.window.region(part).offsetBy(dh: Int16(clamping: -Int(origin.h)), dv: Int16(clamping: -Int(origin.v))), output)
}

/// HIWindowCopyAvailablePositioningShape: the screen below the menu bar.
/// There is one screen, whatever display is named, and no Dock on it.
@c(HIWindowCopyAvailablePositioningShape)
public func copyAvailablePositioningShape(_ display: UInt32, _ space: UInt32, _ output: UnsafeMutablePointer<ShapeReference?>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = nil
    guard space == 1 || space == 2 else { return parameterError }
    return give(Region(rect: WindowList.shared.availableBounds), output)
}
#endif
