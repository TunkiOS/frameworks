import Foundation
import CoreGraphics

// A shadow is three values. Its color is an object of the process's color
// class, which this framework does not link: see Kit.swift.
//
// The archive was read from the system's on macOS 27.0 and Mac Catalyst 27.0,
// which write the same: `NSShadowHoriz`, `NSShadowVert` and
// `NSShadowBlurRadius` for the numbers that are not 0, and `NSShadowColor`
// for a color that was set, nil included; a shadow whose color was never set
// writes none and reads back with the default one.

@objc @implementation
extension NSShadow {
    @nonobjc private var offset = CGSize.zero
    @nonobjc private var blur: CGFloat = 0
    /// The color that was set; nil when none was, or when nil was.
    @nonobjc private var color: AnyObject?
    /// Whether the color is the one a new shadow has.
    @nonobjc private var hasDefaultColor = true

    @objc override init() { super.init() }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        offset = CGSize(width: coder.decodeDouble(forKey: "NSShadowHoriz"), height: coder.decodeDouble(forKey: "NSShadowVert"))
        blur = CGFloat(coder.decodeDouble(forKey: "NSShadowBlurRadius"))
        if coder.containsValue(forKey: "NSShadowColor") {
            hasDefaultColor = false
            color = coder.decodeObject(of: Kit.classes(named: ["NSColor", "UIColor"]), forKey: "NSShadowColor") as AnyObject?
        }
    }

    @objc class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        if offset.width != 0 { coder.encode(Double(offset.width), forKey: "NSShadowHoriz") }
        if offset.height != 0 { coder.encode(Double(offset.height), forKey: "NSShadowVert") }
        if blur != 0 { coder.encode(Double(blur), forKey: "NSShadowBlurRadius") }
        if !hasDefaultColor { coder.encode(color, forKey: "NSShadowColor") }
    }

    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = NSShadow()
        made.offset = offset
        made.blur = blur
        made.color = color
        made.hasDefaultColor = hasDefaultColor
        return made
    }

    @objc var shadowOffset: CGSize {
        get { offset }
        set { offset = newValue }
    }

    @objc var shadowBlurRadius: CGFloat {
        get { blur }
        set { blur = newValue }
    }

    /// QUIRK: a new shadow's color is black at a third of full opacity, and a color set to nil reads back as nil;
    /// observed on macOS 27.0 and Mac Catalyst 27.0, pinned by ShadowTests.
    @objc var shadowColor: Any? {
        get { hasDefaultColor ? Self.defaultColor : color }
        set {
            hasDefaultColor = false
            color = (newValue as? NSCopying)?.copy(with: nil) as AnyObject? ?? newValue as AnyObject?
        }
    }

    /// Black at a third of full opacity, in the process's color class.
    @nonobjc private static var defaultColor: AnyObject? { Kit.black(alpha: 1.0 / 3.0) }

    /// QUIRK: shadows are equal when their offsets and blurs are and their colors are equal, and a shadow with
    /// no color equals one with the default color; observed on macOS 27.0 and Mac Catalyst 27.0, pinned by
    /// ShadowTests.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSShadow else { return false }
        if other === self { return true }
        guard other.offset == offset, other.blur == blur else { return false }
        let mine = color ?? Self.defaultColor, theirs = other.color ?? Self.defaultColor
        if let mine, let theirs { return mine.isEqual(theirs) }
        return mine == nil && theirs == nil
    }

    /// QUIRK: 0 for a shadow with no offset and no blur; observed on macOS 27.0 and Mac Catalyst 27.0, pinned by
    /// ShadowTests. Otherwise a number equal shadows share.
    @objc public override var hash: Int {
        if offset == .zero, blur == 0 { return 0 }
        var hasher = Hasher()
        hasher.combine(offset.width)
        hasher.combine(offset.height)
        hasher.combine(blur)
        return hasher.finalize()
    }

    /// QUIRK: the offset in braces, then the blur when it is not 0 and the color when it is not the default
    /// one, as in `NSShadow {1.5, -2} blur = 3 color = {…}`; observed on macOS 27.0 and Mac Catalyst 27.0, pinned
    /// by ShadowTests.
    @objc public override var description: String {
        var text = "NSShadow {\(Self.number(offset.width)), \(Self.number(offset.height))}"
        if blur != 0 { text += " blur = \(Self.number(blur))" }
        if !hasDefaultColor { text += " color = {\(color.map { "\($0)" } ?? "(null)")}" }
        return text
    }

    /// A number as `%g` writes the ones met here: whole numbers without a fraction.
    @nonobjc private static func number(_ value: CGFloat) -> String {
        value == value.rounded() && abs(value) < 1e15 ? String(Int(value)) : String(Double(value))
    }

    /// Replaces the shadow of the context AppKit is drawing in, or removes it when the shadow has no color.
    /// Nothing happens in a process that is not drawing with AppKit.
    @objc func set() {
        guard let context = Kit.appKitContext else { return }
        guard let cgColor = Kit.cgColor(of: shadowColor) else {
            context.setShadow(offset: .zero, blur: 0, color: nil)
            return
        }
        context.setShadow(offset: offset, blur: max(blur, 0), color: cgColor)
    }
}
