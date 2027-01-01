import Foundation
import CoreGraphics

@objc @implementation
extension UIPointerRegion {
    @nonobjc final let regionRecord = PointerRegionRecord()

    /// The part of the view.
    @objc var rect: CGRect { regionRecord.rect }
    /// What tells regions apart.
    @objc(identifier) var __identifier: (any NSObjectProtocol)? { regionRecord.identifier }
    /// The axes the pointer stays on once inside.
    @objc var latchingAxes: UIAxis {
        get { regionRecord.latchingAxes }
        set { regionRecord.latchingAxes = newValue }
    }

    /// An empty region for the factory to fill in.
    @objc(initWithCompatTag:) init(_compatTag tag: Int) {
        super.init()
    }

    /// An empty region with no identifier.
    @objc override init() {
        super.init()
    }

    /// A region of the rectangle with the identifier.
    @objc(regionWithRect:identifier:) class func _compatRegion(rect: CGRect, identifier: (any NSObjectProtocol)?) -> Self {
        let region = retyped(UIPointerRegion(_compatTag: 0), as: self)
        region.regionRecord.rect = rect
        region.regionRecord.identifier = identifier
        return region
    }

    /// A new region with the same values.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = UIPointerRegion._compatRegion(rect: rect, identifier: __identifier)
        copy.latchingAxes = latchingAxes
        return copy
    }

    /// QUIRK: regions are equal when their rectangles, identifiers and latching axes are; observed on Mac Catalyst 27.0,
    /// pinned by runMadePointerTests.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIPointerRegion else { return false }
        guard other.rect == rect, other.latchingAxes == latchingAxes else { return false }
        switch (other.__identifier, __identifier) {
        case (nil, nil): return true
        case let (a?, b?): return a.isEqual(b)
        default: return false
        }
    }

    /// The same for equal regions.
    @objc public override var hash: Int { __identifier?.hash ?? 0 }

    /// QUIRK: the rectangle, then the identifier and the latching axes when there are any; observed on Mac Catalyst 27.0,
    /// pinned by runMadePointerTests.
    @objc public override var description: String {
        let r = rect
        let id = __identifier.map { "; identifier = \($0)" } ?? ""
        let axes = latchingAxes.isEmpty ? "" : "; latchingAxes = (\(latchingAxes.names))"
        return "<UIPointerRegion: \(Unmanaged.passUnretained(self).toOpaque()); rect = (\(r.origin.x.shortText) \(r.origin.y.shortText); \(r.size.width.shortText) \(r.size.height.shortText))\(id)\(axes)>"
    }
}

/// A region's values.
final class PointerRegionRecord {
    var rect = CGRect.zero
    var identifier: (any NSObjectProtocol)?
    var latchingAxes = UIAxis()
}

extension UIAxis {
    /// The axes' names, as descriptions give them.
    var names: String {
        [(UIAxis.horizontal, "horizontal"), (.vertical, "vertical")].filter { contains($0.0) }.map(\.1).joined(separator: "|")
    }
}

extension CGFloat {
    /// The number without a fraction when it has none, as `%g` writes it.
    var shortText: String { String(format: "%g", Double(self)) }
}

@objc @implementation
extension UIPointerRegionRequest {
    @nonobjc final var requestLocation = CGPoint.zero
    @nonobjc final var requestModifiers = UIKeyModifierFlags()

    /// The pointer's location in the view.
    @objc var location: CGPoint { requestLocation }
    /// The modifier keys held.
    @objc var modifiers: UIKeyModifierFlags { requestModifiers }
}

@objc @implementation
extension UIPointerStyle {
    /// The shapes drawn around the pointer.
    ///
    /// QUIRK: nil until set, though the property is not declared so; observed on Mac Catalyst 27.0, pinned by
    /// runMadePointerTests.
    @objc var accessories: [UIPointerAccessory]! {
        get { styleRecord.accessories }
        set { styleRecord.accessories = newValue }
    }

    /// A style giving the pointer the shape, held to the axes.
    @objc(styleWithShape:constrainedAxes:) class func _compatStyle(shape: __UIPointerShape, constrainedAxes axes: UIAxis) -> Self {
        let style = make()
        style.styleRecord.pointerShape = shape
        style.styleRecord.constrainedAxes = axes
        return style
    }

    /// A style that hides the pointer.
    @objc(hiddenPointerStyle) class func hidden() -> Self {
        let style = make()
        style.styleRecord.pointerKind = .hidden
        return style
    }

    /// The system's pointer.
    @objc(systemPointerStyle) class func system() -> Self {
        let style = make()
        style.styleRecord.pointerKind = .system
        return style
    }

    /// Whether the style hides the pointer or gives it a shape.
    @objc public override var description: String {
        "<UIPointerStyle: \(Unmanaged.passUnretained(self).toOpaque()); type = \(styleRecord.pointerKind == .hidden ? "hidden" : "shape")>"
    }
}

@objc @implementation
extension __UIPointerEffect {
    @nonobjc final var effectPreview: UITargetedPreview?
    /// The hover subclass's values, kept here so that every subclass has the
    /// same storage.
    @nonobjc final var tint = __UIPointerEffectTintMode.overlay
    @nonobjc final var shadow = false
    @nonobjc final var scaled = true

    /// The view the effect applies to.
    ///
    /// QUIRK: nil for an effect made with `init`, though the property is not declared so; observed on Mac Catalyst 27.0,
    /// pinned by runMadePointerTests.
    @objc var preview: UITargetedPreview! { effectPreview }

    /// An effect on no view, which shows nothing.
    @objc override init() {
        super.init()
    }

    /// An empty effect for the factory to fill in.
    @objc(initWithCompatTag:) init(_compatTag tag: Int) {
        super.init()
    }

    /// The system's choice of effect for the preview.
    @objc(effectWithPreview:) class func _compatEffect(preview: UITargetedPreview) -> Self {
        let effect = retyped(__UIPointerEffect(_compatTag: 0), as: self)
        effect.effectPreview = preview
        return effect
    }

    /// A new effect of the same class with the same preview.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = Self.make(preview: effectPreview)
        (copy.tint, copy.shadow, copy.scaled) = (tint, shadow, scaled)
        return copy
    }

    /// QUIRK: an effect is equal to another of its class, or of a subclass of that, with the same preview, so that a
    /// plain effect is equal to a lift effect and not the other way round. Hover effects compare their values too.
    /// Observed on Mac Catalyst 27.0, pinned by runMadePointerTests.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? __UIPointerEffect, other.isKind(of: type(of: self)), other.effectPreview === effectPreview else { return false }
        return !(self is __UIPointerHoverEffect) || (other.tint, other.shadow, other.scaled) == (tint, shadow, scaled)
    }

    /// The same for equal effects.
    @objc public override var hash: Int { effectPreview.map { ObjectIdentifier($0).hashValue } ?? 0 }
}

extension __UIPointerEffect {
    /// An effect of this class for the preview.
    @nonobjc class func make(preview: UITargetedPreview?) -> Self {
        let effect = retyped(__UIPointerEffect(_compatTag: 0), as: self)
        effect.effectPreview = preview
        return effect
    }
}

@objc @implementation
extension __UIPointerHighlightEffect {}

@objc @implementation
extension __UIPointerLiftEffect {}

@objc @implementation
extension __UIPointerHoverEffect {
    /// How the view is tinted.
    @objc var preferredTintMode: __UIPointerEffectTintMode {
        get { tint }
        set { tint = newValue }
    }

    /// Whether the view casts a shadow.
    @objc var prefersShadow: Bool {
        get { shadow }
        set { shadow = newValue }
    }

    /// Whether the view grows.
    @objc var prefersScaledContent: Bool {
        get { scaled }
        set { scaled = newValue }
    }
}

@objc @implementation
extension __UIPointerShape {
    @nonobjc final var shapeKind = PointerShapeKind.roundedRect(.zero, radius: nil)

    /// An empty shape for the factories to fill in.
    @objc(initWithCompatTag:) init(_compatTag tag: Int) {
        super.init()
    }

    /// An empty rectangle with square corners.
    @objc override init() {
        super.init()
        shapeKind = .roundedRect(.zero, radius: 0)
    }

    /// The path.
    @objc(shapeWithPath:) class func _compatShape(path: UIBezierPath) -> Self {
        retyped(__UIPointerShape(_compatKind: .path(path.copy() as! UIBezierPath)), as: self)
    }

    /// The rectangle with the system's corner radius.
    @objc(shapeWithRoundedRect:) class func _compatShape(roundedRect rect: CGRect) -> Self {
        retyped(__UIPointerShape(_compatKind: .roundedRect(rect, radius: nil)), as: self)
    }

    /// The rectangle with the corner radius.
    @objc(shapeWithRoundedRect:cornerRadius:) class func _compatShape(roundedRect rect: CGRect, cornerRadius: CGFloat) -> Self {
        retyped(__UIPointerShape(_compatKind: .roundedRect(rect, radius: cornerRadius)), as: self)
    }

    /// A text beam.
    @objc(beamWithPreferredLength:axis:) class func beam(withPreferredLength length: CGFloat, axis: UIAxis) -> Self {
        let shape = retyped(__UIPointerShape(_compatTag: 0), as: self)
        shape.shapeKind = .beam(length, axis)
        return shape
    }

    /// What the shape is.
    @objc var _compatKind: Int {
        switch shapeKind {
        case .path: return 0
        case .roundedRect: return 1
        case .beam: return 2
        }
    }

    /// The path of a path shape.
    @objc var _compatPath: UIBezierPath? {
        if case let .path(path) = shapeKind { return path }
        return nil
    }

    /// The rectangle of a rounded rectangle.
    @objc var _compatRect: CGRect {
        if case let .roundedRect(rect, _) = shapeKind { return rect }
        return .zero
    }

    /// The corner radius of a rounded rectangle.
    @objc var _compatCornerRadius: CGFloat {
        if case let .roundedRect(_, radius) = shapeKind { return radius ?? .leastNormalMagnitude }
        return 0
    }

    /// The length of a beam.
    @objc var _compatBeamLength: CGFloat {
        if case let .beam(length, _) = shapeKind { return length }
        return 0
    }

    /// The axis of a beam.
    @objc var _compatBeamAxis: UIAxis {
        if case let .beam(_, axis) = shapeKind { return axis }
        return []
    }

    /// A new shape of the same kind.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = retyped(__UIPointerShape(_compatTag: 0), as: type(of: self))
        copy.shapeKind = shapeKind
        return copy
    }

    /// Shapes are equal when made the same way.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? __UIPointerShape else { return false }
        return other.shapeKind == shapeKind
    }

    /// The same for equal shapes.
    @objc public override var hash: Int { 0 }

    /// QUIRK: a rectangle with its corner radius when it was given one that is not 0, a path, or a beam's length and
    /// axis; observed on Mac Catalyst 27.0, pinned by runMadePointerTests.
    @objc public override var description: String {
        let address = Unmanaged.passUnretained(self).toOpaque()
        switch shapeKind {
        case let .roundedRect(r, radius):
            let corners = radius.map { $0 == 0 ? "" : "; cornerRadius = \($0.shortText)" } ?? ""
            return "<UIPointerShape: \(address); rect = (\(r.origin.x.shortText) \(r.origin.y.shortText); \(r.size.width.shortText) \(r.size.height.shortText))\(corners)>"
        case let .path(path):
            return "<UIPointerShape: \(address); path = \(path)>"
        case let .beam(length, axis):
            return "<UIPointerShape: \(address); beamLength = \(length.shortText) (\(axis.names))>"
        }
    }
}

extension __UIPointerShape {
    @nonobjc convenience init(_compatKind kind: PointerShapeKind) {
        self.init(_compatTag: 0)
        shapeKind = kind
    }
}

/// What a pointer shape is.
enum PointerShapeKind: Equatable {
    case path(UIBezierPath)
    case roundedRect(CGRect, radius: CGFloat?)
    case beam(CGFloat, UIAxis)
}

@objc @implementation
extension UIPointerAccessory {
    @nonobjc final var accessoryShape: __UIPointerShape?
    @nonobjc final var accessoryPosition = UIPointerAccessoryPosition(offset: 0, angle: 0)
    @nonobjc final var orientation = false

    /// The accessory's outline.
    ///
    /// QUIRK: nil for an accessory made with `init`, though the property is not declared so; observed on Mac Catalyst
    /// 27.0, pinned by runMadePointerTests.
    @objc(shape) var __shape: __UIPointerShape! { accessoryShape }
    /// Where the accessory sits.
    @objc(position) var __position: UIPointerAccessoryPosition { accessoryPosition }
    /// Whether the accessory turns to its angle.
    @objc var orientationMatchesAngle: Bool {
        get { orientation }
        set { orientation = newValue }
    }

    /// An empty accessory for the factories to fill in.
    @objc(initWithCompatTag:) init(_compatTag tag: Int) {
        super.init()
    }

    /// An accessory without a shape, at the pointer.
    @objc override init() {
        super.init()
    }

    /// An accessory of a copy of the shape at the position; it does not turn.
    @objc(accessoryWithShape:position:) class func _compatAccessory(shape: __UIPointerShape, position: UIPointerAccessoryPosition) -> Self {
        let accessory = retyped(UIPointerAccessory(_compatTag: 0), as: self)
        accessory.accessoryShape = shape.copy() as? __UIPointerShape
        accessory.accessoryPosition = position
        return accessory
    }

    /// An arrow pointing away from the pointer, turned to its angle.
    @objc(arrowAccessoryWithPosition:) class func __arrowAccessory(with position: UIPointerAccessoryPosition) -> Self {
        let arrow = UIBezierPath()
        arrow.move(to: CGPoint(x: 0, y: -3))
        arrow.addLine(to: CGPoint(x: 4, y: 3))
        arrow.addLine(to: CGPoint(x: -4, y: 3))
        arrow.close()
        let accessory = retyped(UIPointerAccessory(_compatTag: 0), as: self)
        accessory.accessoryShape = __UIPointerShape._compatShape(path: arrow)
        accessory.accessoryPosition = position
        accessory.orientation = true
        return accessory
    }

    /// A new accessory with the same values.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = (UIPointerAccessory.self as NSObject.Type).init() as! UIPointerAccessory
        copy.accessoryShape = accessoryShape?.copy() as? __UIPointerShape
        copy.accessoryPosition = accessoryPosition
        copy.orientation = orientation
        return copy
    }

    /// Accessories are equal when their shapes, positions and turning are.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIPointerAccessory else { return false }
        let sameShape = accessoryShape.map { $0.isEqual(other.accessoryShape) } ?? (other.accessoryShape == nil)
        return sameShape && other.accessoryPosition.offset == accessoryPosition.offset
            && other.accessoryPosition.angle == accessoryPosition.angle && other.orientation == orientation
    }

    /// The same for equal accessories.
    @objc public override var hash: Int { Int(accessoryPosition.angle * 1000) }
}

@objc @implementation
extension UIPointerInteraction {
    @nonobjc final let interactionRecord = PointerInteractionRecord()

    /// An interaction with the delegate, which is not retained.
    @objc(initWithDelegate:) init(delegate: (any UIPointerInteractionDelegate)?) {
        heldDelegate = delegate
        super.init()
    }

    /// An interaction with no delegate.
    @objc override convenience init() {
        self.init(delegate: nil)
    }

    /// The object that gives the regions and styles.
    @objc weak var delegate: (any UIPointerInteractionDelegate)? { heldDelegate }
    @nonobjc private final weak var heldDelegate: (any UIPointerInteractionDelegate)?

    /// Whether the interaction applies; turning it off takes the pointer out of its region.
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { interactionRecord.enabled }
        set {
            interactionRecord.enabled = newValue
            if !newValue { _compatPointerExited() }
        }
    }

    /// The view the interaction is in.
    @objc var view: UIView? { interactionRecord.view }

    /// A view losing the interaction takes the pointer out of its region.
    @objc(willMoveToView:) func willMove(to view: UIView?) {
        _compatPointerExited()
    }

    /// Remembers the view.
    @objc(didMoveToView:) func didMove(to view: UIView?) {
        interactionRecord.view = view
    }

    /// Asks for the region under the pointer again.
    @objc func invalidate() {
        guard let location = interactionRecord.location else { return }
        _compatPointerMoved(toLocation: location, modifiers: interactionRecord.modifiers)
    }

    /// Asks the delegate for the region at the location and, when it changes,
    /// tells the delegate the pointer left the old region and entered the new.
    @objc(_compatPointerMovedToLocation:modifiers:) func _compatPointerMoved(toLocation location: CGPoint, modifiers: UIKeyModifierFlags) {
        guard interactionRecord.enabled, interactionRecord.view != nil else { return }
        move(to: location, modifiers: modifiers, region: region(at: location, modifiers: modifiers))
    }

    /// The delegate's region at a location; the whole view without a delegate that answers.
    @nonobjc final func region(at location: CGPoint, modifiers: UIKeyModifierFlags) -> UIPointerRegion? {
        guard let view = interactionRecord.view else { return nil }
        let defaultRegion = UIPointerRegion._compatRegion(rect: view.bounds, identifier: nil)
        let request = UIPointerRegionRequest()
        request.requestLocation = location
        request.requestModifiers = modifiers
        if let delegate, delegate.responds(to: #selector(UIPointerInteractionDelegate.pointerInteraction(_:regionFor:defaultRegion:))) {
            return delegate.pointerInteraction?(self, regionFor: request, defaultRegion: defaultRegion)
        }
        return view.bounds.contains(location) ? defaultRegion : nil
    }

    /// The pointer is at a location, in a region: when that is another than before, the delegate is told, and what the
    /// style of the region draws takes the place of the old.
    @nonobjc final func move(to location: CGPoint, modifiers: UIKeyModifierFlags, region: UIPointerRegion?) {
        interactionRecord.location = location
        interactionRecord.modifiers = modifiers
        if let old = interactionRecord.region {
            if let region, old.isEqual(region) { return }
            leave(old)
        }
        guard let region else { return }
        interactionRecord.region = region
        interactionRecord.style = delegate?.pointerInteraction?(self, styleFor: region)
        delegate?.pointerInteraction?(self, willEnter: region, animator: PointerAnimator())
        interactionRecord.plate = PointerPlate.over(interactionRecord.style)
    }

    private func leave(_ region: UIPointerRegion) {
        interactionRecord.region = nil
        interactionRecord.style = nil
        interactionRecord.plate?.removeFromSuperview()
        interactionRecord.plate = nil
        delegate?.pointerInteraction?(self, willExit: region, animator: PointerAnimator())
    }

    /// Takes the pointer out of its region.
    @objc func _compatPointerExited() {
        interactionRecord.location = nil
        if let old = interactionRecord.region { leave(old) }
    }

    /// The region the pointer is in.
    @objc var _compatCurrentRegion: UIPointerRegion? { interactionRecord.region }
    /// The style of that region.
    @objc var _compatCurrentStyle: UIPointerStyle? { interactionRecord.style }
}

/// A pointer interaction's state.
final class PointerInteractionRecord {
    weak var view: UIView?
    var enabled = true
    var location: CGPoint?
    var modifiers = UIKeyModifierFlags()
    var region: UIPointerRegion?
    var style: UIPointerStyle?
    /// What the style's effect shows.
    var plate: PointerPlate?
}

/// The animator a pointer delegate is given: nothing animates here, so
/// animations run at once and completions are called as finished.
final class PointerAnimator: NSObject, UIPointerInteractionAnimating {
    func addAnimations(_ animations: @escaping () -> Void) { animations() }
    func addCompletion(_ completion: @escaping (Bool) -> Void) { completion(true) }
}

@objc @implementation
extension UIPointerLockState {
    /// The pointer is never held here.
    @objc(locked) var isLocked: Bool { @objc(isLocked) get { false } }
}

@objc(PointerLockState) @implementation
extension UIScene {
    /// The scene's lock state, which is never locked: there is no way to
    /// hold the pointer here. Mac Catalyst 27.0 gives a state too, not nil.
    @objc var pointerLockState: UIPointerLockState? { PointerLock.unlocked }
}

/// The one lock state, which never locks.
@MainActor enum PointerLock {
    static let unlocked = (UIPointerLockState.self as NSObject.Type).init() as! UIPointerLockState
}
