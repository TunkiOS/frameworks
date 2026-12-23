#if os(macOS)
import Foundation
import CoreGraphics

@objc @implementation
extension NSShadow {
    private var offsetValue = CGSize.zero
    private var blurValue: CGFloat = 0
    @nonobjc private var colorValue: NSColor? = NSColor(calibratedRed: 0, green: 0, blue: 0, alpha: 1.0 / 3.0)

    /// Makes a shadow with no offset and no blur, in a black of one third opacity.
    @objc override init() { super.init() }

    /// Reads the offset, blur and color from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        offsetValue = CGSize(width: coder.decodeDouble(forKey: "NSShadowHoriz"), height: coder.decodeDouble(forKey: "NSShadowVert"))
        blurValue = coder.decodeDouble(forKey: "NSShadowBlurRadius")
        colorValue = coder.decodeObject(of: NSColor.self, forKey: "NSShadowColor")
    }

    /// Writes the offset, blur and color to an archive.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        if offsetValue.width != 0 { coder.encode(Double(offsetValue.width), forKey: "NSShadowHoriz") }
        if offsetValue.height != 0 { coder.encode(Double(offsetValue.height), forKey: "NSShadowVert") }
        if blurValue != 0 { coder.encode(Double(blurValue), forKey: "NSShadowBlurRadius") }
        coder.encodePresent(colorValue, forKey: "NSShadowColor")
    }

    /// Shadow archives accept only secure coding objects.
    @objc class var supportsSecureCoding: Bool { true }

    /// Makes a shadow with the same offset, blur and color.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let shadow = NSShadow()
        shadow.offsetValue = offsetValue
        shadow.blurValue = blurValue
        shadow.colorValue = colorValue
        return shadow
    }

    /// The offset of the shadow from the shape.
    @objc var shadowOffset: CGSize {
        get { offsetValue }
        set { offsetValue = newValue }
    }

    /// The blur radius of the shadow.
    @objc var shadowBlurRadius: CGFloat {
        get { blurValue }
        set { blurValue = newValue }
    }

    /// The color of the shadow.
    @objc var shadowColor: NSColor? {
        get { colorValue }
        set { colorValue = newValue?.copy() as? NSColor }
    }

    /// Makes the shadow the current context's: the context's own shadow is replaced, or removed when there is no color.
    @objc func set() {
        guard let context = NSGraphicsContext.current else { return }
        let cg = context.cgContext
        guard let colorValue else {
            cg.setShadow(offset: .zero, blur: 0, color: nil)
            return
        }
        cg.setShadow(offset: offsetValue, blur: max(blurValue, 0), color: colorValue.cgColor)
    }
}
#endif
