import Foundation
import CoreGraphics

// NSShadow: the offset, blur and color of a text shadow. String drawing and
// TextKit drawing read it from the shadow attribute.

@objc @implementation
extension NSShadow {
    @nonobjc final var offset = CGSize.zero
    @nonobjc final var blur: CGFloat = 0
    @nonobjc final var color: Any?

    override init() { super.init() }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        offset = CGSize(width: coder.decodeDouble(forKey: "UIShadowOffsetWidth"), height: coder.decodeDouble(forKey: "UIShadowOffsetHeight"))
        blur = CGFloat(coder.decodeDouble(forKey: "UIShadowBlurRadius"))
        color = coder.decodeObject(of: UIColor.self, forKey: "UIShadowColor")
        super.init()
    }

    @objc var shadowOffset: CGSize {
        get { offset }
        set { offset = newValue }
    }

    @objc var shadowBlurRadius: CGFloat {
        get { blur }
        set { blur = newValue }
    }

    /// QUIRK: an unset color reads as black at a third of full opacity; observed on Mac Catalyst 27.0, pinned by
    /// TextInputTests.
    @objc var shadowColor: Any? {
        get { color ?? UIColor(white: 0, alpha: 1.0 / 3.0) }
        set { color = (newValue as? NSCopying)?.copy(with: nil) ?? newValue }
    }

    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let made = NSShadow()
        made.offset = offset
        made.blur = blur
        made.color = color
        return made
    }

    @objc class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(Double(offset.width), forKey: "UIShadowOffsetWidth")
        coder.encode(Double(offset.height), forKey: "UIShadowOffsetHeight")
        coder.encode(Double(blur), forKey: "UIShadowBlurRadius")
        if let color = color as? UIColor { coder.encode(color, forKey: "UIShadowColor") }
    }

    /// Shadows are equal when their offsets, blurs and colors are.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSShadow else { return false }
        if other === self { return true }
        return other.offset == offset && other.blur == blur && (other.shadowColor as AnyObject).isEqual(shadowColor)
    }

    /// A hash that equal shadows share.
    @objc public override var hash: Int {
        offset.width.hashValue ^ (offset.height.hashValue &* 31) ^ (blur.hashValue &* 17)
    }

    /// QUIRK: the description is the offset in braces; observed on Mac Catalyst 27.0, pinned by TextInputTests.
    @objc public override var description: String {
        "NSShadow {\(Self.number(offset.width)), \(Self.number(offset.height))}"
    }

    @nonobjc static func number(_ value: CGFloat) -> String {
        value == value.rounded() && abs(value) < 1e15 ? String(Int(value)) : String(Double(value))
    }

    /// Sets the shadow on a context whose base space has its y axis up, as bitmap contexts do.
    @nonobjc final func apply(to context: CGContext) {
        let cgColor = (shadowColor as? UIColor)?.cgColor
        context.setShadow(offset: CGSize(width: offset.width, height: -offset.height), blur: blur, color: cgColor)
    }
}
