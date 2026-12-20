import CoreGraphics
import CoreImagePrivate
import Foundation

/// The four components of a color, in memory that outlives every read of `components`.
final class ColorComponents {
    let pointer = UnsafeMutablePointer<CGFloat>.allocate(capacity: 4)
    let space: CGColorSpace

    init(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat, space: CGColorSpace) {
        pointer[0] = red
        pointer[1] = green
        pointer[2] = blue
        pointer[3] = alpha
        self.space = space
    }

    deinit { pointer.deallocate() }
}

extension CGColorSpace {
    /// The sRGB color space.
    static var sRGBSpace: CGColorSpace { CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB() }
}

@objc @implementation
extension CIColor {
    @nonobjc private var made: ColorComponents? = nil

    /// The components, made as black if no initializer has run.
    @nonobjc private final var parts: ColorComponents {
        if let made { return made }
        let black = ColorComponents(0, 0, 0, 1, space: .sRGBSpace)
        made = black
        return black
    }

    @nonobjc private final func store(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat, _ space: CGColorSpace) {
        made = ColorComponents(r, g, b, a, space: space)
    }

    /// Makes a color from a `CGColor`: gray and alpha, or red, green, blue and alpha.
    @objc(initWithCGColor:)
    init(cgColor color: CGColor) {
        super.init()
        let source = color.colorSpace?.model == .rgb ? color : (color.converted(to: .sRGBSpace, intent: .defaultIntent, options: nil) ?? color)
        let values = source.components ?? []
        switch values.count {
        case 4...: store(values[0], values[1], values[2], values[3], source.colorSpace ?? .sRGBSpace)
        case 3: store(values[0], values[1], values[2], 1, source.colorSpace ?? .sRGBSpace)
        case 2: store(values[0], values[0], values[0], values[1], .sRGBSpace)
        case 1: store(values[0], values[0], values[0], 1, .sRGBSpace)
        default: store(0, 0, 0, 1, .sRGBSpace)
        }
    }

    /// Makes a color from its components, in sRGB.
    @objc(initWithRed:green:blue:alpha:)
    convenience init(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        self.init(components: red, green, blue, alpha, space: .sRGBSpace)
    }

    /// Makes an opaque color from its components, in sRGB.
    @objc(initWithRed:green:blue:)
    convenience init(red: CGFloat, green: CGFloat, blue: CGFloat) {
        self.init(components: red, green, blue, 1, space: .sRGBSpace)
    }

    /// Makes a color from its components in the given color space; nil if the space is not an RGB one.
    @objc(initWithRed:green:blue:alpha:colorSpace:)
    convenience init?(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat, colorSpace: CGColorSpace) {
        guard colorSpace.model == .rgb else { return nil }
        self.init(components: red, green, blue, alpha, space: colorSpace)
    }

    /// Makes an opaque color from its components in the given color space; nil if the space is not an RGB one.
    @objc(initWithRed:green:blue:colorSpace:)
    convenience init?(red: CGFloat, green: CGFloat, blue: CGFloat, colorSpace: CGColorSpace) {
        guard colorSpace.model == .rgb else { return nil }
        self.init(components: red, green, blue, 1, space: colorSpace)
    }

    /// Makes a color from components and a space.
    @nonobjc convenience init(components r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat, space: CGColorSpace) {
        self.init(cgColor: CGColor(colorSpace: space, components: [r, g, b, a]) ?? CGColor(srgbRed: r, green: g, blue: b, alpha: a))
    }

    @objc(colorWithCGColor:) class func color(cgColor color: CGColor) -> Self { self.init(cgColor: color) }
    @objc(colorWithRed:green:blue:alpha:) class func color(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) -> Self {
        self.init(red: red, green: green, blue: blue, alpha: alpha)
    }
    @objc(colorWithRed:green:blue:) class func color(red: CGFloat, green: CGFloat, blue: CGFloat) -> Self {
        self.init(red: red, green: green, blue: blue)
    }
    @objc(colorWithRed:green:blue:alpha:colorSpace:)
    class func color(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat, colorSpace: CGColorSpace) -> Self? {
        self.init(red: red, green: green, blue: blue, alpha: alpha, colorSpace: colorSpace)
    }
    @objc(colorWithRed:green:blue:colorSpace:)
    class func color(red: CGFloat, green: CGFloat, blue: CGFloat, colorSpace: CGColorSpace) -> Self? {
        self.init(red: red, green: green, blue: blue, colorSpace: colorSpace)
    }
    @objc(colorWithString:) class func color(string representation: String) -> Self {
        let c = TextValues.colorComponents(in: representation)
        return self.init(red: c.0, green: c.1, blue: c.2, alpha: c.3)
    }

    /// The number of components: always four.
    @objc var numberOfComponents: Int { 4 }
    /// The components: red, green, blue and alpha.
    @objc var components: UnsafePointer<CGFloat> { UnsafePointer(parts.pointer) }
    /// The alpha component.
    @objc var alpha: CGFloat { parts.pointer[3] }
    /// The color space of the components.
    @objc var colorSpace: CGColorSpace { parts.space }
    /// The red component.
    @objc var red: CGFloat { parts.pointer[0] }
    /// The green component.
    @objc var green: CGFloat { parts.pointer[1] }
    /// The blue component.
    @objc var blue: CGFloat { parts.pointer[2] }

    /// The components as text, such as "1 0.5 0.25 1".
    @objc var stringRepresentation: String { (0..<4).map { TextValues.format(parts.pointer[$0]) }.joined(separator: " ") }

    @objc(blackColor) class var black: CIColor { CIColor(red: 0, green: 0, blue: 0, alpha: 1) }
    @objc(whiteColor) class var white: CIColor { CIColor(red: 1, green: 1, blue: 1, alpha: 1) }
    @objc(grayColor) class var gray: CIColor { CIColor(red: 0.5, green: 0.5, blue: 0.5, alpha: 1) }
    @objc(redColor) class var red: CIColor { CIColor(red: 1, green: 0, blue: 0, alpha: 1) }
    @objc(greenColor) class var green: CIColor { CIColor(red: 0, green: 1, blue: 0, alpha: 1) }
    @objc(blueColor) class var blue: CIColor { CIColor(red: 0, green: 0, blue: 1, alpha: 1) }
    @objc(cyanColor) class var cyan: CIColor { CIColor(red: 0, green: 1, blue: 1, alpha: 1) }
    @objc(magentaColor) class var magenta: CIColor { CIColor(red: 1, green: 0, blue: 1, alpha: 1) }
    @objc(yellowColor) class var yellow: CIColor { CIColor(red: 1, green: 1, blue: 0, alpha: 1) }
    @objc(clearColor) class var clear: CIColor { CIColor(red: 0, green: 0, blue: 0, alpha: 0) }

    /// Colors are immutable, so a copy is the color itself.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    /// Archiving is secure.
    @objc class var supportsSecureCoding: Bool { true }

    /// Archives the components and the name of the color space, when it has one.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode((0..<4).map { NSNumber(value: Double(parts.pointer[$0])) } as NSArray, forKey: "CIColorComponents")
        if let name = parts.space.name { coder.encode(name as String, forKey: "CIColorSpaceName") }
    }

    /// Makes the color from an archive; nil when it holds no components.
    @objc(initWithCoder:) public required convenience init?(coder: NSCoder) {
        guard let values = coder.decodeObject(of: [NSArray.self, NSNumber.self], forKey: "CIColorComponents") as? [NSNumber],
              values.count == 4 else { return nil }
        var space = CGColorSpace.sRGBSpace
        if let name = coder.decodeObject(of: NSString.self, forKey: "CIColorSpaceName") as String?, let named = CGColorSpace(name: name as CFString),
           named.model == .rgb {
            space = named
        }
        self.init(components: CGFloat(values[0].doubleValue), CGFloat(values[1].doubleValue), CGFloat(values[2].doubleValue),
                  CGFloat(values[3].doubleValue), space: space)
    }

    /// Whether another color has the same components.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? CIColor else { return false }
        return other === self || (0..<4).allSatisfy { other.components[$0] == components[$0] }
    }

    /// A hash of the components.
    @objc public override var hash: Int {
        var hasher = Hasher()
        for i in 0..<4 { hasher.combine(components[i]) }
        return hasher.finalize()
    }

    /// The color as text, for logs.
    @objc public override var description: String { "<CIColor \(Unmanaged.passUnretained(self).toOpaque()) (\(stringRepresentation))>" }
}

extension CIColor {
    /// Makes a color from text such as "1 0.5 0.25 1": one number is a gray, two a gray and alpha, three a color, four a color
    /// and alpha; text with none gives opaque black. (In Objective-C this is `+colorWithString:`.)
    public convenience init(string representation: String) {
        let c = TextValues.colorComponents(in: representation)
        self.init(red: c.0, green: c.1, blue: c.2, alpha: c.3)
    }
}
