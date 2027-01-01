import Foundation
import CoreGraphics
import UIKitPrivate

/// The address part of a description, as NSObject prints it.
private func header(_ object: NSObject) -> String {
    "<\(type(of: object)): \(String(format: "%p", unsafeBitCast(object, to: Int.self)))>"
}

@objc @implementation
extension UIVisualEffect {
    @objc public override init() { super.init() }

    /// A plain effect has nothing to read.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }

    @objc class var supportsSecureCoding: Bool { true }

    /// A plain effect has nothing to write.
    @objc(encodeWithCoder:) public func encode(with coder: NSCoder) {}

    /// Effects that cannot change are their own copies.
    @objc(copyWithZone:) public func copy(with zone: NSZone?) -> Any { self }
}

@objc @implementation
extension UIBlurEffect {
    @objc public override init() { super.init() }

    /// Secure coding is restated where a class reads itself from an archive.
    @objc public override class var supportsSecureCoding: Bool { true }

    @nonobjc final var blurStyle: Int = 0

    @objc(_compatSetBlurStyle:) func _compatSetBlurStyle(_ style: UIBlurEffect.Style) { blurStyle = style.rawValue }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        blurStyle = coder.decodeInteger(forKey: "UIBlurEffectStyle")
    }

    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        coder.encode(blurStyle, forKey: "UIBlurEffectStyle")
    }

    /// Blurs of one style are equal.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIBlurEffect, type(of: other) == type(of: self) else { return false }
        return other.blurStyle == blurStyle
    }

    @objc public override var hash: Int { blurStyle }

    @objc public override var description: String {
        header(self) + " " + VisualEffectStyles.blurDescription(blurStyle)
    }
}

@objc @implementation
extension UIVibrancyEffect {
    @objc public override init() { super.init() }

    /// Secure coding is restated where a class reads itself from an archive.
    @objc public override class var supportsSecureCoding: Bool { true }

    @nonobjc final var blurStyle: Int = 0
    @nonobjc final var vibrancyStyle: Int = 0

    @objc(_compatSetBlurEffect:vibrancyStyle:) func _compatSetBlurEffect(_ blurEffect: UIBlurEffect, vibrancyStyle style: Int) {
        blurStyle = blurEffect.blurStyle
        vibrancyStyle = style
    }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        blurStyle = coder.containsValue(forKey: "UIVibrancyEffectBlurMaterialStyle")
            ? coder.decodeInteger(forKey: "UIVibrancyEffectBlurMaterialStyle")
            : coder.decodeInteger(forKey: "UIVibrancyEffectBlurStyle")
        vibrancyStyle = coder.decodeInteger(forKey: "UIVibrancyEffectVibrancyStyle")
    }

    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        if VisualEffectStyles.isMaterial(blurStyle) {
            coder.encode(blurStyle, forKey: "UIVibrancyEffectBlurMaterialStyle")
        } else {
            coder.encode(blurStyle, forKey: "UIVibrancyEffectBlurStyle")
        }
        coder.encode(vibrancyStyle, forKey: "UIVibrancyEffectVibrancyStyle")
    }

    /// Vibrancy effects are equal for the same blur and vibrancy styles.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIVibrancyEffect else { return false }
        return other.blurStyle == blurStyle && other.vibrancyStyle == vibrancyStyle
    }

    @objc public override var hash: Int { blurStyle &* 31 &+ vibrancyStyle }

    @objc public override var description: String {
        header(self) + " " + VisualEffectStyles.vibrancyDescription(blurStyle: blurStyle, vibrancyStyle: vibrancyStyle)
    }
}

@objc @implementation
extension UIColorEffect {
    @objc public override init() { super.init() }

    /// Secure coding is restated where a class reads itself from an archive.
    @objc public override class var supportsSecureCoding: Bool { true }

    @nonobjc final var color: UIColor = .clear
    /// Whether the effect was given a color, if only a nil one.
    @nonobjc final var hasColor = false

    @objc(_compatSetColor:) func _compatSetColor(_ color: UIColor?) { (self.color, hasColor) = (color ?? .clear, true) }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        if let color = coder.decodeObject(of: UIColor.self, forKey: "UIColorEffectBackgroundColor") { (self.color, hasColor) = (color, true) }
    }

    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        coder.encode(color, forKey: "UIColorEffectBackgroundColor")
    }

    /// Color effects of equal colors are equal.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIColorEffect else { return false }
        return other.color.isEqual(color)
    }

    @objc public override var hash: Int { color.hash }

    /// The color, unless the effect was made with `init` and has none.
    @objc public override var description: String { header(self) + (hasColor ? " color=\(color)" : "") }
}

@available(iOS 26.0, macCatalyst 26.0, *)
@objc @implementation
extension UIGlassEffect {
    @objc public override init() { super.init() }

    /// Secure coding is restated where a class reads itself from an archive.
    @objc public override class var supportsSecureCoding: Bool { true }

    @nonobjc final var glassStyle: Int = 0
    @nonobjc final var interactiveValue: Bool = false
    @nonobjc final var tint: UIColor?

    @objc(_compatSetGlassStyle:) func _compatSetGlassStyle(_ style: UIGlassEffect.Style) { glassStyle = style.rawValue }

    /// Whether the glass reacts to touches.
    @objc(interactive) var isInteractive: Bool {
        @objc(isInteractive) get { interactiveValue }
        set { interactiveValue = newValue }
    }

    /// The tint of the glass, kept as a copy.
    @objc var tintColor: UIColor? {
        get { tint }
        set { tint = newValue }
    }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        glassStyle = coder.decodeInteger(forKey: "UIGlassEffectStyle")
        interactiveValue = coder.decodeBool(forKey: "UIGlassEffectInteractive")
        tint = coder.decodeObject(of: UIColor.self, forKey: "UIGlassEffectTintColor")
    }

    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        coder.encode(glassStyle, forKey: "UIGlassEffectStyle")
        coder.encode(interactiveValue, forKey: "UIGlassEffectInteractive")
        if let tint { coder.encode(tint, forKey: "UIGlassEffectTintColor") }
    }

    /// Glass can change, so a copy is a new effect of the same values.
    @objc(copyWithZone:) public override func copy(with zone: NSZone?) -> Any {
        let copy = UIGlassEffect()
        copy.glassStyle = glassStyle
        copy.interactiveValue = interactiveValue
        copy.tint = tint
        return copy
    }

    /// Glass effects of the same style, interactivity and tint are equal.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIGlassEffect else { return false }
        return other.glassStyle == glassStyle && other.interactiveValue == interactiveValue
            && (other.tint == nil) == (tint == nil) && (tint.map { $0.isEqual(other.tint) } ?? true)
    }

    @objc public override var hash: Int { glassStyle &* 2 &+ (interactiveValue ? 1 : 0) }
}

@available(iOS 26.0, macCatalyst 26.0, *)
@objc @implementation
extension UIGlassContainerEffect {
    @objc public override init() { super.init() }

    /// Secure coding is restated where a class reads itself from an archive.
    @objc public override class var supportsSecureCoding: Bool { true }

    @nonobjc final var spacingValue: CGFloat = 0

    /// How near two glass views must come to merge.
    @objc var spacing: CGFloat {
        get { spacingValue }
        set { spacingValue = newValue }
    }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        spacingValue = CGFloat(coder.decodeDouble(forKey: "UIGlassContainerEffectSpacing"))
    }

    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        coder.encode(Double(spacingValue), forKey: "UIGlassContainerEffectSpacing")
    }

    /// A container can change, so a copy is a new effect of the same spacing.
    @objc(copyWithZone:) public override func copy(with zone: NSZone?) -> Any {
        let copy = UIGlassContainerEffect()
        copy.spacingValue = spacingValue
        return copy
    }

    /// Containers of the same spacing are equal.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        (object as? UIGlassContainerEffect)?.spacingValue == spacingValue
    }

    @objc public override var hash: Int { spacingValue.hashValue }
}
