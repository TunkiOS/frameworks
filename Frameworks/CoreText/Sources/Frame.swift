import CoreGraphics
@_exported import CoreText
internal import CoreTextPrivate
import Foundation

/// What a CTFramesetterRef is to: a string to set in shapes.
final class NativeFramesetter: NSObject {
    let typesetter: NativeTypesetter

    init(_ typesetter: NativeTypesetter) { self.typesetter = typesetter }

    @objc(_cfTypeID) func cfTypeID() -> UInt { NativeTextTypeID.framesetter }
}

/// What a CTFrameRef is to: lines set in a shape.
final class NativeFrame: NSObject {
    let frame: TextFrame
    let path: CGPath
    let attributes: NSDictionary?
    let lines: [NativeLine]
    private(set) lazy var lineArray = lines as NSArray

    init(_ frame: TextFrame, of string: ShapedString, path: CGPath, attributes: NSDictionary?) {
        (self.frame, self.path, self.attributes) = (frame, path, attributes)
        lines = frame.lines.map { NativeLine($0, of: string, token: string) }
    }

    @objc(_cfTypeID) func cfTypeID() -> UInt { NativeTextTypeID.frame }

    /// Draws each line where it goes; vertical ones turned a quarter clockwise.
    func draw(in context: CGContext) {
        for (line, origin) in zip(lines, frame.origins) {
            let place = CGPoint(x: frame.corner.x + origin.x, y: frame.corner.y + origin.y)
            guard frame.isVertical else {
                context.moveText(to: place)
                line.draw(in: context)
                continue
            }
            context.saveGState()
            // QUIRK: the text position is left as it is in the turned line. Observed on macOS 27.0.1 with frames of both directions; checkVerticalFrames pins it.
            context.concatenate(CGAffineTransform(a: 0, b: -1, c: 1, d: 0, tx: 0, ty: 0))
            context.moveText(to: CGPoint(x: -place.y, y: place.x))
            line.draw(in: context)
            context.restoreGState()
        }
    }
}

/// What a frame's attributes, or a hole's, say.
private extension NSDictionary {
    var progression: TextFrame.Progression {
        switch number(kCTFrameProgressionAttributeName) ?? 0 {
        case 0: .topToBottom
        case 2: .leftToRight
        default: .rightToLeft
        }
    }

    func outline(_ path: CGPath) -> TextFrame.Outline {
        TextFrame.Outline(path.elements, isWinding: number(kCTFramePathFillRuleAttributeName) == 1, width: number(kCTFramePathWidthAttributeName) ?? 0)
    }

    /// What text goes around: paths, or dictionaries of one and its attributes.
    var exclusions: [TextFrame.Outline] {
        let clippings = (self[kCTFrameClippingPathsAttributeName] as? [AnyObject] ?? []) + [self[kCTFramePathClippingPathAttributeName] as AnyObject?].compactMap { $0 }
        return clippings.compactMap { clipping in
            if let dictionary = clipping as? NSDictionary { return (dictionary[kCTFramePathClippingPathAttributeName] as AnyObject?).flatMap(CGPath.of).map { dictionary.outline($0) } }
            return CGPath.of(clipping).map { TextFrame.Outline($0.elements) }
        }.filter { !$0.elements.isEmpty }
    }
}

private extension CGPath {
    static func of(_ object: AnyObject) -> CGPath? { CFGetTypeID(object) == CGPath.typeID ? (object as! CGPath) : nil }

    var elements: [TextFrame.Element] {
        var elements: [TextFrame.Element] = []
        withUnsafeMutablePointer(to: &elements) { elements in
            apply(info: elements) { elements, element in
                let points = element.pointee.points
                func point(_ index: Int) -> TextFrame.Place { TextFrame.Place(x: points[index].x, y: points[index].y) }
                let element: TextFrame.Element = switch element.pointee.type {
                case .moveToPoint: .move(to: point(0))
                case .addLineToPoint: .line(to: point(0))
                case .addQuadCurveToPoint: .quadCurve(to: point(1), control: point(0))
                case .addCurveToPoint: .curve(to: point(2), control1: point(0), control2: point(1))
                default: .close
                }
                elements?.assumingMemoryBound(to: [TextFrame.Element].self).pointee.append(element)
            }
        }
        return elements
    }
}

/// The type of framesetters.
@c(CTFramesetterGetTypeID)
public func framesetterTypeID() -> UInt { NativeTextTypeID.framesetter }

/// Shapes an attributed string, to set it in shapes.
@c(CTFramesetterCreateWithAttributedString)
public func createFramesetter(_ string: OpaquePointer?) -> OpaquePointer? {
    guard let string: NSAttributedString = object(string) else { return nil }
    return retained(ShapedString(string).map { NativeFramesetter(NativeTypesetter($0)) })
}

/// Makes a framesetter of a string that is shaped already.
@c(CTFramesetterCreateWithTypesetter)
public func createFramesetter(typesetter: OpaquePointer?) -> OpaquePointer? { object(typesetter, as: NativeTypesetter.self).flatMap { retained(NativeFramesetter($0)) } }

/// The typesetter a framesetter makes its lines with.
@c(CTFramesetterGetTypesetter)
public func framesetterTypesetter(_ framesetter: OpaquePointer?) -> OpaquePointer? { unretained(object(framesetter, as: NativeFramesetter.self)?.typesetter) }

/// Sets some characters, or all from the first on if the range has no length, in a path as far as they fit.
@c(CTFramesetterCreateFrame)
public func createFrame(_ framesetter: OpaquePointer?, _ range: CFRange, _ path: OpaquePointer?, _ attributes: OpaquePointer?) -> OpaquePointer? {
    guard let string = object(framesetter, as: NativeFramesetter.self)?.typesetter.string, let path = object(path, as: AnyObject.self).flatMap(CGPath.of) else { return nil }
    let attributes: NSDictionary? = object(attributes), settings = attributes ?? [:]
    let frame = string.text.frame(string.text.characters(range.location, range.length), in: settings.outline(path), around: settings.exclusions, progression: settings.progression)
    return retained(NativeFrame(frame, of: string, path: path, attributes: attributes))
}

/// The room some characters take, and how many of them that has, within limits where those are positive.
@c(CTFramesetterSuggestFrameSizeWithConstraints)
public func suggestFrameSize(_ framesetter: OpaquePointer?, _ range: CFRange, _ attributes: OpaquePointer?, _ constraints: CGSize, _ fit: UnsafeMutablePointer<CFRange>?) -> CGSize {
    guard let text = object(framesetter, as: NativeFramesetter.self)?.typesetter.string.text else { return .zero }
    let size = text.suggestedSize(text.characters(range.location, range.length), width: constraints.width, height: constraints.height,
                                  progression: object(attributes, as: NSDictionary.self)?.progression ?? .topToBottom)
    fit?.pointee = CFRange(size.range)
    return CGSize(width: size.width, height: size.height)
}

private func frame(_ reference: OpaquePointer?) -> NativeFrame? { object(reference) }

/// The type of frames.
@c(CTFrameGetTypeID)
public func frameTypeID() -> UInt { NativeTextTypeID.frame }

/// The characters a frame was made for.
@c(CTFrameGetStringRange)
public func frameRange(_ reference: OpaquePointer?) -> CFRange { CFRange(frame(reference)?.frame.range ?? 0 ..< 0) }

/// The characters that fit in a frame.
@c(CTFrameGetVisibleStringRange)
public func frameVisibleRange(_ reference: OpaquePointer?) -> CFRange { CFRange(frame(reference)?.frame.visibleRange ?? 0 ..< 0) }

/// The path a frame was made in.
@c(CTFrameGetPath)
public func framePath(_ reference: OpaquePointer?) -> OpaquePointer? { unretained(frame(reference)?.path) }

/// The attributes a frame was made with.
@c(CTFrameGetFrameAttributes)
public func frameAttributes(_ reference: OpaquePointer?) -> OpaquePointer? { unretained(frame(reference)?.attributes) }

/// A frame's lines, in the order they are read.
@c(CTFrameGetLines)
public func frameLines(_ reference: OpaquePointer?) -> OpaquePointer? { unretained(frame(reference)?.lineArray) }

/// Copies where some lines start, from the left and bottom of the box around the path; to the last line if the range has no length.
@c(CTFrameGetLineOrigins)
public func frameOrigins(_ reference: OpaquePointer?, _ range: CFRange, _ buffer: UnsafeMutablePointer<CGPoint>?) {
    guard let origins = frame(reference)?.frame.origins, let buffer, range.location >= 0, range.length >= 0, range.location <= origins.count,
          range.length <= origins.count - range.location else { return }
    for (index, origin) in origins[range.location...].prefix(range.length > 0 ? range.length : origins.count).enumerated() { buffer[index] = CGPoint(x: origin.x, y: origin.y) }
}

/// Draws a frame's lines, where its path is.
@c(CTFrameDraw)
public func drawFrame(_ reference: OpaquePointer?, _ context: OpaquePointer?) {
    guard let frame = frame(reference), let context = graphicsContext(context) else { return }
    frame.draw(in: context)
}
