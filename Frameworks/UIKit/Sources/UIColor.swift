import Foundation
import CoreGraphics
import CoreImage
import ObjectiveC
import UIKitPrivate

/// A color's values, in an object of their own.
///
/// Colors may be shared between threads. The values are written only while the
/// color that owns them is being made, before anyone else can see it; the one
/// value filled in later, the Core Graphics color, is kept under a lock.
final class ColorComponents: @unchecked Sendable {
    var red: CGFloat = 0
    var green: CGFloat = 0
    var blue: CGFloat = 0
    var alpha: CGFloat = 0
    /// Whether the color was made with nothing, so that it has no values.
    var isEmpty = false
    /// The gray level of a color made as a gray; nil for any other.
    var white: CGFloat?
    /// Guards the Core Graphics colors of all colors.
    private static let cacheLock = NSLock()
    private var madeCGColor: CGColor?
    /// The Core Graphics color, made on first use.
    var cgColor: CGColor? {
        get { ColorComponents.cacheLock.withLock { madeCGColor } }
        set { ColorComponents.cacheLock.withLock { madeCGColor = newValue } }
    }

    /// Keeps a Core Graphics color made for these values, unless another thread kept one first, and
    /// answers the one kept.
    func keep(_ made: CGColor) -> CGColor {
        ColorComponents.cacheLock.withLock {
            if let known = madeCGColor { return known }
            madeCGColor = made
            return made
        }
    }
    /// What gives a dynamic color its value for a trait collection.
    var provider: ((UITraitCollection) -> UIColor)?
    /// The palette name of a system color.
    var systemName: String?
    /// The image a pattern color repeats.
    var pattern: UIImage?
    /// The dynamic color and alpha a dynamic color was made from by
    /// `colorWithAlphaComponent:`.
    var modifiedBase: UIColor?
    var modifiedAlpha: CGFloat = 1
    /// The linear exposure of a brighter-than-white color; 1 for others.
    var headroom: CGFloat = 1
    /// The Core Graphics color a color was made from, unless it is in one of the spaces colors made of components have.
    var given: CGColor?
    /// The Display P3 components a P3 color was made from.
    var displayP3: [CGFloat]?
    /// The Core Image color a color was made from.
    var ciColor: CIColor?
    /// The prominence of a color made by `colorWithProminence:`, and the
    /// color it was made from.
    var prominence = 0
    var prominenceBase: UIColor?

    func take(from other: ColorComponents) {
        red = other.red
        green = other.green
        blue = other.blue
        alpha = other.alpha
        isEmpty = other.isEmpty
        white = other.white
        cgColor = other.cgColor
        provider = other.provider
        systemName = other.systemName
        pattern = other.pattern
        modifiedBase = other.modifiedBase
        modifiedAlpha = other.modifiedAlpha
        headroom = other.headroom
        displayP3 = other.displayP3
        given = other.given
        ciColor = other.ciColor
        prominence = other.prominence
        prominenceBase = other.prominenceBase
    }
}

/// The colors registered by name, for colorNamed:.
enum NamedColors {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var colors: [String: UIColor] = [:]

    static func find(_ name: String) -> UIColor? {
        lock.lock(); defer { lock.unlock() }
        return colors[name]
    }

    static func set(_ color: UIColor?, for name: String) {
        lock.lock(); defer { lock.unlock() }
        colors[name] = color
    }
}

/// A system color from the palette: dynamic, taking the value for the
/// style and contrast of the traits it is resolved with.
private func system(_ name: String) -> UIColor {
    let color = UIColor { traits in
        let appearance = ColorAppearance(userInterfaceStyle: traits.userInterfaceStyle.rawValue,
                                         accessibilityContrast: traits.accessibilityContrast.rawValue)
        let value = SystemColorPalette.value(name, in: appearance) ?? ColorValue(red: 0, green: 0, blue: 0, alpha: 1)
        return UIColor(red: CGFloat(value.red), green: CGFloat(value.green), blue: CGFloat(value.blue), alpha: CGFloat(value.alpha))
    }
    color.parts.systemName = name
    return color
}

/// Draws one tile of a pattern color's image.
private func drawPatternTile(_ info: UnsafeMutableRawPointer?, _ context: CGContext) {
    guard let info else { return }
    let image = Unmanaged<UIImage>.fromOpaque(info).takeUnretainedValue()
    guard let cgImage = image.cgImage else { return }
    context.draw(cgImage, in: CGRect(origin: .zero, size: image.size))
}

private func releasePatternImage(_ info: UnsafeMutableRawPointer?) {
    guard let info else { return }
    Unmanaged<UIImage>.fromOpaque(info).release()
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
    @nonobjc final let parts = ColorComponents()

    /// The values this color has now: a dynamic color's for the current traits.
    @nonobjc final var effective: ColorComponents {
        if parts.isEmpty { return overriddenParts() }
        guard let provider = parts.provider else { return parts }
        return provider(UITraitCollection.current).effective
    }

    /// Makes a color with no values, for a subclass that gives a Core Graphics color of its own.
    ///
    /// QUIRK: a color made with nothing can be described, resolved and compared with, answers `getRed`, `getWhite`
    /// and `getHue` with yes and no values, whatever its class overrides, and raises an invalid argument exception
    /// when its values are needed: drawn with, given to a view, copied, archived or hashed. A view takes a subclass
    /// that overrides `cgColor` as that color, and an override that asks this class for the color gets the exception.
    /// Such a subclass still cannot be set as the fill or stroke color itself, and has no fainter form.
    /// Observed on Mac Catalyst 27.0, pinned by runNewColorTests and runColorSubclassTests.
    @objc override init() {
        super.init()
        parts.isEmpty = true
    }

    /// The values of a color made with nothing: those of the Core Graphics color its class gives, if it does. This
    /// class's own `cgColor` does not ask, since the class's may have called it.
    @nonobjc private final func overriddenParts() -> ColorComponents {
        let getter = #selector(getter: UIColor.cgColor)
        if class_getMethodImplementation(type(of: self), getter) != class_getMethodImplementation(UIColor.self, getter) {
            return UIColor(cgColor: cgColor).parts
        }
        raiseWithoutValues()
        return parts
    }

    /// An alpha a color can have.
    ///
    /// QUIRK: an alpha below 0 is 0 and one above 1 is 1, and the other components stay as they are. Observed with five ways to make a
    /// color on Mac Catalyst 27.0, pinned by runGivenColorTests.
    @nonobjc private static func alphaInRange(_ alpha: CGFloat) -> CGFloat { min(max(alpha, 0), 1) }

    /// Raises the exception a color with no values gives.
    @nonobjc private final func raiseWithoutValues() {
        NSException(name: .invalidArgumentException,
                    reason: "The color \(self) was made with init, and has no values: make it with components, a CGColor, a pattern image or a name.").raise()
    }

    @objc(initWithRed:green:blue:alpha:)
    init(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        super.init()
        parts.red = red
        parts.green = green
        parts.blue = blue
        parts.alpha = UIColor.alphaInRange(alpha)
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

    /// Makes a color of a Core Graphics color, which it keeps, and whose values in the extended sRGB or gray space it answers.
    ///
    /// QUIRK: the color equals another made from an equal Core Graphics color and none made of components, unless the Core Graphics
    /// color is in the extended sRGB or extended gray space, the ones of colors made of components. Observed with colors in thirteen spaces
    /// on Mac Catalyst 27.0, pinned by runGivenColorTests.
    @objc(initWithCGColor:)
    convenience init(cgColor: CGColor) {
        let space = cgColor.colorSpace
        let isGray = space?.model == .monochrome, own = isGray ? CGColorSpace.extendedGray : CGColorSpace.extendedSRGB
        var values = cgColor.components ?? []
        if space?.name != own, let target = CGColorSpace(name: own), let found = cgColor.converted(to: target, intent: .defaultIntent, options: nil)?.components {
            values = found
        }
        if values.count == 2 {
            self.init(white: values[0], alpha: values[1])
        } else if values.count >= 4 {
            self.init(red: values[0], green: values[1], blue: values[2], alpha: values[3])
        } else {
            self.init(white: 0, alpha: 0)
        }
        if space?.name != own {
            parts.given = cgColor
            parts.cgColor = cgColor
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
        UIColor(displayP3Red: red, green: green, blue: blue, alpha: alpha)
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

    // System colors: dynamic, from the palette observed on the system.
    @objc(systemRedColor) class var systemRed: UIColor { system("systemRed") }
    @objc(systemOrangeColor) class var systemOrange: UIColor { system("systemOrange") }
    @objc(systemYellowColor) class var systemYellow: UIColor { system("systemYellow") }
    @objc(systemGreenColor) class var systemGreen: UIColor { system("systemGreen") }
    @objc(systemTealColor) class var systemTeal: UIColor { system("systemTeal") }
    @objc(systemBlueColor) class var systemBlue: UIColor { system("systemBlue") }
    @objc(systemIndigoColor) class var systemIndigo: UIColor { system("systemIndigo") }
    @objc(systemPurpleColor) class var systemPurple: UIColor { system("systemPurple") }
    @objc(systemPinkColor) class var systemPink: UIColor { system("systemPink") }
    @objc(systemGrayColor) class var systemGray: UIColor { system("systemGray") }
    @objc(systemGray2Color) class var systemGray2: UIColor { system("systemGray2") }
    @objc(systemGray3Color) class var systemGray3: UIColor { system("systemGray3") }
    @objc(systemGray4Color) class var systemGray4: UIColor { system("systemGray4") }
    @objc(systemGray5Color) class var systemGray5: UIColor { system("systemGray5") }
    @objc(systemGray6Color) class var systemGray6: UIColor { system("systemGray6") }

    @objc(systemBrownColor) class var systemBrown: UIColor { system("systemBrown") }
    @objc(systemMintColor) class var systemMint: UIColor { system("systemMint") }
    @objc(systemCyanColor) class var systemCyan: UIColor { system("systemCyan") }
    @objc(tintColor) class var tintColor: UIColor { system("tintColor") }
    @objc(labelColor) class var label: UIColor { system("label") }
    @objc(secondaryLabelColor) class var secondaryLabel: UIColor { system("secondaryLabel") }
    @objc(tertiaryLabelColor) class var tertiaryLabel: UIColor { system("tertiaryLabel") }
    @objc(quaternaryLabelColor) class var quaternaryLabel: UIColor { system("quaternaryLabel") }
    @objc(linkColor) class var link: UIColor { system("link") }
    @objc(placeholderTextColor) class var placeholderText: UIColor { system("placeholderText") }
    @objc(separatorColor) class var separator: UIColor { system("separator") }
    @objc(opaqueSeparatorColor) class var opaqueSeparator: UIColor { system("opaqueSeparator") }
    @objc(systemBackgroundColor) class var systemBackground: UIColor { system("systemBackground") }
    @objc(secondarySystemBackgroundColor) class var secondarySystemBackground: UIColor { system("secondarySystemBackground") }
    @objc(tertiarySystemBackgroundColor) class var tertiarySystemBackground: UIColor { system("tertiarySystemBackground") }
    @objc(systemGroupedBackgroundColor) class var systemGroupedBackground: UIColor { system("systemGroupedBackground") }
    @objc(secondarySystemGroupedBackgroundColor) class var secondarySystemGroupedBackground: UIColor { system("secondarySystemGroupedBackground") }
    @objc(tertiarySystemGroupedBackgroundColor) class var tertiarySystemGroupedBackground: UIColor { system("tertiarySystemGroupedBackground") }
    @objc(systemFillColor) class var systemFill: UIColor { system("systemFill") }
    @objc(secondarySystemFillColor) class var secondarySystemFill: UIColor { system("secondarySystemFill") }
    @objc(tertiarySystemFillColor) class var tertiarySystemFill: UIColor { system("tertiarySystemFill") }
    @objc(quaternarySystemFillColor) class var quaternarySystemFill: UIColor { system("quaternarySystemFill") }
    @objc(groupTableViewBackgroundColor) class var groupTableViewBackground: UIColor { system("systemGroupedBackground") }

    // MARK: Dynamic, pattern and named colors

    @objc(colorWithDynamicProvider:)
    class func color(dynamicProvider: @escaping (UITraitCollection) -> UIColor) -> UIColor { UIColor(dynamicProvider: dynamicProvider) }

    @objc(initWithDynamicProvider:)
    convenience init(dynamicProvider: @escaping (UITraitCollection) -> UIColor) {
        self.init(red: 0, green: 0, blue: 0, alpha: 0)
        parts.provider = dynamicProvider
    }

    @objc(resolvedColorWithTraitCollection:)
    func resolvedColor(with traitCollection: UITraitCollection) -> UIColor {
        guard let provider = parts.provider else { return self }
        return provider(traitCollection).resolvedColor(with: traitCollection)
    }

    @objc(colorWithPatternImage:)
    class func color(patternImage image: UIImage) -> UIColor { UIColor(patternImage: image) }

    @objc(initWithPatternImage:)
    convenience init(patternImage image: UIImage) {
        self.init(red: 0, green: 0, blue: 0, alpha: 1)
        parts.pattern = image
    }

    /// The color registered under the name, or nil.
    @objc(colorNamed:) class func color(named name: String) -> UIColor? { UIColor(named: name) }

    /// The color registered under the name, resolved for the traits when
    /// they are given; nil if no color has the name.
    @objc(colorNamed:inBundle:compatibleWithTraitCollection:) class func color(named name: String, in bundle: Bundle?, compatibleWith traitCollection: UITraitCollection?) -> UIColor? { UIColor(named: name, in: bundle, compatibleWith: traitCollection) }

    @objc(_compatRegisterColor:named:) class func _compatRegister(_ color: UIColor?, named name: String) {
        NamedColors.set(color, for: name)
    }

    /// A Core Graphics pattern color repeating an image at its size in points.
    ///
    /// A pattern's space is the base space of the context (see ContextBase). In one UIKit made, the tiles start from the origin its
    /// drawing started with, wherever that has been moved to.
    /// QUIRK: in a bitmap a program made itself the tiles start at the bottom left and stand on their heads, also where the program
    /// has turned the context over; observed on Mac Catalyst 27.0, pinned by runPatternContextTests and runContextShadowTests.
    /// - Parameter start: the space the drawing started in, where that could not be made the base space.
    @nonobjc static func patternColor(_ image: UIImage, from start: CGAffineTransform? = nil) -> CGColor {
        var callbacks = CGPatternCallbacks(version: 0, drawPattern: drawPatternTile, releaseInfo: releasePatternImage)
        let size = image.size
        let info = Unmanaged.passRetained(image).toOpaque()
        let matrix = PatternTiles.matrix(tileHeight: Double(size.height), in: start.map { [$0.a, $0.b, $0.c, $0.d, $0.tx, $0.ty].map(Double.init) }).map { CGFloat($0) }
        guard size.width > 0, size.height > 0,
              let pattern = CGPattern(info: info, bounds: CGRect(origin: .zero, size: size), matrix: CGAffineTransform(a: matrix[0], b: matrix[1], c: matrix[2], d: matrix[3], tx: matrix[4], ty: matrix[5]),
                                      xStep: size.width, yStep: size.height, tiling: .constantSpacing,
                                      isColored: true, callbacks: &callbacks),
              let space = CGColorSpace(patternBaseSpace: nil) else {
            Unmanaged<UIImage>.fromOpaque(info).release()
            return CGColor(gray: 0, alpha: 0)
        }
        var alpha: CGFloat = 1
        return CGColor(patternSpace: space, pattern: pattern, components: &alpha) ?? CGColor(gray: 0, alpha: 0)
    }

    @objc(getRed:green:blue:alpha:)
    func getRed(_ red: UnsafeMutablePointer<CGFloat>?, green: UnsafeMutablePointer<CGFloat>?, blue: UnsafeMutablePointer<CGFloat>?, alpha: UnsafeMutablePointer<CGFloat>?) -> Bool {
        // A color made with nothing answers yes and gives nothing (see init).
        guard !parts.isEmpty else { return true }
        let values = effective
        guard values.pattern == nil else { return false }
        red?.pointee = values.red
        green?.pointee = values.green
        blue?.pointee = values.blue
        alpha?.pointee = values.alpha
        return true
    }

    /// The level of a gray, and how light any other color is.
    ///
    /// QUIRK: a color that is no gray has the level of the gray of its luminance: 0.509 for red, as the gray's own curve has it with the
    /// shares of the three primaries under a D50 white, also for values past 0 and 1. Observed with fifteen colors on Mac Catalyst 27.0,
    /// pinned by runGivenColorTests.
    @objc(getWhite:alpha:)
    func getWhite(_ white: UnsafeMutablePointer<CGFloat>?, alpha: UnsafeMutablePointer<CGFloat>?) -> Bool {
        // As in getRed.
        guard !parts.isEmpty else { return true }
        let values = effective
        guard values.pattern == nil else { return false }
        white?.pointee = values.white ?? CGFloat(ColorConversion.grayLevel(red: Double(values.red), green: Double(values.green), blue: Double(values.blue)))
        alpha?.pointee = values.alpha
        return true
    }

    @objc(getHue:saturation:brightness:alpha:)
    func getHue(_ hue: UnsafeMutablePointer<CGFloat>?, saturation: UnsafeMutablePointer<CGFloat>?, brightness: UnsafeMutablePointer<CGFloat>?, alpha: UnsafeMutablePointer<CGFloat>?) -> Bool {
        // As in getRed.
        guard !parts.isEmpty else { return true }
        let values = effective
        guard values.pattern == nil else { return false }
        let (r, g, b) = (values.red, values.green, values.blue)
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
        alpha?.pointee = values.alpha
        return true
    }

    @objc(colorWithAlphaComponent:)
    func withAlphaComponent(_ alpha: CGFloat) -> UIColor! {
        if let provider = parts.provider {
            let modified = UIColor { provider($0).withAlphaComponent(alpha) }
            modified.parts.modifiedBase = self
            modified.parts.modifiedAlpha = alpha
            return modified
        }
        if parts.isEmpty { return nil }
        let values = effective
        if let pattern = values.pattern { return UIColor(patternImage: pattern) }
        if let faded = values.given?.copy(alpha: UIColor.alphaInRange(alpha)) { return UIColor(cgColor: faded) }
        if let white = values.white { return UIColor(white: white, alpha: alpha) }
        return UIColor(red: values.red, green: values.green, blue: values.blue, alpha: alpha)
    }

    /// Makes the color the current context's fill color.
    @objc func setFill() {
        if parts.isEmpty { raiseWithoutValues() }
        guard let context = GraphicsContexts.current else { return }
        context.setFillColor(color(in: context))
        GraphicsContexts.stack.fillColors[ObjectIdentifier(context)] = self
    }

    /// Makes the color the current context's stroke color.
    @objc func setStroke() {
        if parts.isEmpty { raiseWithoutValues() }
        guard let context = GraphicsContexts.current else { return }
        context.setStrokeColor(color(in: context))
    }

    /// The Core Graphics color for a context.
    @nonobjc private final func color(in context: CGContext) -> CGColor {
        guard let image = effective.pattern, let start = ContextBase.start(of: context) else { return cgColor }
        return UIColor.patternColor(image, from: start)
    }

    /// Makes the color both the fill and the stroke color.
    @objc func set() {
        setFill()
        setStroke()
    }

    /// The Core Graphics color, made on first use and kept by the color it
    /// resolves to; a pattern color's is a pattern of its image.
    @objc(CGColor) var cgColor: CGColor {
        if parts.isEmpty { raiseWithoutValues() }
        let parts = effective
        if let made = parts.cgColor { return made }
        let made: CGColor
        if let image = parts.pattern {
            made = UIColor.patternColor(image)
        } else if let white = parts.white {
            // QUIRK: a gray is one of gamma 2.2, so that 0.5 draws as 128 of 255, and not of the generic gray's 1.8; observed with
            // the color's own CGColor and in a drawn pixel on Mac Catalyst 27.0, pinned by runGrayColorTests.
            made = CGColorSpace(name: CGColorSpace.extendedGray).flatMap { CGColor(colorSpace: $0, components: [white, parts.alpha]) }
                ?? CGColor(gray: white, alpha: parts.alpha)
        } else if let extended = CGColorSpace(name: CGColorSpace.extendedSRGB),
                  let color = CGColor(colorSpace: extended, components: [parts.red, parts.green, parts.blue, parts.alpha]) {
            made = color
        } else {
            made = CGColor(srgbRed: parts.red, green: parts.green, blue: parts.blue, alpha: parts.alpha)
        }
        return parts.keep(made)
    }

    /// Colors are equal when made the same way with the same values; a
    /// system color equals the same system color, a dynamic color with its
    /// alpha changed one made from an equal color with the same alpha,
    /// another dynamic color only itself, and a pattern color one of the
    /// same image.
    @objc(isEqual:) public override func isEqual(_ other: Any?) -> Bool {
        guard let other = other as? UIColor else { return false }
        if parts.isEmpty { raiseWithoutValues() }
        if other.parts.isEmpty { return false }
        if parts.provider != nil || other.parts.provider != nil {
            if let base = parts.modifiedBase, let otherBase = other.parts.modifiedBase {
                return parts.modifiedAlpha == other.parts.modifiedAlpha && base.isEqual(otherBase)
            }
            return other === self || (parts.systemName != nil && parts.systemName == other.parts.systemName)
        }
        if parts.pattern != nil || other.parts.pattern != nil { return parts.pattern == other.parts.pattern }
        if parts.given != nil || other.parts.given != nil { return parts.given == other.parts.given }
        return (parts.white == nil) == (other.parts.white == nil)
            && parts.red == other.parts.red && parts.green == other.parts.green
            && parts.blue == other.parts.blue && parts.alpha == other.parts.alpha
    }

    @objc public override var hash: Int {
        if parts.isEmpty { raiseWithoutValues() }
        if let name = parts.systemName { return name.hashValue }
        if let base = parts.modifiedBase { return base.hash ^ parts.modifiedAlpha.hashValue }
        if parts.provider != nil { return ObjectIdentifier(self).hashValue }
        var hasher = Hasher()
        hasher.combine(parts.red)
        hasher.combine(parts.green)
        hasher.combine(parts.blue)
        hasher.combine(parts.alpha)
        return hasher.finalize()
    }

    @objc class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:) public func encode(with coder: NSCoder) { encodeColor(with: coder) }

    @objc(initWithCoder:) public required convenience init?(coder: NSCoder) {
        self.init(red: 0, green: 0, blue: 0, alpha: 0)
        parts.take(from: UIColor.decodedParts(from: coder))
    }

    /// Colors never change, so a copy is the color itself.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        if parts.isEmpty { raiseWithoutValues() }
        return self
    }

    @objc public override var description: String {
        if parts.isEmpty { return "<\(NSStringFromClass(type(of: self))): \(String(format: "%p", unsafeBitCast(self, to: Int.self)))>" }
        if let name = parts.systemName { return "<UIDynamicSystemColor: \(String(format: "%p", unsafeBitCast(self, to: Int.self))); name = \(name)Color>" }
        if let base = parts.prominenceBase {
            let names = ["primary", "secondary", "tertiary", "quaternary"]
            return "<UIDynamicModifiedColor: \(String(format: "%p", unsafeBitCast(self, to: Int.self))); prominence = \(names[parts.prominence]), baseColor = \(base)>"
        }
        if parts.provider != nil { return "<UIDynamicProviderColor: \(String(format: "%p", unsafeBitCast(self, to: Int.self)))>" }
        if parts.pattern != nil { return "UIPatternColor" }
        if let given = parts.given, let space = given.colorSpace, let values = given.components {
            let models: [CGColorSpaceModel: String] = [.monochrome: "Monochrome", .rgb: "RGB", .cmyk: "CMYK", .lab: "Lab"]
            if let model = models[space.model] { return "kCGColorSpaceModel\(model) " + values.map(format).joined(separator: " ") }
        }
        if let ci = parts.ciColor { return "CIColor \(format(ci.red)) \(format(ci.green)) \(format(ci.blue)) \(format(ci.alpha))" }
        if let p3 = parts.displayP3 { return "UIDisplayP3ColorSpace " + p3.map(format).joined(separator: " ") }
        if parts.headroom > 1 {
            return "kCGColorSpaceModelRGB \(format(parts.red)) \(format(parts.green)) \(format(parts.blue)) \(format(parts.alpha)) contentHeadroom=\(format(parts.headroom))"
        }
        if let white = parts.white { return "UIExtendedGrayColorSpace \(format(white)) \(format(parts.alpha))" }
        return "UIExtendedSRGBColorSpace \(format(parts.red)) \(format(parts.green)) \(format(parts.blue)) \(format(parts.alpha))"
    }
}

/// The members the SDK declares in its `UIColorSystemColors` category without availability.
@objc(UIColorSystemColors) @implementation
extension UIColor {
    @objc(lightTextColor) class var lightText: UIColor { system("lightText") }
    @objc(darkTextColor) class var darkText: UIColor { system("darkText") }
}

extension UIColor {
    /// The Swift initializer for the class method `+colorNamed`.
    public convenience init?(named name: String) {
        self.init(named: name, in: nil, compatibleWith: nil)
    }

    /// The Swift initializer for the class method `+colorNamed`.
    public convenience init?(named name: String, in bundle: Bundle?, compatibleWith traitCollection: UITraitCollection?) {
        guard var found = NamedColors.find(name) else { return nil }
        if let traitCollection { found = found.resolvedColor(with: traitCollection) }
        self.init(red: 0, green: 0, blue: 0, alpha: 0)
        parts.take(from: found.parts)
    }
}
