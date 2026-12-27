import Foundation
import ObjectiveC

@objc @implementation
extension __UIHoverHighlightEffect {
    /// An effect for the class's own factory to return.
    @objc(initWithCompatTag:) init(_compatTag tag: Int) {
        super.init()
    }

    /// A highlight effect of a program's own.
    @objc override init() {
        super.init()
    }

    /// The highlight effect.
    @objc class func effect() -> Self { HoverEffects.shared(self) }
    /// An effect cannot change, so it is its own copy.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }
}

@objc @implementation
extension __UIHoverLiftEffect {
    /// An effect for the class's own factory to return.
    @objc(initWithCompatTag:) init(_compatTag tag: Int) {
        super.init()
    }

    /// A lift effect of a program's own.
    @objc override init() {
        super.init()
    }

    /// The lift effect.
    @objc class func effect() -> Self { HoverEffects.shared(self) }
    /// An effect cannot change, so it is its own copy.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }
}

@objc @implementation
extension __UIHoverAutomaticEffect {
    /// An effect for the class's own factory to return.
    @objc(initWithCompatTag:) init(_compatTag tag: Int) {
        super.init()
    }

    /// An automatic effect of a program's own.
    @objc override init() {
        super.init()
    }

    /// The automatic effect.
    @objc class func effect() -> Self { HoverEffects.shared(self) }
    /// An effect cannot change, so it is its own copy.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }
}

/// The one effect of each class that the classes' factories return.
///
/// QUIRK: `effect` returns the same object each time; observed on Mac Catalyst 27.0, pinned by runMadePointerTests.
enum HoverEffects {
    private static let made = Locked<[ObjectIdentifier: NSObject]>([:])

    static func shared<Effect: NSObject>(_ type: Effect.Type) -> Effect {
        made.withLock { made in
            if let effect = made[ObjectIdentifier(type)] { return unsafeDowncast(effect, to: type) }
            let effect = retyped(__UIHoverHighlightEffect(_compatTag: 0), as: type)
            made[ObjectIdentifier(type)] = effect
            return effect
        }
    }

    /// Whether two effects are the same: one object, objects that say they are equal, or two of one of the system's
    /// classes, which have no values to tell them apart.
    static func same(_ a: NSObject?, _ b: NSObject?) -> Bool {
        guard let a, let b else { return a == nil && b == nil }
        if a === b || a.isEqual(b) { return true }
        return type(of: a) == type(of: b) && (a is __UIHoverAutomaticEffect || a is __UIHoverHighlightEffect || a is __UIHoverLiftEffect)
    }
}

@objc @implementation
extension UIHoverStyle {
    @nonobjc final let styleRecord = HoverStyleRecord()

    /// The effect.
    ///
    /// QUIRK: nil for a pointer style without one, though the property is not declared so; observed on Mac Catalyst 27.0,
    /// pinned by runMadePointerTests.
    @objc(effect) var __effect: (any __UIHoverEffect)! {
        get { styleRecord.effect ?? (self is UIPointerStyle ? nil : __UIHoverAutomaticEffect.effect()) }
        set { styleRecord.effect = newValue }
    }

    /// The shape the effect is drawn in.
    @objc(shape) var __shape: __UIShape? {
        get { styleRecord.shape }
        set { styleRecord.shape = newValue }
    }

    /// Whether the style applies.
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { styleRecord.enabled }
        set { styleRecord.enabled = newValue }
    }

    /// An empty style for the factories to fill in.
    @objc(initWithCompatTag:) init(_compatTag tag: Int) {
        super.init()
    }

    /// The automatic style; for a pointer style, the hidden one.
    ///
    /// QUIRK: a pointer style made with `init` hides the pointer; observed on Mac Catalyst 27.0, pinned by
    /// runMadePointerTests.
    @objc override init() {
        super.init()
        if self is UIPointerStyle { styleRecord.pointerKind = .hidden } else { styleRecord.effect = __UIHoverAutomaticEffect.effect() }
    }

    /// A style with the effect and shape.
    @objc(styleWithEffect:shape:) class func _compatStyle(effect: any __UIHoverEffect, shape: __UIShape?) -> Self {
        let style = make()
        style.styleRecord.fill(effect: effect, shape: shape)
        return style
    }

    /// A style with the automatic effect and the shape.
    @objc(styleWithShape:) class func _compatStyle(shape: __UIShape?) -> Self {
        _compatStyle(effect: __UIHoverAutomaticEffect.effect(), shape: shape)
    }

    /// A style with the automatic effect and no shape of its own.
    @objc(automaticStyle) class func __automatic() -> Self {
        let style = make()
        style.styleRecord.effect = __UIHoverAutomaticEffect.effect()
        return style
    }

    /// A new style of the same class with the same effect, shape and state.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = Self.make()
        copy.styleRecord.take(styleRecord)
        return copy
    }

    /// Styles are equal when their effects, shapes and states are.
    ///
    /// QUIRK: two effects of one of the system's classes count as equal here, though neither is equal to the other alone;
    /// observed on Mac Catalyst 27.0, pinned by runMadePointerTests.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIHoverStyle, type(of: other) == type(of: self) else { return false }
        return styleRecord.equals(other.styleRecord)
    }

    /// The same for equal styles.
    @objc public override var hash: Int { styleRecord.enabled ? 1 : 0 }

    /// QUIRK: the effect, shape and state follow the brackets, in Swift's spelling; observed on Mac Catalyst 27.0, pinned
    /// by runMadePointerTests.
    @objc public override var description: String {
        let effect = styleRecord.effect.map { "\(NSStringFromClass(type(of: $0)))()" } ?? "nil"
        let shape = styleRecord.shape.map { "Optional(\($0))" } ?? "nil"
        return "<\(NSStringFromClass(type(of: self))): \(MenuLeaves.address(self))>; effect: \(effect), shape: \(shape), enabled: \(styleRecord.enabled)"
    }
}

extension UIHoverStyle {
    /// An empty style of this class.
    @nonobjc class func make() -> Self { retyped(UIHoverStyle(_compatTag: 0), as: self) }
}

/// A hover style's values.
final class HoverStyleRecord {
    var effect: (any __UIHoverEffect)?
    var shape: __UIShape?
    var enabled = true
    /// A pointer style's: hidden, the system's, or a shape.
    var pointerKind = PointerStyleKind.shape
    var pointerEffect: __UIPointerEffect?
    var pointerShape: __UIPointerShape?
    var constrainedAxes = UIAxis()
    var accessories: [UIPointerAccessory]?

    /// Sets the effect and shape. The same selector makes pointer styles,
    /// whose shape is a pointer shape and whose effect a pointer effect.
    func fill(effect: any __UIHoverEffect, shape: __UIShape?) {
        self.effect = effect
        if let pointerShape = (shape as NSObject?), pointerShape.isKind(of: __UIPointerShape.self) {
            self.pointerShape = unsafeDowncast(pointerShape, to: __UIPointerShape.self)
        } else {
            self.shape = shape
        }
        if let pointerEffect = (effect as? NSObject), pointerEffect.isKind(of: __UIPointerEffect.self) {
            self.pointerEffect = unsafeDowncast(pointerEffect, to: __UIPointerEffect.self)
        }
    }

    func take(_ other: HoverStyleRecord) {
        (effect, shape, enabled) = (other.effect, other.shape, other.enabled)
        (pointerKind, pointerEffect, pointerShape, constrainedAxes, accessories)
            = (other.pointerKind, other.pointerEffect, other.pointerShape, other.constrainedAxes, other.accessories)
    }

    func equals(_ other: HoverStyleRecord) -> Bool {
        func same(_ a: NSObject?, _ b: NSObject?) -> Bool { a === b || (a != nil && a!.isEqual(b)) }
        return enabled == other.enabled && pointerKind == other.pointerKind && constrainedAxes == other.constrainedAxes
            && HoverEffects.same(effect as? NSObject, other.effect as? NSObject) && same(shape, other.shape)
            && same(pointerEffect, other.pointerEffect) && same(pointerShape, other.pointerShape)
            && ((accessories ?? []) as NSArray).isEqual(other.accessories ?? [])
    }
}

/// The kinds of pointer style.
enum PointerStyleKind {
    case shape, hidden, system
}

@objc(UIHoverStyle) @implementation
extension UIView {
    /// How the view responds to hovering; a copy of the style that was set.
    ///
    /// QUIRK: a view with a style has a `UIPointerInteraction` among its interactions; observed on Mac Catalyst 27.0,
    /// pinned by runPointerEffectTests.
    @objc var hoverStyle: UIHoverStyle? {
        get { objc_getAssociatedObject(self, &hoverStyleKey) as? UIHoverStyle }
        set {
            objc_setAssociatedObject(self, &hoverStyleKey, newValue?.copy(), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            let own = objc_getAssociatedObject(self, &hoverPointerKey) as? OwnPointer
            if newValue != nil, own == nil {
                objc_setAssociatedObject(self, &hoverPointerKey, OwnPointer(self) { $0.hoverStyle?.pointerStyle(over: $0) }, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            } else if newValue == nil, let own {
                own.remove()
                objc_setAssociatedObject(self, &hoverPointerKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            }
        }
    }
}

private nonisolated(unsafe) var hoverStyleKey: UInt8 = 0, hoverPointerKey: UInt8 = 0

/// The object given the class `type`, a subclass of its own that adds no
/// storage. The factories of these classes are class methods that must
/// return the class they are sent to, and the classes have no initializer
/// that can be called through a metatype.
func retyped<Base: NSObject, Result: NSObject>(_ object: Base, as type: Result.Type) -> Result {
    if ObjectIdentifier(Swift.type(of: object)) != ObjectIdentifier(type) {
        object_setClass(object, type)
    }
    return unsafeDowncast(object, to: type)
}
