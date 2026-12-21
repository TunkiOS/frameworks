#if os(macOS)
import Foundation

// Drawing with a context: when the context allows fonts to shrink, the text
// is measured at smaller scales, in steps of a twentieth, until it fits the
// rectangle or the smallest scale is reached; the scale used and the bounds
// of the text are kept in the context.

@objc @implementation
extension NSStringDrawingContext {
    private var minimumScale: CGFloat = 0
    private var usedScale: CGFloat = 1
    private var bounds: CGRect = .zero

    /// The smallest scale fonts may take.
    @objc var minimumScaleFactor: CGFloat {
        get { minimumScale }
        set { minimumScale = newValue }
    }
    /// The scale last used.
    @objc var actualScaleFactor: CGFloat { usedScale }
    /// The bounds last taken.
    @objc var totalBounds: CGRect { bounds }

    @nonobjc final func record(scale: CGFloat, bounds rect: CGRect) {
        usedScale = scale
        bounds = rect
    }
}

/// The text with every font scaled.
func scaled(_ string: NSAttributedString, by factor: CGFloat) -> NSAttributedString {
    guard factor != 1 else { return string }
    let copy = NSMutableAttributedString(attributedString: string)
    let whole = NSRange(location: 0, length: copy.length)
    var fonts: [(NSRange, NSFont)] = []
    copy.enumerateAttribute(.font, in: whole, options: []) { value, range, _ in
        let font = value as? NSFont ?? NSFont.font(withName: "Helvetica", size: 12)!
        fonts.append((range, font))
    }
    for (range, font) in fonts {
        copy.addAttribute(.font, value: NSFont.font(withName: font.fontName, size: font.pointSize * factor) ?? font, range: range)
    }
    return copy
}

/// The scale at which the text fits the size, no smaller than the context allows, and the bounds at that scale.
func fitting(_ string: NSAttributedString, size: CGSize, options: NSStringDrawingOptions, context: NSStringDrawingContext?) -> (scale: CGFloat, bounds: CGRect) {
    var scale: CGFloat = 1
    var rect = string.boundingRect(with: size, options: options)
    let minimum = context?.minimumScaleFactor ?? 0
    func fits(_ r: CGRect) -> Bool {
        (size.width <= 0 || r.width <= size.width + 0.5) && (size.height <= 0 || r.height <= size.height + 0.5)
    }
    guard minimum > 0, minimum < 1 else { return (1, rect) }
    // Measure unwrapped, so a line that is too wide shows as too wide.
    var measuring = options
    measuring.remove(.usesLineFragmentOrigin)
    func measure(_ s: NSAttributedString) -> CGRect {
        options.contains(.usesLineFragmentOrigin) ? s.boundingRect(with: CGSize(width: 0, height: 0), options: options) : s.boundingRect(with: size, options: measuring)
    }
    rect = measure(string)
    while !fits(rect) && scale - 0.05 >= minimum - 1e-9 {
        scale -= 0.05
        rect = measure(scaled(string, by: scale))
    }
    return (scale, rect)
}

@objc(NSExtendedStringDrawing) @implementation
extension NSString {
    /// Draws the string, shrunk as the context allows.
    @objc(drawWithRect:options:attributes:context:) func draw(with rect: CGRect, options: NSStringDrawingOptions, attributes: [NSAttributedString.Key: Any]?, context: NSStringDrawingContext?) {
        NSAttributedString(string: self as String, attributes: attributes).draw(with: rect, options: options, context: context)
    }

    /// The rectangle the string takes, shrunk as the context allows.
    @objc(boundingRectWithSize:options:attributes:context:) func boundingRect(with size: CGSize, options: NSStringDrawingOptions, attributes: [NSAttributedString.Key: Any]?, context: NSStringDrawingContext?) -> CGRect {
        NSAttributedString(string: self as String, attributes: attributes).boundingRect(with: size, options: options, context: context)
    }
}

@objc(NSExtendedStringDrawing) @implementation
extension NSAttributedString {
    /// Draws the text, shrunk as the context allows.
    @objc(drawWithRect:options:context:) func draw(with rect: CGRect, options: NSStringDrawingOptions, context: NSStringDrawingContext?) {
        let fit = fitting(self, size: rect.size, options: options, context: context)
        let text = scaled(self, by: fit.scale)
        text.draw(with: rect, options: options)
        context?.record(scale: fit.scale, bounds: text.boundingRect(with: rect.size, options: options).offsetBy(dx: rect.minX, dy: rect.minY))
    }

    /// The rectangle the text takes, shrunk as the context allows.
    @objc(boundingRectWithSize:options:context:) func boundingRect(with size: CGSize, options: NSStringDrawingOptions, context: NSStringDrawingContext?) -> CGRect {
        let fit = fitting(self, size: size, options: options, context: context)
        let rect = scaled(self, by: fit.scale).boundingRect(with: size, options: options)
        context?.record(scale: fit.scale, bounds: rect)
        return rect
    }
}
#endif
