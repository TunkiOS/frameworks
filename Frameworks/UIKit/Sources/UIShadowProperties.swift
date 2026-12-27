import Foundation
import CoreGraphics

@objc @implementation
extension __UIShadowProperties {
    /// The color.
    @objc var color: UIColor = UIColor(white: 0, alpha: 1)
    /// The opacity.
    @objc var opacity: CGFloat = 0
    /// The blur radius.
    @objc var radius: CGFloat = 0
    /// The offset.
    @objc var offset: CGSize = .zero
    @nonobjc final private var outline: UIBezierPath?

    /// The outline, copied in.
    @objc var path: UIBezierPath? {
        get { outline }
        set { outline = newValue?.copy() as? UIBezierPath }
    }

    /// A black shadow with no opacity.
    @objc public override init() {
        super.init()
    }

    /// Reads the values from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        if let archived = coder.decodeObject(of: UIColor.self, forKey: "color") { color = archived }
        opacity = CGFloat(coder.decodeDouble(forKey: "opacity"))
        radius = CGFloat(coder.decodeDouble(forKey: "radius"))
        offset = coder.decodeCGSize(forKey: "offset")
        outline = coder.decodeObject(of: UIBezierPath.self, forKey: "path")
    }

    /// Writes the values.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(color, forKey: "color")
        coder.encode(Double(opacity), forKey: "opacity")
        coder.encode(Double(radius), forKey: "radius")
        coder.encode(__NSStringFromCGSize(offset), forKey: "offset")
        if let outline { coder.encode(outline, forKey: "path") }
    }

    /// Shadows can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// A copy whose values can change apart from this one.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = __UIShadowProperties()
        copy.take(self)
        return copy
    }

    /// Shadows are equal when every value is.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? __UIShadowProperties else { return false }
        return color.isEqual(other.color) && opacity == other.opacity && radius == other.radius && offset == other.offset
            && (outline == nil ? other.outline == nil : outline!.isEqual(other.outline))
    }

    /// A hash that agrees with equality.
    @objc public override var hash: Int { Int(opacity * 64) ^ Int(radius * 8) }

    /// The values.
    ///
    /// QUIRK: two semicolons follow the color; observed on Mac Catalyst 27.0, pinned by runBackgroundShadowTests in
    /// Tests/BackgroundDrawingTests.swift.
    @objc public override var description: String {
        let address = String(UInt(bitPattern: Unmanaged.passUnretained(self).toOpaque()), radix: 16)
        let end = outline.map { "; path = \($0)>" } ?? ">"
        return "<UIShadowProperties: 0x\(address); color = \(color);; opacity = \(opacity); radius = \(radius); offset = (\(offset.width), \(offset.height))" + end
    }

    /// Takes every value of another shadow.
    @nonobjc final func take(_ other: __UIShadowProperties) {
        color = other.color
        opacity = other.opacity
        radius = other.radius
        offset = other.offset
        outline = other.outline?.copy() as? UIBezierPath
    }
}
