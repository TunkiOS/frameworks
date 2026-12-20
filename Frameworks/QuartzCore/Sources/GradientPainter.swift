import CoreGraphics
import Foundation

// A gradient layer's colors, spread along a line or out from a point.

extension LayerRenderer {
    func paintGradient(_ layer: CAGradientLayer, tint: Tint) {
        guard let space = CGColorSpace(name: "kCGColorSpaceGenericRGB" as CFString) else { return }
        // The colors are read as the numbers they hold, in the generic RGB space, whatever
        // space each was made in. QUIRK: a gradient of sRGB red drawn into an sRGB bitmap
        // came out (255, 37, 0), which is what generic RGB red is in sRGB, and sRGB blue
        // came out (4, 50, 255); observed with the system's layer on macOS 27 and pinned
        // by the gradient test in RenderTests.
        var components: [CGFloat] = []
        var count = 0
        for entry in layer.colors ?? [] {
            guard CFGetTypeID(entry as CFTypeRef) == CGColor.typeID else { continue }
            let color = tinted(entry as! CGColor, by: tint)
            let parts = color.components ?? []
            switch parts.count {
            case 4: components += parts
            case 2: components += [parts[0], parts[0], parts[0], parts[1]]
            default:
                guard let srgb = CGColorSpace(name: CGColorSpace.sRGB), let converted = color.converted(to: srgb, intent: .defaultIntent, options: nil),
                      let rgb = converted.components, rgb.count == 4 else { continue }
                components += rgb
            }
            count += 1
        }
        guard count > 0 else { return }
        var locations: [CGFloat]
        if let given = layer.locations, given.count == count {
            locations = given.map { CGFloat($0.doubleValue) }
        } else {
            locations = (0..<count).map { count == 1 ? 0 : CGFloat($0) / CGFloat(count - 1) }
        }
        // Stops must not run backward.
        for i in locations.indices.dropFirst() { locations[i] = max(locations[i], locations[i - 1]) }
        guard let gradient = CGGradient(colorSpace: space, colorComponents: components, locations: locations, count: count) else { return }

        let b = layer.bounds
        guard b.width > 0, b.height > 0 else { return }
        // Unit coordinates count up in the layer's own direction.
        func point(_ unit: CGPoint) -> CGPoint { CGPoint(x: b.minX + unit.x * b.width, y: b.minY + unit.y * b.height) }
        let start = point(layer.startPoint), end = point(layer.endPoint)
        ctx.saveGState()
        defer { ctx.restoreGState() }
        let extend: CGGradientDrawingOptions = [.drawsBeforeStartLocation, .drawsAfterEndLocation]
        switch layer.type.rawValue {
        case "radial":
            // An ellipse around the start point reaching the end point's distance on each axis.
            let rx = abs(end.x - start.x), ry = abs(end.y - start.y)
            guard rx > 0, ry > 0 else { return }
            ctx.translateBy(x: start.x, y: start.y)
            ctx.scaleBy(x: rx, y: ry)
            ctx.drawRadialGradient(gradient, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: 1, options: extend)
        case "conic":
            // CoreGraphics has no angular gradient, and none is drawn.
            return
        default:
            ctx.drawLinearGradient(gradient, start: start, end: end, options: extend)
        }
    }
}
