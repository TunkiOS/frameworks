import Foundation
import CoreGraphics

/// A color's values, in an object of their own.
final class ColorComponents {
    var red: CGFloat = 0
    var green: CGFloat = 0
    var blue: CGFloat = 0
    var alpha: CGFloat = 0
    /// The gray level of a color made as a gray; nil for any other.
    var white: CGFloat?
    /// The Core Graphics color, made on first use.
    var cgColor: CGColor?
}

/// Converts hue, saturation and brightness, each from 0 to 1, to red, green and blue.
private func rgb(hue: CGFloat, saturation: CGFloat, brightness: CGFloat) -> (CGFloat, CGFloat, CGFloat) {
    let scaled = (hue - hue.rounded(.down)) * 6
    let sector = Int(scaled) % 6
    let fraction = scaled - scaled.rounded(.down)
    let low = brightness * (1 - saturation)
    let falling = brightness * (1 - saturation * fraction)
    let rising = brightness * (1 - saturation * (1 - fraction))
    switch sector {
    case 0: return (brightness, rising, low)
    case 1: return (falling, brightness, low)
    case 2: return (low, brightness, rising)
    case 3: return (low, falling, brightness)
    case 4: return (rising, low, brightness)
    default: return (brightness, low, falling)
    }
}

/// Prints a component the way `%g` does.
private func format(_ value: CGFloat) -> String {
    String(format: "%g", Double(value))
}

private func shade(_ white: CGFloat, _ alpha: CGFloat = 1) -> UIColor { UIColor(white: white, alpha: alpha) }
private func srgb(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat) -> UIColor {
    UIColor(red: red, green: green, blue: blue, alpha: 1)
}
/// A color given in 0...255 steps.
private func steps(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat) -> UIColor {
    srgb(red / 255, green / 255, blue / 255)
}

@objc @implementation
extension UIColor {
    @nonobjc private let parts = ColorComponents()

    @objc(initWithRed:green:blue:alpha:)
    init(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        super.init()
        parts.red = red
        parts.green = green
        parts.blue = blue
        parts.alpha = alpha
    }

    @objc(initWithWhite:alpha:)
    convenience init(white: CGFloat, alpha: CGFloat) {
        self.init(red: white, green: white, blue: white, alpha: alpha)
        parts.white = white
    }

    @objc(initWithHue:saturation:brightness:alpha:)
    convenience init(hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat) {
        let (r, g, b) = rgb(hue: hue, saturation: saturation, brightness: brightness)
        self.init(red: r, green: g, blue: b, alpha: alpha)
    }

    @objc(initWithCGColor:)
    convenience init(cgColor: CGColor) {
        let values = cgColor.components ?? []
        if values.count == 2 {
            self.init(white: values[0], alpha: values[1])
        } else if values.count >= 4 {
            self.init(red: values[0], green: values[1], blue: values[2], alpha: values[3])
        } else {
            self.init(white: 0, alpha: 0)
        }
    }

    @objc(colorWithRed:green:blue:alpha:)
    class func color(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) -> UIColor {
        UIColor(red: red, green: green, blue: blue, alpha: alpha)
    }
    @objc(colorWithWhite:alpha:)
    class func color(white: CGFloat, alpha: CGFloat) -> UIColor { UIColor(white: white, alpha: alpha) }
    @objc(colorWithHue:saturation:brightness:alpha:)
    class func color(hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat) -> UIColor {
        UIColor(hue: hue, saturation: saturation, brightness: brightness, alpha: alpha)
    }
    @objc(colorWithCGColor:)
    class func color(cgColor: CGColor) -> UIColor { UIColor(cgColor: cgColor) }
    @objc(colorWithDisplayP3Red:green:blue:alpha:)
    class func color(displayP3Red red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) -> UIColor {
        UIColor(red: red, green: green, blue: blue, alpha: alpha)
    }

    // Basic colors: the grays are gray colors, the rest RGB.
    @objc(blackColor) class var black: UIColor { shade(0) }
    @objc(darkGrayColor) class var darkGray: UIColor { shade(1.0 / 3) }
    @objc(lightGrayColor) class var lightGray: UIColor { shade(2.0 / 3) }
    @objc(whiteColor) class var white: UIColor { shade(1) }
    @objc(grayColor) class var gray: UIColor { shade(0.5) }
    @objc(redColor) class var red: UIColor { srgb(1, 0, 0) }
    @objc(greenColor) class var green: UIColor { srgb(0, 1, 0) }
    @objc(blueColor) class var blue: UIColor { srgb(0, 0, 1) }
    @objc(cyanColor) class var cyan: UIColor { srgb(0, 1, 1) }
    @objc(yellowColor) class var yellow: UIColor { srgb(1, 1, 0) }
    @objc(magentaColor) class var magenta: UIColor { srgb(1, 0, 1) }
    @objc(orangeColor) class var orange: UIColor { srgb(1, 0.5, 0) }
    @objc(purpleColor) class var purple: UIColor { srgb(0.5, 0, 0.5) }
    @objc(brownColor) class var brown: UIColor { srgb(0.6, 0.4, 0.2) }
    @objc(clearColor) class var clear: UIColor { shade(0, 0) }

    // System colors, in their light appearance.
    @objc(systemRedColor) class var systemRed: UIColor { steps(255, 59, 48) }
    @objc(systemOrangeColor) class var systemOrange: UIColor { steps(255, 149, 0) }
    @objc(systemYellowColor) class var systemYellow: UIColor { steps(255, 204, 0) }
    @objc(systemGreenColor) class var systemGreen: UIColor { steps(52, 199, 89) }
    @objc(systemTealColor) class var systemTeal: UIColor { steps(48, 176, 199) }
    @objc(systemBlueColor) class var systemBlue: UIColor { steps(0, 122, 255) }
    @objc(systemIndigoColor) class var systemIndigo: UIColor { steps(88, 86, 214) }
    @objc(systemPurpleColor) class var systemPurple: UIColor { steps(175, 82, 222) }
    @objc(systemPinkColor) class var systemPink: UIColor { steps(255, 45, 85) }
    @objc(systemGrayColor) class var systemGray: UIColor { steps(142, 142, 147) }
    @objc(systemGray2Color) class var systemGray2: UIColor { steps(174, 174, 178) }
    @objc(systemGray3Color) class var systemGray3: UIColor { steps(199, 199, 204) }
    @objc(systemGray4Color) class var systemGray4: UIColor { steps(209, 209, 214) }
    @objc(systemGray5Color) class var systemGray5: UIColor { steps(229, 229, 234) }
    @objc(systemGray6Color) class var systemGray6: UIColor { steps(242, 242, 247) }

    @objc(getRed:green:blue:alpha:)
    func getRed(_ red: UnsafeMutablePointer<CGFloat>?, green: UnsafeMutablePointer<CGFloat>?, blue: UnsafeMutablePointer<CGFloat>?, alpha: UnsafeMutablePointer<CGFloat>?) -> Bool {
        red?.pointee = parts.red
        green?.pointee = parts.green
        blue?.pointee = parts.blue
        alpha?.pointee = parts.alpha
        return true
    }

    /// Only a color made as a gray has a gray level.
    @objc(getWhite:alpha:)
    func getWhite(_ white: UnsafeMutablePointer<CGFloat>?, alpha: UnsafeMutablePointer<CGFloat>?) -> Bool {
        guard let level = parts.white else { return false }
        white?.pointee = level
        alpha?.pointee = parts.alpha
        return true
    }

    @objc(getHue:saturation:brightness:alpha:)
    func getHue(_ hue: UnsafeMutablePointer<CGFloat>?, saturation: UnsafeMutablePointer<CGFloat>?, brightness: UnsafeMutablePointer<CGFloat>?, alpha: UnsafeMutablePointer<CGFloat>?) -> Bool {
        let (r, g, b) = (parts.red, parts.green, parts.blue)
        let top = max(r, g, b), bottom = min(r, g, b), span = top - bottom
        var h: CGFloat = 0
        if span > 0 {
            if top == r { h = (g - b) / span } else if top == g { h = 2 + (b - r) / span } else { h = 4 + (r - g) / span }
            h /= 6
            if h < 0 { h += 1 }
        }
        hue?.pointee = h
        saturation?.pointee = top > 0 ? span / top : 0
        brightness?.pointee = top
        alpha?.pointee = parts.alpha
        return true
    }

    @objc(colorWithAlphaComponent:)
    func withAlphaComponent(_ alpha: CGFloat) -> UIColor {
        if let white = parts.white { return UIColor(white: white, alpha: alpha) }
        return UIColor(red: parts.red, green: parts.green, blue: parts.blue, alpha: alpha)
    }

    /// Makes the color the current context's fill color.
    @objc func setFill() {
        guard let context = GraphicsContexts.current else { return }
        context.setFillColor(cgColor)
        GraphicsContexts.stack.fillColors[ObjectIdentifier(context)] = self
    }

    /// Makes the color the current context's stroke color.
    @objc func setStroke() { GraphicsContexts.current?.setStrokeColor(cgColor) }

    /// Makes the color both the fill and the stroke color.
    @objc func set() {
        setFill()
        setStroke()
    }

    /// The Core Graphics color, made on first use and kept by this color.
    @objc(CGColor) var cgColor: CGColor {
        if let made = parts.cgColor { return made }
        let made: CGColor
        if let white = parts.white {
            made = CGColor(gray: white, alpha: parts.alpha)
        } else {
            made = CGColor(srgbRed: parts.red, green: parts.green, blue: parts.blue, alpha: parts.alpha)
        }
        parts.cgColor = made
        return made
    }

    /// Colors are equal when made the same way with the same values.
    @objc(isEqual:) public override func isEqual(_ other: Any?) -> Bool {
        guard let other = other as? UIColor else { return false }
        return (parts.white == nil) == (other.parts.white == nil)
            && parts.red == other.parts.red && parts.green == other.parts.green
            && parts.blue == other.parts.blue && parts.alpha == other.parts.alpha
    }

    @objc public override var hash: Int {
        var hasher = Hasher()
        hasher.combine(parts.red)
        hasher.combine(parts.green)
        hasher.combine(parts.blue)
        hasher.combine(parts.alpha)
        return hasher.finalize()
    }

    /// Colors never change, so a copy is the color itself.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    @objc public override var description: String {
        if let white = parts.white { return "UIExtendedGrayColorSpace \(format(white)) \(format(parts.alpha))" }
        return "UIExtendedSRGBColorSpace \(format(parts.red)) \(format(parts.green)) \(format(parts.blue)) \(format(parts.alpha))"
    }
}
