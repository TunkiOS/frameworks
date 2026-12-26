import CoreGraphics
import Foundation
import QuartzCorePrivate

// What layers that show what is behind them need of a drawing: a picture of everything drawn before the layer. A context
// cannot be asked for it, since it may not keep pixels and since layers with opacity or a shadow are drawn as groups. So
// the tree is drawn once more, into a bitmap of its own and only up to that layer. What such a layer shows is kept for
// the passes that follow, so each one costs one more pass, however many there are. Every pass goes over the same
// layers with the same values, which a moment keeps; a layer is told from others by the way to it, not by where it is.

@objc @implementation
extension CALayerMoment {
    /// The layers asked for, each with what it shows. The model is kept as well, so that its identity stays its own.
    @nonobjc private final var kept: [ObjectIdentifier: (model: CALayer, shown: CALayer)] = [:]

    @objc(moment) class func now() -> Self { unsafeDowncast(CALayerMoment(), to: Self.self) }

    @objc(shownLayerForLayer:) func shown(_ layer: CALayer) -> CALayer {
        if let known = kept[ObjectIdentifier(layer)] { return known.shown }
        let shown = layer.presentation() ?? layer
        kept[ObjectIdentifier(layer)] = (layer, shown)
        return shown
    }
}

@objc @implementation
extension CABackdropScene {
    /// Draws the tree again into another context, up to where the scene says it has ended.
    @nonobjc private final var draw: ((CGContext, CABackdropScene) -> Void)?
    /// The transform of the context when the drawing began, and the part of its device space that can be seen, which
    /// the pictures cover. `space` is the color space of their pixels.
    @nonobjc private final var start = CGAffineTransform.identity
    @nonobjc private final var area = CGRect.zero
    @nonobjc private final var space: CGColorSpace?
    /// What the caller had drawn before.
    @nonobjc private final var before: CGImage?
    /// From the device space of the context in use to that of the pictures.
    @nonobjc private final var shift = CGPoint.zero
    /// The way to the layer being drawn in the present pass, from the root.
    @nonobjc private final var way: [Step] = []
    /// The way to the layer the pass goes up to, and whether it has come to it.
    @nonobjc private final var end: [Step]?
    @nonobjc private final var reached = false
    /// The layers that a pass is being made for.
    @nonobjc private final var underway: Set<[Step]> = []
    @nonobjc private final var made: [[Step]: Picture] = [:]

    /// A layer on a way, and which of a replicator's copies of it.
    fileprivate struct Step: Hashable {
        let layer: ObjectIdentifier, instance: Int
    }

    /// What a layer shows, and the rectangle it was made for.
    fileprivate struct Picture {
        let image: CGImage, rect: CGRect
    }

    /// A scene for drawing a tree into a context, or nil when no layer of it looks at what is behind it.
    @objc(beginWithRoot:context:draw:)
    class func begin(root: CALayer, context: CGContext, draw: @escaping (CGContext, CABackdropScene) -> Void) -> Self? {
        guard root.usesFilters else { return nil }
        let transform = context.ctm
        var area = context.boundingBoxOfClipPath.applying(transform)
        let keepsPixels = context.data != nil
        if keepsPixels { area = area.intersection(CGRect(x: 0, y: 0, width: context.width, height: context.height)) }
        guard !area.isEmpty, !area.isInfinite else { return nil }
        area = area.integral
        guard area.width <= 16384, area.height <= 16384 else { return nil }
        let scene = unsafeDowncast(CABackdropScene(), to: Self.self)
        scene.draw = draw
        scene.start = transform
        scene.area = area
        scene.shift = CGPoint(x: -area.minX, y: -area.minY)
        scene.space = context.colorSpace.flatMap { $0.model == .rgb && $0.numberOfComponents == 3 ? $0 : nil }
        if keepsPixels { scene.before = context.makeImage() }
        return scene
    }

    /// Whether the pass has come to its end; what follows is not to be drawn.
    @objc var hasEnded: Bool { reached }

    /// Told of each layer about to be drawn, by its model; no when the pass ends there.
    @objc(enterLayer:instance:) func enter(_ layer: CALayer, instance: Int) -> Bool {
        guard !reached else { return false }
        way.append(Step(layer: ObjectIdentifier(layer), instance: instance))
        guard way == end else { return true }
        way.removeLast()
        reached = true
        return false
    }

    @objc(leaveLayer) func leave() { way.removeLast() }

    /// Whether the pass ends inside the layer entered last, whose opacity, shadow, mask and filters are then left out.
    ///
    /// QUIRK: a backdrop layer in a group that is half opaque shows the group's layers behind it as if the group were
    /// opaque, and then fades with it; observed with CARenderer on macOS 27.0, pinned by runBackdropTests.
    @objc var leadsToEnd: Bool { end?.starts(with: way) ?? false }

    // MARK: Backdrops

    /// Draws what is behind a backdrop layer through its filters, inside `outline`; no when the layer has no filter,
    /// and is drawn as other layers are.
    @objc(drawBackdropOfLayer:model:outline:inContext:)
    func drawBackdrop(of layer: CABackdropLayer, model: CALayer, outline: CGPath, in context: CGContext) -> Bool {
        let filters = layer.enabledFilters
        guard !filters.isEmpty else { return false }
        let transform = context.ctm, determinant = abs(transform.a * transform.d - transform.b * transform.c)
        guard determinant > 1e-9 else { return true }
        let scale = determinant.squareRoot()
        // Only what can be seen is worked out, and what a blur brings into it.
        let reach = CGFloat(filters.map(\.blurRadius).reduce(0, +) * 3)
        var part = layer.bounds.intersection(context.boundingBoxOfClipPath.insetBy(dx: -reach, dy: -reach))
        guard !part.isEmpty, !part.isInfinite else { return true }
        func pixels(_ length: CGFloat) -> Int { Int((length * scale).rounded(.up)) }
        func fits(_ rect: CGRect) -> Bool { (1...8192).contains(pixels(rect.width)) && (1...8192).contains(pixels(rect.height)) }
        guard fits(part) else { return true }

        // QUIRK: every copy that a replicator shows of a backdrop layer has the picture of the first copy, of what is
        // behind that one, and none when that one is out of sight; observed with CARenderer on macOS 27.0, pinned by
        // runBackdropTests.
        let first = way.map { Step(layer: $0.layer, instance: 0) }, isCopy = first != way

        // A pass that clips to less has made a smaller picture than is needed now. The new one has room for both, so
        // that passes with different clips do not go on making it in turn.
        var picture = made[first]
        let enough = isCopy || picture?.rect.insetBy(dx: -0.01 / scale, dy: -0.01 / scale).contains(part) ?? false
        if !enough, let both = picture?.rect.union(part), fits(both) { part = both }
        let width = pixels(part.width), height = pixels(part.height)
        if !enough, let behind = behind(way), let bitmap = bitmap(width: width, height: height) {
            part.size = CGSize(width: CGFloat(width) / scale, height: CGFloat(height) / scale)
            bitmap.scaleBy(x: scale, y: scale)
            bitmap.translateBy(x: -part.minX, y: -part.minY)
            bitmap.saveGState()
            bitmap.concatenate(shifted(transform).inverted())
            bitmap.draw(behind, in: CGRect(origin: .zero, size: area.size))
            bitmap.restoreGState()
            // QUIRK: the layer's background color lies over what is behind it before the filters, and its sublayers
            // over the filtered picture; observed with CARenderer on macOS 27.0, pinned by runBackdropTests.
            if let color = layer.backgroundColor {
                bitmap.setFillColor(color)
                bitmap.fill(part)
            }
            picture = Self.filtered(bitmap, by: filters, scale: Double(scale)).map { Picture(image: $0, rect: part) }
            made[way] = picture
        }
        guard let picture else { return true }
        context.saveGState()
        context.addPath(outline)
        context.clip()
        context.draw(picture.image, in: picture.rect)
        context.restoreGState()
        return true
    }

    // MARK: Filtered layers

    /// Draws a layer and what is in it, which `content` does, through the layer's filters; no when it has none and
    /// `content` is to be drawn as it is.
    @objc(drawLayer:model:inContext:content:)
    func draw(_ layer: CALayer, model: CALayer, in context: CGContext, content: (CGContext) -> Void) -> Bool {
        guard !(layer is CABackdropLayer), !leadsToEnd else { return false }
        let filters = layer.enabledFilters
        guard !filters.isEmpty else { return false }
        let transform = context.ctm
        let reach = CGFloat(filters.map(\.blurRadius).reduce(0, +) * 3) * abs(transform.a * transform.d - transform.b * transform.c).squareRoot()
        var seen = context.boundingBoxOfClipPath.applying(shifted(transform)).insetBy(dx: -reach, dy: -reach)
            .intersection(CGRect(origin: .zero, size: area.size)).integral
        guard !seen.isEmpty else { return true }
        var picture = made[way]
        let enough = picture?.rect.contains(seen) ?? false
        if !enough, let both = picture?.rect.union(seen) { seen = both }
        if !enough, let bitmap = bitmap(width: Int(seen.width), height: Int(seen.height)) {
            let looksBehind = filters.contains { $0.vibrancy != nil }
            let behind = looksBehind ? behind(way) : nil
            bitmap.translateBy(x: -seen.minX, y: -seen.minY)
            bitmap.concatenate(shifted(transform))
            let outer = shift
            shift = seen.origin
            content(bitmap)
            shift = outer
            let image = Self.filtered(bitmap, by: filters, scale: Double(abs(transform.a * transform.d - transform.b * transform.c).squareRoot()),
                                      over: behind?.cropping(to: CGRect(x: seen.minX, y: area.height - seen.maxY, width: seen.width, height: seen.height)))
            picture = image.map { Picture(image: $0, rect: seen) }
            made[way] = picture
        }
        guard let picture else { return true }
        context.saveGState()
        context.concatenate(shifted(transform).inverted())
        context.draw(picture.image, in: picture.rect)
        context.restoreGState()
        return true
    }

    // MARK: Pictures

    /// A context's transform to the device space of the pictures.
    @nonobjc private final func shifted(_ transform: CGAffineTransform) -> CGAffineTransform {
        transform.concatenating(CGAffineTransform(translationX: shift.x, y: shift.y))
    }

    /// A clear bitmap with the pictures' kind of pixels.
    @nonobjc private final func bitmap(width: Int, height: Int) -> CGContext? {
        func make(_ space: CGColorSpace?) -> CGContext? {
            space.flatMap { CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: $0,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) }
        }
        return make(space) ?? make(CGColorSpace(name: CGColorSpace.sRGB))
    }

    /// Everything drawn before the layer that a way leads to; nil when that is being drawn already.
    @nonobjc private final func behind(_ goal: [Step]) -> CGImage? {
        guard let draw, !underway.contains(goal), let bitmap = bitmap(width: Int(area.width), height: Int(area.height)) else { return nil }
        if let before { bitmap.draw(before, in: CGRect(x: -area.minX, y: -area.minY, width: CGFloat(before.width), height: CGFloat(before.height))) }
        bitmap.concatenate(start.concatenating(CGAffineTransform(translationX: -area.minX, y: -area.minY)))
        let outer = (shift, way, end, reached)
        (shift, way, end, reached) = (.zero, [], goal, false)
        underway.insert(goal)
        draw(bitmap, self)
        underway.remove(goal)
        (shift, way, end, reached) = outer
        return bitmap.makeImage()
    }

    /// The pixels of a bitmap through filters, in order. A vibrancy lays them over `behind`, a picture of the same size.
    @nonobjc private final class func filtered(_ bitmap: CGContext, by filters: [FilterState], scale: Double, over behind: CGImage? = nil) -> CGImage? {
        guard var picture = pixels(of: bitmap) else { return nil }
        for filter in filters {
            if let vibrancy = filter.vibrancy {
                guard let behind, let space = bitmap.colorSpace,
                      let copy = CGContext(data: nil, width: bitmap.width, height: bitmap.height, bitsPerComponent: 8, bytesPerRow: bitmap.width * 4,
                                           space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { continue }
                copy.draw(behind, in: CGRect(x: 0, y: 0, width: bitmap.width, height: bitmap.height))
                if let backdrop = pixels(of: copy) { picture = backdrop.vibrant(picture, vibrancy) }
            } else if filter.blurRadius > 0 {
                picture.blur(radius: filter.blurRadius * scale, keepsEdges: filter.keepsEdges)
            } else if let matrix = filter.colorMatrix {
                picture.apply(matrix)
            }
        }
        guard let space = bitmap.colorSpace, let provider = CGDataProvider(data: Data(picture.pixels) as CFData) else { return nil }
        return CGImage(width: picture.width, height: picture.height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: picture.width * 4,
                       space: space, bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    }

    @nonobjc private final class func pixels(of bitmap: CGContext) -> PixelPicture? {
        guard let data = bitmap.data else { return nil }
        let count = bitmap.width * bitmap.height * 4
        return PixelPicture(width: bitmap.width, height: bitmap.height,
                            pixels: Array(UnsafeRawBufferPointer(start: data, count: count)))
    }
}

extension CALayer {
    /// The filters of the layer that are on and that this framework knows; Core Image's are not among them.
    @nonobjc final var enabledFilters: [FilterState] {
        (filters ?? []).compactMap { ($0 as? CAFilter)?.filter }.filter { $0.enabled && $0.isDrawn }
    }

    /// Whether the layer, or one in it that shows, has filters to draw.
    @nonobjc final var usesFilters: Bool {
        guard !isHidden else { return false }
        if !enabledFilters.isEmpty { return true }
        return sublayers?.contains { $0.usesFilters } ?? false
    }
}
