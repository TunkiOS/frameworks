import Foundation
import CoreGraphics

// The stack of contexts that UIKit's drawing goes to (colors, paths, images,
// strings), image contexts with their top-left origin, and the rectangle
// functions. Each thread has a stack of its own.

/// A thread's contexts, the current one last, and which of them are image contexts.
final class ContextStack {
    var contexts: [CGContext] = []
    var imageContexts: [CGContext] = []
    /// Pixels per point of each context made by `makeBitmapContext`, by object identity.
    var scales: [ObjectIdentifier: CGFloat] = [:]
    /// The color `UIColor.setFill` last made the fill color of a context.
    var fillColors: [ObjectIdentifier: UIColor] = [:]
}

enum GraphicsContexts {
    private static let key = "_compatUIGraphicsContextStack"

    /// The calling thread's stack.
    static var stack: ContextStack {
        let dictionary = Thread.current.threadDictionary
        if let found = dictionary[key] as? ContextStack { return found }
        let made = ContextStack()
        dictionary[key] = made
        return made
    }

    static var current: CGContext? { stack.contexts.last }

    /// Makes `context` current for the duration of `body`.
    static func drawing<Result>(in context: CGContext, _ body: () -> Result) -> Result {
        stack.contexts.append(context)
        defer {
            _ = stack.contexts.popLast()
            if !stack.contexts.contains(where: { $0 === context }) { stack.fillColors[ObjectIdentifier(context)] = nil }
        }
        return body()
    }

    /// A bitmap of a size in points at a scale, in sRGB, drawn into from its top left with y growing downward.
    /// An opaque bitmap starts black, a transparent one clear. Nil when the size has no pixels.
    /// An extended bitmap holds 16-bit floating-point extended sRGB, for colors outside sRGB.
    static func makeBitmapContext(size: CGSize, scale: CGFloat, opaque: Bool, extended: Bool = false) -> CGContext? {
        let width = Int((size.width * scale).rounded(.up)), height = Int((size.height * scale).rounded(.up))
        guard width > 0, height > 0, width < 1 << 15, height < 1 << 15,
              let space = CGColorSpace(name: extended ? CGColorSpace.extendedSRGB : CGColorSpace.sRGB) else { return nil }
        let bits: Int
        let info: UInt32
        if extended {
            bits = 16
            info = (opaque ? CGImageAlphaInfo.noneSkipLast : CGImageAlphaInfo.premultipliedLast).rawValue
                | CGBitmapInfo.floatComponents.rawValue | CGBitmapInfo.byteOrder16Little.rawValue
        } else {
            bits = 8
            info = (opaque ? CGImageAlphaInfo.noneSkipFirst : CGImageAlphaInfo.premultipliedFirst).rawValue
        }
        guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: bits, bytesPerRow: 0, space: space,
                                      bitmapInfo: info) else { return nil }
        if opaque {
            context.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: 1))
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        }
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: scale, y: -scale)
        ContextBase.settle(context)
        stack.scales[ObjectIdentifier(context)] = scale
        return context
    }

    /// The scale a context was made at; 1 for one that did not come from `makeBitmapContext`.
    static func scale(of context: CGContext) -> CGFloat { stack.scales[ObjectIdentifier(context)] ?? 1 }

    /// Whether a context came from `makeBitmapContext`.
    static func isOwn(_ context: CGContext) -> Bool { stack.scales[ObjectIdentifier(context)] != nil }
}

// The three functions that pass Core Foundation or Objective-C objects cannot be written as `@c @implementation`,
// so each exports the C name the header declares from a function of another name.

/// The current context, or nil.
@_cdecl("UIGraphicsGetCurrentContext")
public func _compatGraphicsCurrentContext() -> Unmanaged<CGContext>? { GraphicsContexts.current.map { Unmanaged.passUnretained($0) } }

/// Pushes a context, making it current.
@_cdecl("UIGraphicsPushContext")
public func _compatGraphicsPushContext(_ context: Unmanaged<CGContext>) { GraphicsContexts.stack.contexts.append(context.takeUnretainedValue()) }

/// Pops the current context.
@c @implementation
public func UIGraphicsPopContext() {
    let stack = GraphicsContexts.stack
    guard let context = stack.contexts.popLast() else { return }
    if !stack.contexts.contains(where: { $0 === context }) { stack.fillColors[ObjectIdentifier(context)] = nil }
}

/// Starts an image context at scale 1, with transparency.
@c @implementation
public func UIGraphicsBeginImageContext(_ size: CGSize) { UIGraphicsBeginImageContextWithOptions(size, false, 1) }

/// Starts an image context; scale 0 is the screen's.
@c @implementation
public func UIGraphicsBeginImageContextWithOptions(_ size: CGSize, _ opaque: Bool, _ scale: CGFloat) {
    let scale = scale > 0 ? scale : UIScreen.main.scale
    guard let context = GraphicsContexts.makeBitmapContext(size: size, scale: scale, opaque: opaque) else { return }
    GraphicsContexts.stack.imageContexts.append(context)
    GraphicsContexts.stack.contexts.append(context)
}

/// An image of the current image context.
@_cdecl("UIGraphicsGetImageFromCurrentImageContext")
public func _compatGraphicsImageFromContext() -> Unmanaged<UIImage>? {
    guard let context = GraphicsContexts.current, GraphicsContexts.stack.imageContexts.contains(where: { $0 === context }),
          let image = context.makeImage() else { return nil }
    return Unmanaged.passRetained(UIImage(cgImage: image, scale: GraphicsContexts.scale(of: context), orientation: .up)).autorelease()
}

/// Ends the latest image context.
@c @implementation
public func UIGraphicsEndImageContext() {
    let stack = GraphicsContexts.stack
    guard let context = stack.imageContexts.popLast() else { return }
    if let index = stack.contexts.lastIndex(where: { $0 === context }) { stack.contexts.remove(at: index) }
    stack.scales[ObjectIdentifier(context)] = nil
    stack.fillColors[ObjectIdentifier(context)] = nil
}

private func fill(_ rect: CGRect, mode: CGBlendMode) {
    guard let context = GraphicsContexts.current else { return }
    context.saveGState()
    context.setBlendMode(mode)
    context.fill(rect)
    context.restoreGState()
}

private func frame(_ rect: CGRect, mode: CGBlendMode) {
    guard let context = GraphicsContexts.current else { return }
    context.saveGState()
    context.setBlendMode(mode)
    context.setLineDash(phase: 0, lengths: [])
    context.setLineJoin(.miter)
    // QUIRK: the documentation speaks of the fill color, but the system's UIKit frames with the stroke color: with only
    // the fill color set to red the frame comes out black, and with only the stroke color set to blue it comes out blue.
    // Observed on macOS (Darwin 27.0), Mac Catalyst; pinned in DrawingTests.
    context.stroke(rect.insetBy(dx: 0.5, dy: 0.5), width: 1)
    context.restoreGState()
}

/// Fills a rectangle, replacing what is there.
@c @implementation
public func UIRectFill(_ rect: CGRect) { fill(rect, mode: .copy) }

/// Fills a rectangle in a blend mode.
@c @implementation
public func UIRectFillUsingBlendMode(_ rect: CGRect, _ blendMode: CGBlendMode) { fill(rect, mode: blendMode) }

/// Draws a frame inside a rectangle.
@c @implementation
public func UIRectFrame(_ rect: CGRect) { frame(rect, mode: .copy) }

/// Draws a frame inside a rectangle in a blend mode.
@c @implementation
public func UIRectFrameUsingBlendMode(_ rect: CGRect, _ blendMode: CGBlendMode) { frame(rect, mode: blendMode) }

/// Clips to a rectangle.
@c @implementation
public func UIRectClip(_ rect: CGRect) { GraphicsContexts.current?.clip(to: rect) }
