#if os(macOS)
import AppKitPrivate
import Foundation
import CoreGraphics

private final class GradientState {
    var space = NSColorSpace.sRGB
    var ramp = GradientRamp(stops: [])
    var stopColors: [NSColor] = []
}

@objc @implementation
extension NSGradient {
    @nonobjc private var state = GradientState()
    @nonobjc private final var space: NSColorSpace {
        get { state.space }
        set { state.space = newValue }
    }
    @nonobjc private final var ramp: GradientRamp {
        get { state.ramp }
        set { state.ramp = newValue }
    }
    @nonobjc private final var stopColors: [NSColor] {
        get { state.stopColors }
        set { state.stopColors = newValue }
    }

    /// Makes a gradient from a color at 0 to a color at 1, in the sRGB color space.
    @objc(initWithStartingColor:endingColor:) convenience init?(starting startingColor: NSColor, ending endingColor: NSColor) {
        self.init(colors: [startingColor, endingColor], atLocations: nil, colorSpace: .sRGB)
    }

    /// Makes a gradient with the colors evenly spread, in the sRGB color space.
    @objc(initWithColors:) convenience init?(colors colorArray: [NSColor]) {
        self.init(colors: colorArray, atLocations: nil, colorSpace: .sRGB)
    }

    /// Makes a gradient from colors and locations. The colors are converted to the color space and the stops sorted by location.
    @objc(initWithColors:atLocations:colorSpace:) init?(colors colorArray: [NSColor], atLocations locations: UnsafePointer<CGFloat>?, colorSpace: NSColorSpace) {
        super.init()
        space = colorSpace
        var stops: [GradientStop] = []
        var converted: [NSColor] = []
        let last = Double(max(colorArray.count - 1, 1))
        for (index, color) in colorArray.enumerated() {
            guard let inSpace = color.usingColorSpace(colorSpace) else { return nil }
            var components = [CGFloat](repeating: 0, count: inSpace.numberOfComponents)
            inSpace.getComponents(&components)
            let location = locations.map { Double($0[index]) } ?? Double(index) / last
            stops.append(GradientStop(location: location, components: components.map { Double($0) }))
            converted.append(inSpace)
        }
        // A single stop is given a twin; the colors follow the stops' order.
        let order = stops.enumerated().sorted {
            $0.element.location == $1.element.location ? $0.offset < $1.offset : $0.element.location < $1.element.location
        }.map(\.offset)
        ramp = GradientRamp(stops: stops)
        stopColors = order.map { converted[$0] }
        if converted.count == 1 { stopColors.append(converted[0]) }
    }

    /// Reads the color space, colors and locations from an archive.
    @objc(initWithCoder:) public required convenience init?(coder: NSCoder) {
        guard let colorSpace = coder.decodeObject(of: NSColorSpace.self, forKey: "NSGradientColorSpace"),
              let flat = coder.decodeObject(of: [NSArray.self, NSNumber.self], forKey: "NSGradientComponents") as? [Double],
              let locations = coder.decodeObject(of: [NSArray.self, NSNumber.self], forKey: "NSGradientLocations") as? [Double] else { return nil }
        let count = colorSpace.numberOfColorComponents + 1
        guard count > 0, flat.count == count * locations.count else { return nil }
        let colors = locations.indices.map { i in
            NSColor.color(colorSpace: colorSpace, components: Array(flat[i * count..<(i + 1) * count]).map { CGFloat($0) }, count: count)
        }
        let spread = locations.map { CGFloat($0) }
        self.init(colors: colors, atLocations: spread, colorSpace: colorSpace)
    }

    /// Writes the color space, the components and the locations to an archive.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(space, forKey: "NSGradientColorSpace")
        coder.encode(ramp.stops.flatMap(\.components) as NSArray, forKey: "NSGradientComponents")
        coder.encode(ramp.stops.map(\.location) as NSArray, forKey: "NSGradientLocations")
    }

    /// Gradient archives accept only secure coding objects.
    @objc class var supportsSecureCoding: Bool { true }

    /// A gradient is not changed once made, so a copy is the gradient itself.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    /// The color space of the stops.
    @objc var colorSpace: NSColorSpace { space }

    /// The number of stops.
    @objc var numberOfColorStops: Int { ramp.stops.count }

    /// Gives the color and the location of a stop; an index out of range raises, as an array's does.
    @objc(getColor:location:atIndex:)
    func getColor(_ color: AutoreleasingUnsafeMutablePointer<NSColor>?, location: UnsafeMutablePointer<CGFloat>?, at index: Int) {
        guard ramp.stops.indices.contains(index) else {
            NSException(name: .rangeException, reason: "index \(index) beyond bounds [0 .. \(ramp.stops.count - 1)]", userInfo: nil).raise()
            return
        }
        color?.pointee = stopColors[index]
        location?.pointee = CGFloat(ramp.stops[index].location)
    }

    /// The color at a location.
    @objc(interpolatedColorAtLocation:) func interpolatedColor(atLocation location: CGFloat) -> NSColor {
        let components = ramp.components(at: Double(location)).map { CGFloat($0) }
        return NSColor.color(colorSpace: space, components: components, count: components.count)
    }

    /// The Core Graphics gradient over the stops, with locations held to 0 through 1.
    @nonobjc private final func makeGradient() -> CGGradient? {
        let flat = ramp.stops.flatMap { $0.components.map { CGFloat($0) } }
        let locations = ramp.stops.map { CGFloat(min(max($0.location, 0), 1)) }
        guard let cgSpace = space.cgColorSpace else { return nil }
        return CGGradient(colorSpace: cgSpace, colorComponents: flat, locations: locations, count: locations.count)
    }

    @nonobjc private final func options(_ options: NSGradient.DrawingOptions) -> CGGradientDrawingOptions {
        var result: CGGradientDrawingOptions = []
        if options.contains(.drawsBeforeStartingLocation) { result.insert(.drawsBeforeStartLocation) }
        if options.contains(.drawsAfterEndingLocation) { result.insert(.drawsAfterEndLocation) }
        return result
    }

    /// Draws the gradient along the line between two points.
    @objc(drawFromPoint:toPoint:options:)
    func draw(from startingPoint: NSPoint, to endingPoint: NSPoint, options drawing: NSGradient.DrawingOptions) {
        guard let context = NSGraphicsContext.current, let gradient = makeGradient() else { return }
        context.cgContext.drawLinearGradient(gradient, start: startingPoint, end: endingPoint, options: options(drawing))
    }

    /// Draws the gradient across the rectangle at the angle.
    @objc(drawInRect:angle:) func draw(in rect: NSRect, angle: CGFloat) {
        guard let context = NSGraphicsContext.current, rect.width > 0, rect.height > 0, let gradient = makeGradient() else { return }
        let axis = GradientRamp.axis(in: (rect.minX, rect.minY, rect.width, rect.height), angle: Double(angle))
        let cg = context.cgContext
        cg.saveGState()
        cg.clip(to: rect)
        cg.drawLinearGradient(gradient, start: CGPoint(x: axis.start.x, y: axis.start.y), end: CGPoint(x: axis.end.x, y: axis.end.y),
                              options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        cg.restoreGState()
    }

    /// Draws the gradient across the path's bounds, inside the path.
    @objc(drawInBezierPath:angle:) func draw(in path: NSBezierPath, angle: CGFloat) {
        guard let context = NSGraphicsContext.current else { return }
        context.saveGraphicsState()
        path.addClip()
        draw(in: path.bounds, angle: angle)
        context.restoreGraphicsState()
    }

    /// Draws the gradient between two circles.
    @objc(drawFromCenter:radius:toCenter:radius:options:)
    func draw(fromCenter startCenter: NSPoint, radius startRadius: CGFloat, toCenter endCenter: NSPoint, radius endRadius: CGFloat, options drawing: NSGradient.DrawingOptions) {
        guard let context = NSGraphicsContext.current, let gradient = makeGradient() else { return }
        context.cgContext.drawRadialGradient(gradient, startCenter: startCenter, startRadius: startRadius, endCenter: endCenter,
                                             endRadius: endRadius, options: options(drawing))
    }

    /// Draws a gradient out of a point of the rectangle to its farthest corner.
    @objc(drawInRect:relativeCenterPosition:) func draw(in rect: NSRect, relativeCenterPosition: NSPoint) {
        guard let context = NSGraphicsContext.current, rect.width > 0, rect.height > 0, let gradient = makeGradient() else { return }
        let center = CGPoint(x: rect.midX + relativeCenterPosition.x * rect.width / 2, y: rect.midY + relativeCenterPosition.y * rect.height / 2)
        let radius = [CGPoint(x: rect.minX, y: rect.minY), CGPoint(x: rect.maxX, y: rect.minY),
                      CGPoint(x: rect.minX, y: rect.maxY), CGPoint(x: rect.maxX, y: rect.maxY)]
            .map { hypot($0.x - center.x, $0.y - center.y) }.max() ?? 0
        let cg = context.cgContext
        cg.saveGState()
        cg.clip(to: rect)
        cg.drawRadialGradient(gradient, startCenter: center, startRadius: 0, endCenter: center, endRadius: radius,
                              options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        cg.restoreGState()
    }

    /// Draws the radial gradient across the path's bounds, inside the path.
    @objc(drawInBezierPath:relativeCenterPosition:) func draw(in path: NSBezierPath, relativeCenterPosition: NSPoint) {
        guard let context = NSGraphicsContext.current else { return }
        context.saveGraphicsState()
        path.addClip()
        draw(in: path.bounds, relativeCenterPosition: relativeCenterPosition)
        context.restoreGraphicsState()
    }
}
#endif
