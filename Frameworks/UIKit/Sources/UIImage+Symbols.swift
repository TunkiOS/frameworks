import Foundation
import CoreGraphics
import UIKitPrivate

// System symbol images: CacaoSymbols' drawings, through UIKitPrivate's
// layout, drawn black in a square at the screen's scale, as templates.

/// Draws and keeps the system symbol images, by name and configuration.
enum SymbolImages {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var drawn: [Key: UIImage] = [:]

    private struct Key: Hashable {
        var name: String
        var values: SymbolConfigurationValues
    }

    /// The symbol with a name in a configuration, or nil for a name without
    /// a drawing.
    ///
    /// QUIRK: asking again for the same name and configuration gives the
    /// same image object; observed on Mac Catalyst 27.0, pinned by
    /// runSymbolImageTests.
    static func image(named name: String, configuration: UIImage.Configuration?) -> UIImage? {
        let symbolConfiguration = UIImage.SymbolConfiguration.unspecified.applying(configuration)
        let key = Key(name: name, values: symbolConfiguration.record.symbol)
        lock.lock()
        if let image = drawn[key] {
            lock.unlock()
            return image
        }
        lock.unlock()
        guard let shapes = SymbolImageLayout.shapes(named: name) else { return nil }
        let image = draw(shapes, layout: layout(of: symbolConfiguration), configuration: symbolConfiguration)
        image.record.symbolName = name
        lock.lock(); defer { lock.unlock() }
        if let other = drawn[key] { return other }
        drawn[key] = image
        return image
    }

    /// The layout a configuration asks for: its point size, or its text
    /// style's, or the default; its scale; its weight.
    static func layout(of configuration: UIImage.SymbolConfiguration) -> SymbolImageLayout {
        let values = configuration.record.symbol
        var pointSize = values.pointSize
        if pointSize <= 0, let style = values.textStyle {
            pointSize = Double(UIFont.preferredFont(forTextStyle: UIFont.TextStyle(rawValue: style)).pointSize)
        }
        return SymbolImageLayout(pointSize: pointSize, scale: values.scale, weight: values.weight)
    }

    /// The shapes drawn black, filled or stroked, with knockouts cleared, in
    /// a padded square at the main screen's scale.
    ///
    /// QUIRK: a symbol image has the main screen's scale whatever the traits
    /// it is asked for; observed on Mac Catalyst 27.0, pinned by
    /// runSymbolImageTests.
    private static func draw(_ shapes: [SymbolShape], layout: SymbolImageLayout, configuration: UIImage.SymbolConfiguration) -> UIImage {
        let scale = UIScreen.main.scale
        let side = max(Int((CGFloat(layout.imageSide) * scale).rounded()), 1)
        let image: CGImage? = {
            guard let context = CGContext(data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: 0,
                                          space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
            // Top-left, then the unit square inside the padding.
            context.translateBy(x: 0, y: CGFloat(side))
            context.scaleBy(x: 1, y: -1)
            let offset = CGFloat(layout.padding) * scale
            let drawing = CGFloat(layout.drawingSide) * scale
            context.translateBy(x: offset, y: offset)
            context.scaleBy(x: drawing, y: drawing)
            context.setFillColor(CGColor(gray: 0, alpha: 1))
            context.setStrokeColor(CGColor(gray: 0, alpha: 1))
            context.setLineWidth(CGFloat(layout.lineWidth))
            context.setLineCap(.round)
            context.setLineJoin(.round)
            for shape in shapes {
                context.setBlendMode(shape.isKnockout ? .clear : .normal)
                context.addPath(CGPath.make(shape.steps))
                if shape.isFilled { context.fillPath() } else { context.strokePath() }
            }
            return context.makeImage()
        }()
        let made = image.map { UIImage(cgImage: $0, scale: scale, orientation: .up) } ?? UIImage()
        made.record.isSymbol = true
        made.record.configuration = configuration
        let capHeight = UIFont.systemFont(ofSize: CGFloat(layout.pointSize)).capHeight
        made.record.baseline = CGFloat(layout.baselineOffset(capHeight: Double(capHeight)))
        return made
    }
}

extension CGPath {
    /// A path of a symbol shape's steps.
    static func make(_ steps: [SymbolShape.Step]) -> CGPath {
        let path = CGMutablePath()
        for step in steps {
            switch step {
            case let .move(x, y): path.move(to: CGPoint(x: x, y: y))
            case let .line(x, y): path.addLine(to: CGPoint(x: x, y: y))
            case let .quadCurve(x, y, cx, cy): path.addQuadCurve(to: CGPoint(x: x, y: y), control: CGPoint(x: cx, y: cy))
            case let .curve(x, y, c1x, c1y, c2x, c2y):
                path.addCurve(to: CGPoint(x: x, y: y), control1: CGPoint(x: c1x, y: c1y), control2: CGPoint(x: c2x, y: c2y))
            case .close: path.closeSubpath()
            }
        }
        return path
    }
}

extension UIImage {
    /// Whether an image view shows the image as a stencil of its tint: a
    /// template image, or a symbol image left to decide.
    ///
    /// QUIRK: a symbol image's rendering mode stays automatic; an image view
    /// tints it, but drawing it directly draws it black; observed on Mac
    /// Catalyst 27.0, pinned by runSymbolImageTests.
    @nonobjc final var drawsAsTemplate: Bool {
        record.renderingMode == .alwaysTemplate || (record.renderingMode == .automatic && record.isSymbol)
    }
}
