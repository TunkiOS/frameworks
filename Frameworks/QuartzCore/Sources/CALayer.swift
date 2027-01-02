import CoreGraphics
import Foundation
import ObjectiveC
import QuartzCorePrivate

// A layer's values live in an object of their own: stored properties of
// types whose size can change under library evolution cannot sit in the
// class itself.
final class LayerState {
    var bounds = CGRect.zero
    var position = CGPoint.zero
    var zPosition: CGFloat = 0
    var anchorPoint = CGPoint(x: 0.5, y: 0.5)
    var anchorPointZ: CGFloat = 0
    var transform = CATransform3DMakeTranslation(0, 0, 0)
    var sublayerTransform = CATransform3DMakeTranslation(0, 0, 0)
    var geometryFlipped = false
    /// Whether what the layer holds is laid out from its right edge.
    var flipsHorizontalAxis = false
    var doubleSided = true
    var hidden = false
    var autoresizingMask: CAAutoresizingMask = []

    var dynamicRange = LayerDynamicRange()
    /// How much of the headroom is used for contents of standard and of extended range.
    var contentsCDRStrength: CGFloat = 0
    var contentsEDRStrength: CGFloat = 1
    var contents: Any?
    var contentsRect = CGRect(x: 0, y: 0, width: 1, height: 1)
    var contentsCenter = CGRect(x: 0, y: 0, width: 1, height: 1)
    var contentsGravity = CALayerContentsGravity(rawValue: "resize")
    var contentsScale: CGFloat = 1
    var contentsFormat = CALayerContentsFormat(rawValue: "RGBA8")
    var minificationFilter = CALayerContentsFilter(rawValue: "linear")
    var magnificationFilter = CALayerContentsFilter(rawValue: "linear")
    var minificationFilterBias: Float = 0
    var opaque = false
    var needsDisplayOnBoundsChange = false
    var drawsAsynchronously = false
    var shouldRasterize = false
    var rasterizationScale: CGFloat = 1

    var edgeAntialiasingMask: CAEdgeAntialiasingMask = [.layerLeftEdge, .layerRightEdge, .layerBottomEdge, .layerTopEdge]
    var allowsEdgeAntialiasing = false
    var allowsGroupOpacity = true
    var backgroundColor: CGColor?
    var cornerRadius: CGFloat = 0
    var cornerRadii = CACornerRadii()
    var maskedCorners: CACornerMask = [.layerMinXMinYCorner, .layerMaxXMinYCorner, .layerMinXMaxYCorner, .layerMaxXMaxYCorner]
    var cornerCurve = CALayerCornerCurve(rawValue: "circular")
    var borderWidth: CGFloat = 0
    var borderColor: CGColor? = CGColor(gray: 0, alpha: 1)
    var opacity: Float = 1
    var compositingFilter: Any?
    var filters: [Any]?
    var backgroundFilters: [Any]?
    var masksToBounds = false
    var mask: CALayer?
    var shadowColor: CGColor? = CGColor(gray: 0, alpha: 1)
    var shadowOpacity: Float = 0
    var shadowOffset = CGSize(width: 0, height: -3)
    var shadowRadius: CGFloat = 3
    var shadowPath: CGPath?

    var name: String?
    weak var delegate: CALayerDelegate?
    var actions: [String: Any]?
    var style: [AnyHashable: Any]?
    /// Values stored under keys the layer does not define.
    var extra: [String: Any] = [:]
    var explicitlySetKeys: Set<String> = []

    weak var superlayer: CALayer?
    var sublayers: [CALayer] = []
    /// The model layer a presentation layer copies.
    weak var model: CALayer?

    var beginTime: CFTimeInterval = 0
    var duration: CFTimeInterval = .infinity
    var speed: Float = 1
    var timeOffset: CFTimeInterval = 0
    var repeatCount: Float = 0
    var repeatDuration: CFTimeInterval = 0
    var autoreverses = false
    var fillMode = "removed"

    /// The animations running on the layer, in the order they were added,
    /// each under the key it was added with.
    var animations: [(key: String, animation: CAAnimation)] = []
    /// The presentation modifiers on the layer, in the order they were added.
    var modifiers: [PresentationModifierState] = []
    /// Numbers the animations added without a key.
    var unnamedAnimations = 0

    var layoutManager: CALayoutManager?
    var constraints: [CAConstraint] = []
    var committed = false
    var needsLayout = true
    var needsDisplay = false

    /// Takes every value of another layer's state except its place in the tree.
    func copyValues(from other: LayerState) {
        bounds = other.bounds; position = other.position; zPosition = other.zPosition
        anchorPoint = other.anchorPoint; anchorPointZ = other.anchorPointZ
        transform = other.transform; sublayerTransform = other.sublayerTransform
        geometryFlipped = other.geometryFlipped; flipsHorizontalAxis = other.flipsHorizontalAxis; doubleSided = other.doubleSided; hidden = other.hidden
        autoresizingMask = other.autoresizingMask
        contents = other.contents; contentsRect = other.contentsRect; contentsCenter = other.contentsCenter
        contentsGravity = other.contentsGravity; contentsScale = other.contentsScale
        contentsFormat = other.contentsFormat
        dynamicRange = other.dynamicRange
        contentsCDRStrength = other.contentsCDRStrength; contentsEDRStrength = other.contentsEDRStrength
        minificationFilter = other.minificationFilter; magnificationFilter = other.magnificationFilter
        minificationFilterBias = other.minificationFilterBias
        opaque = other.opaque; needsDisplayOnBoundsChange = other.needsDisplayOnBoundsChange
        drawsAsynchronously = other.drawsAsynchronously
        shouldRasterize = other.shouldRasterize; rasterizationScale = other.rasterizationScale
        edgeAntialiasingMask = other.edgeAntialiasingMask; allowsEdgeAntialiasing = other.allowsEdgeAntialiasing
        allowsGroupOpacity = other.allowsGroupOpacity
        backgroundColor = other.backgroundColor; cornerRadius = other.cornerRadius
        cornerRadii = other.cornerRadii
        maskedCorners = other.maskedCorners; cornerCurve = other.cornerCurve
        borderWidth = other.borderWidth; borderColor = other.borderColor; opacity = other.opacity
        compositingFilter = other.compositingFilter; filters = other.filters
        backgroundFilters = other.backgroundFilters; masksToBounds = other.masksToBounds
        shadowColor = other.shadowColor; shadowOpacity = other.shadowOpacity
        shadowOffset = other.shadowOffset; shadowRadius = other.shadowRadius; shadowPath = other.shadowPath
        name = other.name; delegate = other.delegate; actions = other.actions; style = other.style
        extra = other.extra
        explicitlySetKeys = other.explicitlySetKeys
        beginTime = other.beginTime; duration = other.duration; speed = other.speed
        timeOffset = other.timeOffset; repeatCount = other.repeatCount
        repeatDuration = other.repeatDuration; autoreverses = other.autoreverses
        fillMode = other.fillMode
        layoutManager = other.layoutManager
        constraints = other.constraints
        committed = other.committed
    }
}

// MARK: - Helpers

private func planar(_ t: CATransform3D) -> CGAffineTransform { CATransform3DGetAffineTransform(t) }

private func isIdentity(_ t: CATransform3D) -> Bool { CATransform3DIsIdentity(t) }

/// Whether a value stands for "no action" where actions are looked up.
private func isNull(_ value: Any?) -> Bool { value is NSNull }

/// An action found in a dictionary, by key: nil when absent or null.
private func lookup(in table: Any?, for key: String) -> (found: Bool, action: CAAction?) {
    guard let dictionary = table as? [AnyHashable: Any], let entry = dictionary[key] else { return (false, nil) }
    if isNull(entry) { return (true, nil) }
    return (true, entry as? CAAction)
}

private let drawSelector = NSSelectorFromString("drawInContext:")

@objc @implementation
extension CALayer {
    @nonobjc private let state = LayerState()

    // MARK: Making layers

    /// Makes an empty layer.
    @objc override init() {
        super.init()
    }

    /// Makes a layer for a subclass to fill from another; the values are
    /// copied by the caller, as presentation layers are made.
    @objc(initWithLayer:) init(layer: Any) {
        super.init()
    }

    // MARK: Archiving

    /// The keys a layer of this class archives: the layer's own, then those of the subclass.
    @nonobjc private final var archivedKeys: [String] {
        var keys = ["bounds", "position", "zPosition", "anchorPoint", "anchorPointZ", "transform", "sublayerTransform",
                    "geometryFlipped", "doubleSided", "hidden", "contentsRect", "contentsCenter", "contentsGravity", "contentsScale", "contentsCDRStrength", "contentsEDRStrength",
                    "contentsFormat", "minificationFilter", "magnificationFilter", "minificationFilterBias", "opaque",
                    "needsDisplayOnBoundsChange", "drawsAsynchronously", "shouldRasterize", "rasterizationScale",
                    "edgeAntialiasingMask", "allowsEdgeAntialiasing", "allowsGroupOpacity", "backgroundColor", "cornerRadius",
                    "maskedCorners", "cornerCurve", "borderWidth", "borderColor", "opacity", "masksToBounds", "shadowColor",
                    "shadowOpacity", "shadowOffset", "shadowRadius", "name", "autoresizingMask", "beginTime", "duration", "speed",
                    "timeOffset", "repeatCount", "repeatDuration", "autoreverses", "fillMode", "sublayers", "mask"]
        switch self {
        case is CAShapeLayer:
            keys += ["fillColor", "fillRule", "strokeColor", "strokeStart", "strokeEnd", "lineWidth", "miterLimit", "lineCap",
                     "lineJoin", "lineDashPhase", "lineDashPattern"]
        case is CAGradientLayer: keys += ["colors", "locations", "startPoint", "endPoint", "type"]
        case is CATextLayer: keys += ["fontSize", "foregroundColor", "wrapped", "truncationMode", "alignmentMode"]
        case is CAScrollLayer: keys += ["scrollMode"]
        case is CATiledLayer: keys += ["tileSize", "levelsOfDetail", "levelsOfDetailBias"]
        case is CAReplicatorLayer:
            keys += ["instanceCount", "instanceDelay", "instanceTransform", "instanceColor", "preservesDepth",
                     "instanceRedOffset", "instanceGreenOffset", "instanceBlueOffset", "instanceAlphaOffset"]
        case is CAEmitterLayer:
            keys += ["birthRate", "lifetime", "emitterPosition", "emitterSize", "emitterShape", "emitterMode", "renderMode",
                     "preservesDepth", "velocity", "scale", "spin", "seed", "emitterDepth", "emitterZPosition"]
        default: break
        }
        return keys
    }

    /// The classes an archived value may be.
    @nonobjc private static let archivedClasses: [AnyClass] = [
        NSNumber.self, NSString.self, NSValue.self, NSArray.self, NSDictionary.self, NSNull.self, NSData.self,
        CALayer.self, CAShapeLayer.self, CAGradientLayer.self, CATextLayer.self, CAScrollLayer.self, CATiledLayer.self,
        CAReplicatorLayer.self, CATransformLayer.self, CAEmitterLayer.self, CAMetalLayer.self, CAEAGLLayer.self, CABackdropLayer.self,
    ]

    /// The keys whose values are colors, which key-value coding does not hand over as objects.
    @nonobjc private static let colorKeys: Set<String> = ["backgroundColor", "borderColor", "shadowColor", "fillColor", "strokeColor", "foregroundColor", "instanceColor"]

    /// Whether the layer's class has a property of a color's key.
    @nonobjc private final func defines(_ key: String) -> Bool { class_getProperty(type(of: self), key) != nil }

    /// A color the layer keeps under a key.
    @nonobjc private final func color(forKey key: String) -> CGColor? {
        switch (key, self) {
        case ("backgroundColor", _): return backgroundColor
        case ("borderColor", _): return borderColor
        case ("shadowColor", _): return shadowColor
        case ("fillColor", let layer as CAShapeLayer): return layer.fillColor
        case ("strokeColor", let layer as CAShapeLayer): return layer.strokeColor
        case ("foregroundColor", let layer as CATextLayer): return layer.foregroundColor
        case ("instanceColor", let layer as CAReplicatorLayer): return layer.instanceColor
        default: return nil
        }
    }

    /// Sets a color the layer keeps under a key.
    @nonobjc private final func setColor(_ color: CGColor?, forKey key: String) {
        switch (key, self) {
        case ("backgroundColor", _): backgroundColor = color
        case ("borderColor", _): borderColor = color
        case ("shadowColor", _): shadowColor = color
        case ("fillColor", let layer as CAShapeLayer): layer.fillColor = color
        case ("strokeColor", let layer as CAShapeLayer): layer.strokeColor = color
        case ("foregroundColor", let layer as CATextLayer): layer.foregroundColor = color
        case ("instanceColor", let layer as CAReplicatorLayer): layer.instanceColor = color
        default: break
        }
    }

    /// Archiving is secure.
    @objc class var supportsSecureCoding: Bool { true }

    /// A key is archived after its corresponding layer value has been set.
    @objc(shouldArchiveValueForKey:) func shouldArchiveValue(forKey key: String) -> Bool {
        state.explicitlySetKeys.contains(key) && archivedKeys.contains(key)
    }

    /// Archives the layer's values, its sublayers and its mask. Contents, paths, fonts, filters, the delegate and the actions are left out.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        for key in archivedKeys {
            let value: Any?
            if CALayer.colorKeys.contains(key) { value = color(forKey: key) } else { value = self.value(forKey: key) }
            guard let value, let archived = ArchiveValues.archivable(value) else { continue }
            coder.encode(archived, forKey: key)
        }
    }

    /// Makes the layer from an archive; values it holds none for keep their defaults.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        for key in archivedKeys where coder.containsValue(forKey: key) {
            guard let value = coder.decodeObject(of: CALayer.archivedClasses, forKey: key) else { continue }
            switch key {
            case "transform", "sublayerTransform", "instanceTransform":
                if let numbers = (value as? [NSNumber])?.map({ $0.doubleValue }), let boxed = ArchiveValues.boxedTransform(numbers) {
                    setValue(boxed, forKey: key)
                }
            default:
                let restored = ArchiveValues.restored(value)
                if CALayer.colorKeys.contains(key) {
                    if CFGetTypeID(restored as CFTypeRef) == CGColor.typeID { setColor(restored as! CGColor, forKey: key) }
                } else {
                    setValue(restored, forKey: key)
                }
            }
        }
    }

    /// The layer's values as presented now; with no animations, a copy of the model's.
    @objc(presentationLayer) func presentation() -> Self? { presentation(at: nil) }

    @nonobjc private final func presentation(at time: CFTimeInterval?) -> Self? {
        typealias Allocate = @convention(c) (AnyClass, Selector) -> UnsafeRawPointer
        typealias Initialize = @convention(c) (UnsafeRawPointer, Selector, UnsafeRawPointer) -> UnsafeRawPointer?
        let cls: AnyClass = type(of: self)
        guard let meta = object_getClass(cls),
              let allocate = class_getMethodImplementation(meta, NSSelectorFromString("alloc")),
              let initialize = class_getMethodImplementation(cls, NSSelectorFromString("initWithLayer:")) else { return nil }
        let raw = unsafeBitCast(allocate, to: Allocate.self)(cls, NSSelectorFromString("alloc"))
        let source = Unmanaged.passUnretained(self).toOpaque()
        guard let made = unsafeBitCast(initialize, to: Initialize.self)(raw, NSSelectorFromString("initWithLayer:"), UnsafeRawPointer(source)) else { return nil }
        let copy = unsafeDowncast(Unmanaged<CALayer>.fromOpaque(made).takeRetainedValue(), to: Self.self)
        copy.state.copyValues(from: state)
        copy.state.model = state.model ?? self
        if state.model == nil { applyAnimations(to: copy, at: time ?? currentLocalTime()) }
        return copy
    }

    /// The presentation layer as it is at a time of the layer's own, which
    /// is what the begin times of its animations are in.
    @objc(_compatPresentationLayerAtTime:) func _compatPresentationLayer(atTime time: CFTimeInterval) -> Self? {
        presentation(at: time)
    }

    /// The model layer: itself, or what a presentation layer copies.
    @objc(modelLayer) func model() -> Self { unsafeDowncast(state.model ?? self, to: Self.self) }

    // MARK: Class defaults

    /// The value of a key before anything sets it, for the keys that have one.
    @objc(defaultValueForKey:) class func defaultValue(forKey key: String) -> Any? {
        switch key {
        case "opacity": return NSNumber(value: Float(1))
        case "anchorPoint": return boxedValue(CGPoint(x: 0.5, y: 0.5))
        case "hidden", "masksToBounds", "geometryFlipped", "needsDisplayOnBoundsChange", "opaque": return NSNumber(value: false)
        case "doubleSided": return NSNumber(value: true)
        case "shadowRadius": return NSNumber(value: Double(3))
        case "shadowOffset": return boxedValue(CGSize(width: 0, height: -3))
        case "contentsScale", "rasterizationScale", "contentsEDRStrength": return NSNumber(value: Double(1))
        case "contentsCDRStrength": return NSNumber(value: Double(0))
        case "contentsRect": return boxedValue(CGRect(x: 0, y: 0, width: 1, height: 1))
        case "speed": return NSNumber(value: Float(1))
        case "duration": return NSNumber(value: Double.infinity)
        case "maskedCorners": return NSNumber(value: UInt(15))
        case "shadowColor": return CGColor(gray: 0, alpha: 1)
        default: return nil
        }
    }

    /// No key needs a new display when it changes; subclasses say which do.
    @objc(needsDisplayForKey:) class func needsDisplay(forKey key: String) -> Bool { false }

    /// The action used when nothing else supplies one: none.
    @objc(defaultActionForKey:) class func defaultAction(forKey event: String) -> CAAction? { nil }

    // MARK: Changing values

    /// Asks for the action for a key, if actions are on; the transaction's switch turns them all off.
    @nonobjc private final func pendingAction(_ key: String) -> CAAction? {
        CATransaction.disableActions() ? nil : action(forKey: key)
    }

    /// Changes a value, with the action for its key asked before and run after.
    @nonobjc private final func assign<T>(_ key: String, _ path: ReferenceWritableKeyPath<LayerState, T>, _ value: T,
                                    equal: (T, T) -> Bool, then: (() -> Void)? = nil) {
        state.explicitlySetKeys.insert(key)
        guard !equal(state[keyPath: path], value) else { return }
        let pending = pendingAction(key)
        state[keyPath: path] = value
        then?()
        if type(of: self).needsDisplay(forKey: key) { setNeedsDisplay() }
        pending?.run(forKey: key, object: self, arguments: nil)
    }

    @nonobjc private final func assign<T: Equatable>(_ key: String, _ path: ReferenceWritableKeyPath<LayerState, T>, _ value: T,
                                               then: (() -> Void)? = nil) {
        assign(key, path, value, equal: { $0 == $1 }, then: then)
    }

    /// Asks before and runs after a change that is not one value being replaced.
    @nonobjc private final func perform(_ key: String, _ change: () -> Void) {
        state.explicitlySetKeys.insert(key)
        let pending = pendingAction(key)
        change()
        pending?.run(forKey: key, object: self, arguments: nil)
    }

    // MARK: Geometry

    /// The layer's coordinate space.
    @objc var bounds: CGRect {
        get { state.bounds }
        set {
            let oldSize = state.bounds.size
            assign("bounds", \.bounds, newValue) { [self] in
                state.needsLayout = true
                #if os(macOS) || targetEnvironment(macCatalyst)
                if oldSize != newValue.size { resizeSublayers(withOldSize: oldSize) }
                #endif
            }
            if state.needsDisplayOnBoundsChange { setNeedsDisplay() }
        }
    }

    /// Where the anchor point is, in the superlayer.
    @objc var position: CGPoint {
        get { state.position }
        set { assign("position", \.position, newValue) }
    }

    /// The depth that orders overlapping sublayers.
    @objc var zPosition: CGFloat {
        get { state.zPosition }
        set { assign("zPosition", \.zPosition, newValue) }
    }

    /// The point the layer transforms about, in unit coordinates.
    @objc var anchorPoint: CGPoint {
        get { state.anchorPoint }
        set { assign("anchorPoint", \.anchorPoint, newValue) }
    }

    /// The z part of the anchor point.
    @objc var anchorPointZ: CGFloat {
        get { state.anchorPointZ }
        set { assign("anchorPointZ", \.anchorPointZ, newValue) }
    }

    /// The transform applied about the anchor point.
    @objc var transform: CATransform3D {
        get { state.transform }
        set { assign("transform", \.transform, newValue, equal: { CATransform3DEqualToTransform($0, $1) }) }
    }

    /// The transform as a planar one: the identity unless it acts on the plane alone.
    @objc func affineTransform() -> CGAffineTransform {
        CATransform3DIsAffine(state.transform) ? planar(state.transform) : .identity
    }

    /// Replaces the transform with the 3D form of a planar one.
    @objc func setAffineTransform(_ m: CGAffineTransform) {
        transform = CATransform3DMakeAffineTransform(m)
    }

    /// The box the layer takes in its superlayer; setting it moves and resizes the layer.
    @objc var frame: CGRect {
        get {
            let size = state.bounds.size
            let local = CGRect(x: -state.anchorPoint.x * size.width, y: -state.anchorPoint.y * size.height,
                               width: size.width, height: size.height)
            let box = local.applying(planar(state.transform))
            return CGRect(x: box.minX + state.position.x, y: box.minY + state.position.y, width: box.width, height: box.height)
        }
        set {
            // QUIRK: the size goes through the transform's inverse as a pair of lengths, whose signs are then dropped, so under a
            // turn that is not a quarter one the frame read back is not the one given. A transform without an inverse is
            // taken as its own. Observed on Mac Catalyst 27.0, pinned by the turned frames in runLayerTests.
            let planar = planar(state.transform)
            let turned = CGSize(width: newValue.width, height: newValue.height).applying(planar.inverted())
            let size = CGSize(width: abs(turned.width), height: abs(turned.height))
            position = CGPoint(x: newValue.minX + state.anchorPoint.x * newValue.width - planar.tx,
                               y: newValue.minY + state.anchorPoint.y * newValue.height - planar.ty)
            if size != state.bounds.size {
                var changed = state.bounds
                changed.size = size
                bounds = changed
            }
        }
    }

    /// The transform applied to sublayers, about this layer's anchor point.
    @objc var sublayerTransform: CATransform3D {
        get { state.sublayerTransform }
        set { assign("sublayerTransform", \.sublayerTransform, newValue, equal: { CATransform3DEqualToTransform($0, $1) }) }
    }

    /// Whether the layer's own coordinates are mirrored across its bounds, with all it holds.
    /// QUIRK: no header declares the property, which the runtime lists; the system's UIKit sets it on a collection view whose
    /// layout is turned from right to left, and on its cells, which are so mirrored twice and read as ever. Observed with
    /// layers' public conversions on Mac Catalyst 27.0, pinned by the conversion tests in LayerTests.
    @objc(flipsHorizontalAxis) final var flipsHorizontalAxis: Bool {
        get { state.flipsHorizontalAxis }
        set { assign("flipsHorizontalAxis", \.flipsHorizontalAxis, newValue) }
    }

    /// The getter of `geometryFlipped`, under the name the header gives it.
    @objc(isGeometryFlipped) final func geometryFlippedGetter() -> Bool { state.geometryFlipped }
    /// Whether the layer's coordinates run the other way vertically.
    @objc(geometryFlipped) var isGeometryFlipped: Bool {
        get { state.geometryFlipped }
        set { assign("geometryFlipped", \.geometryFlipped, newValue) }
    }

    /// The getter of `doubleSided`, under the name the header gives it.
    @objc(isDoubleSided) final func doubleSidedGetter() -> Bool { state.doubleSided }
    /// Whether the layer shows when it faces away.
    @objc(doubleSided) var isDoubleSided: Bool {
        get { state.doubleSided }
        set { assign("doubleSided", \.doubleSided, newValue) }
    }

    /// The getter of `hidden`, under the name the header gives it.
    @objc(isHidden) final func hiddenGetter() -> Bool { state.hidden }
    /// Whether the layer is out of hit tests and display.
    @objc(hidden) var isHidden: Bool {
        get { state.hidden }
        set { assign("hidden", \.hidden, newValue) }
    }

    /// Springs and struts applied when a superlayer changes size.
    @objc var autoresizingMask: CAAutoresizingMask {
        get { state.autoresizingMask }
        set { assign("autoresizingMask", \.autoresizingMask, newValue) }
    }

    #if os(macOS) || targetEnvironment(macCatalyst)
    /// Resizes each sublayer in response to a change in this layer's bounds size.
    @objc(resizeSublayersWithOldSize:) func resizeSublayers(withOldSize size: CGSize) {
        for child in state.sublayers { child.resize(withOldSuperlayerSize: size) }
    }

    /// Applies the layer's autoresizing mask along each axis.
    @objc(resizeWithOldSuperlayerSize:) func resize(withOldSuperlayerSize size: CGSize) {
        // A layer without a mask is left alone: its frame set to itself would change the size of one that is turned.
        guard let parent = superlayer, !autoresizingMask.isEmpty else { return }
        let frame = self.frame
        let mask = autoresizingMask.rawValue
        let x = autoresizedAxis(origin: frame.origin.x, extent: frame.width, oldSize: size.width,
                                newSize: parent.bounds.width, mask: mask & 7)
        let y = autoresizedAxis(origin: frame.origin.y, extent: frame.height, oldSize: size.height,
                                newSize: parent.bounds.height, mask: (mask >> 3) & 7)
        self.frame = CGRect(x: x.origin, y: y.origin, width: x.extent, height: y.extent)
    }
    #endif

    // MARK: Contents

    /// What the layer shows.
    @objc var contents: Any? {
        get { state.contents }
        set {
            if state.contents == nil && newValue == nil { return }
            perform("contents") { state.contents = newValue }
        }
    }

    /// The part of the contents shown, in unit coordinates.
    @objc var contentsRect: CGRect {
        get { state.contentsRect }
        set { assign("contentsRect", \.contentsRect, newValue) }
    }

    /// The stretchable middle of the contents, in unit coordinates.
    @objc var contentsCenter: CGRect {
        get { state.contentsCenter }
        set { assign("contentsCenter", \.contentsCenter, newValue) }
    }

    /// How the contents sit within the bounds.
    @objc var contentsGravity: CALayerContentsGravity {
        get { state.contentsGravity }
        set { assign("contentsGravity", \.contentsGravity, newValue) }
    }

    /// Pixels per point of the contents.
    @objc var contentsScale: CGFloat {
        get { state.contentsScale }
        set { assign("contentsScale", \.contentsScale, newValue) }
    }

    /// The pixel format of the contents.
    /// Whether extended brightness is requested through the legacy flag.
    @objc var wantsExtendedDynamicRangeContent: Bool {
        get { state.dynamicRange.wantsExtendedContent }
        set { state.dynamicRange.wantsExtendedContent = newValue }
    }

    /// The tone mapping policy for this layer.
    @available(macOS 15.0, iOS 18.0, *)
    @objc var toneMapMode: CALayer.ToneMapMode {
        get { CALayer.ToneMapMode(rawValue: state.dynamicRange.toneMapMode) }
        set { state.dynamicRange.toneMapMode = newValue.rawValue }
    }

    /// The requested display brightness range.
    @available(macOS 26.0, iOS 26.0, *)
    @objc var preferredDynamicRange: CALayer.DynamicRange {
        get { CALayer.DynamicRange(rawValue: state.dynamicRange.preferredRange) }
        set { state.dynamicRange.preferredRange = newValue.rawValue }
    }

    /// The brightness headroom encoded by the layer contents.
    @available(macOS 26.0, iOS 26.0, *)
    @objc var contentsHeadroom: CGFloat {
        get { CGFloat(state.dynamicRange.headroom) }
        set { state.dynamicRange.headroom = Double(newValue) }
    }

    // QUIRK: no header declares these two. They are 0 and 1 at first, and any number is kept. Observed on macOS 27.0; LayerTests
    // pins it. Nothing is drawn above the standard range here.
    @objc private var contentsCDRStrength: CGFloat {
        get { state.contentsCDRStrength }
        set { state.contentsCDRStrength = newValue }
    }
    @objc private var contentsEDRStrength: CGFloat {
        get { state.contentsEDRStrength }
        set { state.contentsEDRStrength = newValue }
    }

    /// The format used for the layer contents.
    @objc var contentsFormat: CALayerContentsFormat {
        get { state.contentsFormat }
        set { assign("contentsFormat", \.contentsFormat, newValue) }
    }

    /// The filter for drawing the contents smaller.
    @objc var minificationFilter: CALayerContentsFilter {
        get { state.minificationFilter }
        set { assign("minificationFilter", \.minificationFilter, newValue) }
    }

    /// The filter for drawing the contents larger.
    @objc var magnificationFilter: CALayerContentsFilter {
        get { state.magnificationFilter }
        set { assign("magnificationFilter", \.magnificationFilter, newValue) }
    }

    /// A bias on the minification filter.
    @objc var minificationFilterBias: Float {
        get { state.minificationFilterBias }
        set { assign("minificationFilterBias", \.minificationFilterBias, newValue) }
    }

    /// The getter of `opaque`, under the name the header gives it.
    @objc(isOpaque) final func opaqueGetter() -> Bool { state.opaque }
    /// Whether the contents are free of transparency.
    @objc(opaque) var isOpaque: Bool {
        get { state.opaque }
        set { assign("opaque", \.opaque, newValue) }
    }

    /// Whether a change of the bounds' size marks the layer for display.
    @objc var needsDisplayOnBoundsChange: Bool {
        get { state.needsDisplayOnBoundsChange }
        set { assign("needsDisplayOnBoundsChange", \.needsDisplayOnBoundsChange, newValue) }
    }

    /// Kept as set.
    @objc var drawsAsynchronously: Bool {
        get { state.drawsAsynchronously }
        set { assign("drawsAsynchronously", \.drawsAsynchronously, newValue) }
    }

    /// Whether the layer is flattened to one image before it composites.
    @objc var shouldRasterize: Bool {
        get { state.shouldRasterize }
        set { assign("shouldRasterize", \.shouldRasterize, newValue) }
    }

    /// The scale of the flattened image.
    @objc var rasterizationScale: CGFloat {
        get { state.rasterizationScale }
        set { assign("rasterizationScale", \.rasterizationScale, newValue) }
    }

    // MARK: Appearance

    /// The edges that are smoothed.
    @objc var edgeAntialiasingMask: CAEdgeAntialiasingMask {
        get { state.edgeAntialiasingMask }
        set { assign("edgeAntialiasingMask", \.edgeAntialiasingMask, newValue) }
    }

    /// Whether edges are smoothed at all.
    @objc var allowsEdgeAntialiasing: Bool {
        get { state.allowsEdgeAntialiasing }
        set { assign("allowsEdgeAntialiasing", \.allowsEdgeAntialiasing, newValue) }
    }

    /// Whether opacity applies to the layer and its sublayers as one.
    @objc var allowsGroupOpacity: Bool {
        get { state.allowsGroupOpacity }
        set { assign("allowsGroupOpacity", \.allowsGroupOpacity, newValue) }
    }

    /// The color behind the contents.
    @objc var backgroundColor: CGColor? {
        get { state.backgroundColor }
        set { assign("backgroundColor", \.backgroundColor, newValue) }
    }

    /// The radius of the rounded corners.
    @objc var cornerRadius: CGFloat {
        get { state.cornerRadius }
        set { assign("cornerRadius", \.cornerRadius, newValue) }
    }

    /// Which corners are rounded.
    @objc var maskedCorners: CACornerMask {
        get { state.maskedCorners }
        set { assign("maskedCorners", \.maskedCorners, newValue) }
    }

    /// The curve of the rounded corners.
    /// The expansion of the curve's corner bounding box.
    @objc(cornerCurveExpansionFactor:) class func cornerCurveExpansionFactor(_ curve: CALayerCornerCurve) -> CGFloat {
        CGFloat(QuartzCorePrivate.cornerCurveExpansionFactor(curve.rawValue))
    }

    @objc var cornerCurve: CALayerCornerCurve {
        get { state.cornerCurve }
        set { assign("cornerCurve", \.cornerCurve, newValue) }
    }

    /// A radius for each corner, which takes the place of the one for all once one is set.
    @objc var cornerRadii: CACornerRadii {
        get { state.cornerRadii }
        set {
            assign("cornerRadii", \.cornerRadii, newValue, equal: {
                $0.minXMinY == $1.minXMinY && $0.maxXMinY == $1.maxXMinY && $0.minXMaxY == $1.minXMaxY && $0.maxXMaxY == $1.maxXMaxY
            })
        }
    }

    /// The width of the border.
    @objc var borderWidth: CGFloat {
        get { state.borderWidth }
        set { assign("borderWidth", \.borderWidth, newValue) }
    }

    /// The color of the border.
    @objc var borderColor: CGColor? {
        get { state.borderColor }
        set { assign("borderColor", \.borderColor, newValue) }
    }

    /// How opaque the layer is, from 0 to 1.
    @objc var opacity: Float {
        get { state.opacity }
        set { assign("opacity", \.opacity, newValue) }
    }

    /// A filter for compositing with what is behind.
    @objc var compositingFilter: Any? {
        get { state.compositingFilter }
        set {
            if state.compositingFilter == nil && newValue == nil { return }
            perform("compositingFilter") { state.compositingFilter = newValue }
        }
    }

    /// Filters for the layer's contents.
    @objc var filters: [Any]? {
        get { state.filters }
        set { perform("filters") { state.filters = newValue } }
    }

    /// Filters for what is behind the layer.
    @objc var backgroundFilters: [Any]? {
        get { state.backgroundFilters }
        set { perform("backgroundFilters") { state.backgroundFilters = newValue } }
    }

    /// Whether the contents and sublayers are clipped to the bounds.
    @objc var masksToBounds: Bool {
        get { state.masksToBounds }
        set { assign("masksToBounds", \.masksToBounds, newValue) }
    }

    /// A layer whose alpha decides what shows; its superlayer is this one.
    @objc var mask: CALayer? {
        get { state.mask }
        set {
            guard state.mask !== newValue else { return }
            perform("mask") {
                if let old = state.mask, old.state.superlayer === self { old.state.superlayer = nil }
                // First out of where it was, which may be among this layer's sublayers.
                newValue?.removeFromSuperlayerQuietly()
                state.mask = newValue
                newValue?.state.superlayer = self
            }
        }
    }

    /// The shadow's color.
    @objc var shadowColor: CGColor? {
        get { state.shadowColor }
        set { assign("shadowColor", \.shadowColor, newValue) }
    }

    /// The shadow's opacity.
    @objc var shadowOpacity: Float {
        get { state.shadowOpacity }
        set { assign("shadowOpacity", \.shadowOpacity, newValue) }
    }

    /// The shadow's offset.
    @objc var shadowOffset: CGSize {
        get { state.shadowOffset }
        set { assign("shadowOffset", \.shadowOffset, newValue) }
    }

    /// The shadow's blur radius.
    @objc var shadowRadius: CGFloat {
        get { state.shadowRadius }
        set { assign("shadowRadius", \.shadowRadius, newValue) }
    }

    /// The shadow's outline.
    @objc var shadowPath: CGPath? {
        get { state.shadowPath }
        set { assign("shadowPath", \.shadowPath, newValue) }
    }

    // MARK: Identity, delegate, actions

    /// The layer's name.
    @objc var name: String? {
        get { state.name }
        set { assign("name", \.name, newValue) }
    }

    /// The delegate, not retained.
    @objc weak var delegate: CALayerDelegate? {
        get { state.delegate }
        set { state.delegate = newValue }
    }

    /// Actions by key.
    @objc var actions: [String: CAAction]? {
        get { state.actions as? [String: CAAction] }
        set { state.actions = newValue }
    }

    /// The style dictionary, whose "actions" entry holds more actions.
    @objc var style: [AnyHashable: Any]? {
        get { state.style }
        set { state.style = newValue }
    }

    /// The action for a key: the delegate's, then the layer's actions, then the style's, then the class default.
    @objc(actionForKey:) func action(forKey event: String) -> CAAction? {
        if let delegate = state.delegate {
            // A delegate that answers NSNull ends the search, as does one that answers an action.
            let delegateObject = delegate as AnyObject
            if delegateObject.responds(to: #selector(CALayerDelegate.action(for:forKey:))) {
                if let found = delegate.action?(for: self, forKey: event) {
                    return isNull(found) ? nil : found
                }
            }
        }
        let own = lookup(in: state.actions, for: event)
        if own.found { return own.action }
        if let styled = state.style?["actions"] {
            let found = lookup(in: styled, for: event)
            if found.found { return found.action }
        }
        return type(of: self).defaultAction(forKey: event) ?? implicitAction(forKey: event)
    }

    // MARK: Implicit animations

    /// The keys whose changes animate on their own for a layer in a tree.
    @nonobjc private static let implicitKeys: Set<String> = [
        "position", "bounds", "anchorPoint", "anchorPointZ", "zPosition", "transform", "sublayerTransform", "opacity",
        "backgroundColor", "borderColor", "borderWidth", "cornerRadius", "shadowColor", "shadowOpacity", "shadowOffset",
        "shadowRadius", "contentsRect", "contentsCenter",
        "fillColor", "strokeColor", "lineWidth", "miterLimit", "strokeStart", "strokeEnd", "lineDashPhase",
        "colors", "locations", "startPoint", "endPoint", "foregroundColor", "fontSize",
        "instanceCount", "instanceDelay", "instanceTransform", "instanceColor",
    ]

    /// The value a layer shows for an animatable key, as an animation takes it.
    @nonobjc private final func presentedValue(forKey key: String) -> Any? {
        if CALayer.colorKeys.contains(key) { return color(forKey: key) }
        return value(forKey: key)
    }

    /// The action a change to a key starts when nothing supplies one: for a layer in a tree, an animation from the value shown now to the new one, over the transaction's duration.
    @nonobjc private final func implicitAction(forKey key: String) -> CAAction? {
        guard state.superlayer != nil, state.committed, CALayer.implicitKeys.contains(key) else { return nil }
        guard let from = (presentation() ?? self).presentedValue(forKey: key) else { return nil }
        return ImplicitAction(from: from)
    }

    // MARK: Undefined keys

    /// Keys the layer does not define are stored, and read back. Foundation takes a color's key for one, since a color is no
    /// object to it; the color itself is set then.
    @objc(setValue:forUndefinedKey:) public override func setValue(_ value: Any?, forUndefinedKey key: String) {
        if CALayer.colorKeys.contains(key), defines(key), value.map({ CFGetTypeID($0 as CFTypeRef) == CGColor.typeID }) ?? true {
            return setColor(value.map { $0 as! CGColor }, forKey: key)
        }
        state.extra[key] = value
    }

    /// The value stored under a key the layer does not define; nil if none.
    @objc(valueForUndefinedKey:) public override func value(forUndefinedKey key: String) -> Any? {
        if CALayer.colorKeys.contains(key), defines(key) { return color(forKey: key) }
        return state.extra[key]
    }

    /// Reads a key path; the parts of a point, size or rectangle property ("bounds.size.width") are numbers.
    @objc(valueForKeyPath:) public override func value(forKeyPath keyPath: String) -> Any? {
        if let part = TransformPart(keyPath) { return NSNumber(value: part.read(state.transform.doubles)) }
        let parts = keyPath.split(separator: ".")
        guard parts.count > 1, let first = parts.first,
              let structure = Structure(value(forKey: String(first))) else { return super.value(forKeyPath: keyPath) }
        return structure.part(parts.dropFirst())
    }

    /// Sets a key path; a part of a point, size or rectangle property is set alone.
    @objc(setValue:forKeyPath:) public override func setValue(_ value: Any?, forKeyPath keyPath: String) {
        if let part = TransformPart(keyPath), let number = (value as? NSNumber)?.doubleValue {
            transform = CATransform3D(doubles: part.write(number, into: state.transform.doubles))
            return
        }
        let parts = keyPath.split(separator: ".")
        guard parts.count > 1, let first = parts.first, let structure = Structure(self.value(forKey: String(first))) else {
            super.setValue(value, forKeyPath: keyPath)
            return
        }
        if let changed = structure.replacing(parts.dropFirst(), with: value) {
            setValue(changed.boxed, forKey: String(first))
        }
    }

    // MARK: Layer tree

    /// The layer this one is in.
    @objc var superlayer: CALayer? { state.superlayer }

    /// The sublayers, back to front; nil when there are none.
    @objc var sublayers: [CALayer]? {
        get { state.sublayers.isEmpty ? nil : state.sublayers }
        set {
            let incoming = newValue ?? []
            perform("sublayers") {
                for layer in state.sublayers where !incoming.contains(where: { $0 === layer }) { layer.state.superlayer = nil }
                state.sublayers = []
                for layer in incoming {
                    layer.removeFromSuperlayerQuietly()
                    layer.state.superlayer = self
                    state.sublayers.append(layer)
                }
                state.needsLayout = true
            }
            for layer in incoming { layer.joinedTree() }
        }
    }

    /// Takes the layer out of its superlayer.
    @objc func removeFromSuperlayer() {
        guard let parent = state.superlayer else { return }
        runOrderAction("onOrderOut")
        parent.perform("sublayers") {
            if parent.state.mask === self {
                parent.state.mask = nil
            } else {
                parent.state.sublayers.removeAll { $0 === self }
            }
            state.superlayer = nil
            parent.state.needsLayout = true
        }
    }

    /// Runs the action for a layer entering or leaving a tree, if there is one and actions are on.
    @nonobjc private final func runOrderAction(_ key: String) {
        guard !CATransaction.disableActions(), let action = action(forKey: key) else { return }
        action.run(forKey: key, object: self, arguments: nil)
    }

    /// Notes that the layer, with what is under it, has joined a tree, and runs the action for it.
    @nonobjc private final func joinedTree() {
        LayerCommits.attach(self)
        runOrderAction("onOrderIn")
    }

    /// Marks the layer and what is under it as committed.
    @nonobjc final func markCommitted() {
        state.committed = true
        for layer in state.sublayers { layer.markCommitted() }
        state.mask?.markCommitted()
    }

    /// Whether the layer has been committed: it joined a tree and a transaction has ended since.
    @objc func hasBeenCommitted() -> Bool { state.committed }

    /// Whether contents have their first row at the least y, as where y grows downward.
    ///
    /// QUIRK: that is so for every layer of an iOS or Mac Catalyst program, even before UIKit is loaded, and for none of a
    /// macOS program; each layer from this one up whose geometry is flipped turns it round. Contents, the delegate's
    /// drawing and a text layer's string follow it, gradients and gravity do not. Observed with renderInContext: on macOS
    /// and Mac Catalyst 27.0, pinned by runContentOrientationTests.
    @objc func contentsAreFlipped() -> Bool {
        #if os(iOS) || os(tvOS) || os(visionOS) || os(watchOS)
        var flipped = true
        #else
        var flipped = false
        #endif
        var layer: CALayer? = model()
        while let current = layer {
            if current.state.geometryFlipped { flipped.toggle() }
            layer = current.state.superlayer
        }
        return flipped
    }

    /// Turns the context over within a rectangle when contents are flipped, so that what is drawn for y upward stands upright.
    @nonobjc final func standContentsUpright(in ctx: CGContext, over rect: CGRect) {
        guard contentsAreFlipped() else { return }
        ctx.concatenate(CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: rect.minY + rect.maxY))
    }

    /// Removes the layer from its superlayer without asking for an action.
    @nonobjc fileprivate final func removeFromSuperlayerQuietly() {
        guard let parent = state.superlayer else { return }
        if parent.state.mask === self { parent.state.mask = nil } else { parent.state.sublayers.removeAll { $0 === self } }
        state.superlayer = nil
    }

    /// Puts a layer at an index among the sublayers; the index is clamped, and a layer already here moves.
    @nonobjc private final func insert(_ layer: CALayer, at index: Int) {
        guard layer !== self else { return }
        perform("sublayers") {
            var index = index
            if layer.state.superlayer === self, let current = state.sublayers.firstIndex(where: { $0 === layer }) {
                state.sublayers.remove(at: current)
                if current < index { index -= 1 }
            } else {
                layer.removeFromSuperlayerQuietly()
            }
            state.sublayers.insert(layer, at: min(max(index, 0), state.sublayers.count))
            layer.state.superlayer = self
            state.needsLayout = true
        }
        layer.joinedTree()
    }

    @nonobjc private final func index(of layer: CALayer) -> Int? { state.sublayers.firstIndex { $0 === layer } }

    /// Puts a layer in front of the others.
    @objc(addSublayer:) func addSublayer(_ layer: CALayer) { insert(layer, at: state.sublayers.count) }

    /// Puts a layer at an index.
    @objc(insertSublayer:atIndex:) func insertSublayer(_ layer: CALayer, at idx: UInt32) { insert(layer, at: Int(idx)) }

    /// Puts a layer behind a sibling; at the back if the sibling is not a sublayer.
    @objc(insertSublayer:below:) func insertSublayer(_ layer: CALayer, below sibling: CALayer?) {
        insert(layer, at: sibling.flatMap { index(of: $0) } ?? 0)
    }

    /// Puts a layer in front of a sibling; at the front if the sibling is not a sublayer.
    @objc(insertSublayer:above:) func insertSublayer(_ layer: CALayer, above sibling: CALayer?) {
        insert(layer, at: sibling.flatMap { index(of: $0) }.map { $0 + 1 } ?? state.sublayers.count)
    }

    /// Puts a layer where a sublayer was and removes that one; raises if it is not a sublayer.
    @objc(replaceSublayer:with:) func replaceSublayer(_ oldLayer: CALayer, with newLayer: CALayer) {
        guard let position = index(of: oldLayer) else {
            NSException(name: NSExceptionName("CALayerInvalid"),
                        reason: "replaced layer \(oldLayer) is not a sublayer of \(self)", userInfo: nil).raise()
            return
        }
        guard newLayer !== oldLayer else { return }
        perform("sublayers") {
            oldLayer.state.superlayer = nil
            state.sublayers.remove(at: position)
            newLayer.removeFromSuperlayerQuietly()
            state.sublayers.insert(newLayer, at: min(position, state.sublayers.count))
            newLayer.state.superlayer = self
            state.needsLayout = true
        }
    }

    // MARK: Coordinates

    /// The matrix applied to sublayers, about this layer's anchor point.
    @nonobjc private final var sublayerMatrix: CGAffineTransform {
        guard !isIdentity(state.sublayerTransform) else { return .identity }
        let b = state.bounds
        let center = CGPoint(x: b.minX + state.anchorPoint.x * b.width, y: b.minY + state.anchorPoint.y * b.height)
        return CGAffineTransform(translationX: -center.x, y: -center.y)
            .concatenating(planar(state.sublayerTransform))
            .concatenating(CGAffineTransform(translationX: center.x, y: center.y))
    }

    /// From this layer's coordinates to its superlayer's space before that layer's sublayer transform.
    @nonobjc final var ownMatrix: CGAffineTransform {
        let b = state.bounds
        let anchor = CGPoint(x: b.minX + state.anchorPoint.x * b.width, y: b.minY + state.anchorPoint.y * b.height)
        var m = CGAffineTransform(translationX: -anchor.x, y: -anchor.y)
            .concatenating(planar(state.transform))
            .concatenating(CGAffineTransform(translationX: state.position.x, y: state.position.y))
        if state.flipsHorizontalAxis {
            m = CGAffineTransform(a: -1, b: 0, c: 0, d: 1, tx: b.minX + b.maxX, ty: 0).concatenating(m)
        }
        if state.geometryFlipped {
            m = CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: b.minY + b.maxY).concatenating(m)
        }
        return m
    }

    /// From this layer's coordinates to the superlayer's.
    @nonobjc private final var matrixToSuperlayer: CGAffineTransform {
        guard let parent = state.superlayer else { return ownMatrix }
        return ownMatrix.concatenating(parent.sublayerMatrix)
    }

    /// From this layer's coordinates to the space above its topmost ancestor, which has its own transform too.
    @nonobjc private final var matrixToRoot: CGAffineTransform {
        var m = CGAffineTransform.identity
        var layer: CALayer? = self
        while let current = layer {
            m = m.concatenating(current.matrixToSuperlayer)
            layer = current.state.superlayer
        }
        return m
    }

    /// A point in this layer, in another's coordinates; nil is the space above the tree.
    @objc(convertPoint:toLayer:) func convert(_ p: CGPoint, to l: CALayer?) -> CGPoint {
        let inRoot = p.applying(matrixToRoot)
        guard let l else { return inRoot }
        return inRoot.applying(l.matrixToRoot.inverted())
    }

    /// A point in another layer's coordinates, in this one's.
    @objc(convertPoint:fromLayer:) func convert(_ p: CGPoint, from l: CALayer?) -> CGPoint {
        let inRoot = l.map { p.applying($0.matrixToRoot) } ?? p
        return inRoot.applying(matrixToRoot.inverted())
    }

    /// A rectangle in this layer, in another's coordinates.
    @objc(convertRect:toLayer:) func convert(_ r: CGRect, to l: CALayer?) -> CGRect {
        r.applying(l.map { matrixToRoot.concatenating($0.matrixToRoot.inverted()) } ?? matrixToRoot)
    }

    /// A rectangle in another layer's coordinates, in this one's.
    @objc(convertRect:fromLayer:) func convert(_ r: CGRect, from l: CALayer?) -> CGRect {
        r.applying((l?.matrixToRoot ?? .identity).concatenating(matrixToRoot.inverted()))
    }

    // MARK: Time

    /// The layers from the root down to this one.
    @nonobjc private final var ancestry: [CALayer] {
        var chain = [self]
        while let parent = chain[chain.count - 1].state.superlayer { chain.append(parent) }
        return chain.reversed()
    }

    /// A time of the root's time in this layer's: each layer starts its
    /// local time at its begin time, runs it at its speed, and adds its offset.
    @nonobjc private final func localTime(ofRoot time: CFTimeInterval) -> CFTimeInterval {
        ancestry.reduce(time) { ($0 - $1.state.beginTime) * Double($1.state.speed) + $1.state.timeOffset }
    }

    /// The reverse; a layer at speed 0 has no one answer and gives its begin time.
    @nonobjc private final func rootTime(ofLocal time: CFTimeInterval) -> CFTimeInterval {
        ancestry.reversed().reduce(time) { time, layer in
            let speed = Double(layer.state.speed)
            return speed == 0 ? layer.state.beginTime : (time - layer.state.timeOffset) / speed + layer.state.beginTime
        }
    }

    /// A time in this layer's time, in another's.
    @objc(convertTime:toLayer:) func convertTime(_ t: CFTimeInterval, to l: CALayer?) -> CFTimeInterval {
        let root = rootTime(ofLocal: t)
        return l.map { $0.localTime(ofRoot: root) } ?? root
    }

    /// A time in another layer's time, in this one's.
    @objc(convertTime:fromLayer:) func convertTime(_ t: CFTimeInterval, from l: CALayer?) -> CFTimeInterval {
        localTime(ofRoot: l.map { $0.rootTime(ofLocal: t) } ?? t)
    }

    // MARK: Hit testing

    /// Whether a point in the layer's coordinates is inside its bounds.
    @objc(containsPoint:) func contains(_ p: CGPoint) -> Bool { state.bounds.contains(p) }

    /// The hit, given a point in the space where this layer's own matrix applies.
    @nonobjc private final func hit(_ point: CGPoint) -> CALayer? {
        guard !state.hidden, state.opacity > 0 else { return nil }
        let own = ownMatrix
        guard abs(own.a * own.d - own.b * own.c) > 1e-12 else { return nil }
        let local = point.applying(own.inverted())
        if state.masksToBounds, !state.bounds.contains(local) { return nil }
        let inner = sublayerMatrix
        if abs(inner.a * inner.d - inner.b * inner.c) > 1e-12 {
            let childPoint = local.applying(inner.inverted())
            // Front to back: higher zPosition first, later sublayers before earlier ones.
            let order = state.sublayers.enumerated().sorted {
                ($0.element.state.zPosition, $0.offset) > ($1.element.state.zPosition, $1.offset)
            }
            for (_, child) in order {
                if let found = child.hit(childPoint) { return found }
            }
        }
        return state.bounds.contains(local) ? self : nil
    }

    /// The frontmost visible layer under a point given in the superlayer's coordinates.
    @objc(hitTest:) func hitTest(_ p: CGPoint) -> CALayer? {
        var point = p
        if let parent = state.superlayer {
            let inner = parent.sublayerMatrix
            guard abs(inner.a * inner.d - inner.b * inner.c) > 1e-12 else { return nil }
            point = p.applying(inner.inverted())
        }
        return hit(point)
    }

    // MARK: Timing

    /// When local time starts, in the superlayer's time.
    @objc var beginTime: CFTimeInterval {
        get { state.beginTime }
        set { assign("beginTime", \.beginTime, newValue) }
    }

    /// The length of one pass.
    @objc var duration: CFTimeInterval {
        get { state.duration }
        set { assign("duration", \.duration, newValue) }
    }

    /// The rate of local time against the superlayer's.
    @objc var speed: Float {
        get { state.speed }
        set { assign("speed", \.speed, newValue) }
    }

    /// An offset added to local time.
    @objc var timeOffset: CFTimeInterval {
        get { state.timeOffset }
        set { assign("timeOffset", \.timeOffset, newValue) }
    }

    /// How many times the time repeats.
    @objc var repeatCount: Float {
        get { state.repeatCount }
        set { assign("repeatCount", \.repeatCount, newValue) }
    }

    /// How long the time repeats.
    @objc var repeatDuration: CFTimeInterval {
        get { state.repeatDuration }
        set { assign("repeatDuration", \.repeatDuration, newValue) }
    }

    /// Whether each pass is followed by one backward.
    @objc var autoreverses: Bool {
        get { state.autoreverses }
        set { assign("autoreverses", \.autoreverses, newValue) }
    }

    /// What the layer's time shows before it begins and after it ends.
    @objc var fillMode: CAMediaTimingFillMode {
        get { CAMediaTimingFillMode(rawValue: state.fillMode) }
        set { assign("fillMode", \.fillMode, newValue.rawValue) }
    }

    // MARK: Animations

    /// Runs a copy of an animation on the layer, under a key; one already
    /// under that key is replaced. An animation with no begin time starts
    /// now, in the layer's time. Without a key the animation runs but is not listed.
    @objc(addAnimation:forKey:) func add(_ animation: CAAnimation, forKey key: String?) {
        let added = animation.copy() as! CAAnimation
        if added.state.timing.beginTime == 0 { added.state.timing.beginTime = currentLocalTime() }
        added.state.transactionHold = Transactions.hold()
        let name: String
        if let key {
            name = key
        } else {
            state.unnamedAnimations += 1
            name = "\u{0}unnamed.\(state.unnamedAnimations)"
        }
        let replaced = state.animations.filter { $0.key == name }.map(\.animation)
        state.animations.removeAll { $0.key == name }
        state.animations.append((name, added))
        for animation in replaced { retire(animation) }
        AnimationClock.track(self, now: { CACurrentMediaTime() },
                             hasAnimations: { [unowned self] in hasAnimations },
                             run: { [unowned self] in runAnimationEventsNow() })
    }

    /// The animation running under a key; nil if none.
    @objc(animationForKey:) func animation(forKey key: String) -> CAAnimation? {
        state.animations.first { $0.key == key }?.animation
    }

    /// Stops the animation under a key.
    @objc(removeAnimationForKey:) func removeAnimation(forKey key: String) {
        let removed = state.animations.filter { $0.key == key }.map(\.animation)
        state.animations.removeAll { $0.key == key }
        for animation in removed { retire(animation) }
    }

    /// Stops every animation.
    @objc func removeAllAnimations() {
        let removed = state.animations.map(\.animation)
        state.animations = []
        for animation in removed { retire(animation) }
    }

    /// Whether the layer has animations to keep time for.
    @nonobjc final var hasAnimations: Bool { !state.animations.isEmpty }

    /// An animation taken off the layer before its end: its delegate is told if it had begun, and it lets go of its transaction.
    @nonobjc private final func retire(_ animation: CAAnimation) {
        stopped(animation, finished: false)
        releaseHold(animation)
    }

    /// Lets go of the transaction an animation was holding, once.
    @nonobjc private final func releaseHold(_ animation: CAAnimation) {
        guard let hold = animation.state.transactionHold else { return }
        animation.state.transactionHold = nil
        Transactions.release(hold)
    }

    /// Tells the delegate of an animation that it stopped, if it had begun and has not been told.
    @nonobjc private final func stopped(_ animation: CAAnimation, finished: Bool) {
        guard animation.state.started, !animation.state.stopped else { return }
        animation.state.stopped = true
        animation.delegate?.animationDidStop?(animation, finished: finished)
    }

    /// Does what the animations' times call for at a time of the layer's own:
    /// tells the delegates of those that have begun or ended, and removes
    /// those that ended and are set to be removed. Returns the time, on the
    /// media clock, of the next such event; nil if there is none to wait for.
    @nonobjc final func runAnimationEvents(at time: CFTimeInterval) -> CFTimeInterval? {
        var next: CFTimeInterval?
        for entry in state.animations {
            // A delegate may add or remove animations: check this one is still running.
            guard state.animations.contains(where: { $0.animation === entry.animation }) else { continue }
            let animation = entry.animation
            let timing = animation.state.timing
            if !animation.state.started, time >= timing.beginTime {
                animation.state.started = true
                animation.delegate?.animationDidStart?(animation)
            }
            let end = animation._compatEndTime()
            if animation.state.started, !animation.state.stopped, end.isFinite, time >= end {
                animation.state.stopped = true
                animation.delegate?.animationDidStop?(animation, finished: true)
                releaseHold(animation)
                if animation.state.removedOnCompletion {
                    state.animations.removeAll { $0.animation === animation }
                }
                continue
            }
            let due = animation.state.started ? (animation.state.stopped || !end.isFinite ? nil : end) : timing.beginTime
            if let due, let media = mediaTime(ofLocal: due), next.map({ media < $0 }) ?? true { next = media }
        }
        return next
    }

    /// The time on the media clock of a time of the layer's own; nil when the layer's time is stopped.
    @nonobjc private final func mediaTime(ofLocal time: CFTimeInterval) -> CFTimeInterval? {
        ancestry.contains { $0.state.speed == 0 } ? nil : rootTime(ofLocal: time)
    }

    /// Runs the animation events as they stand at a time of the layer's own, for a program
    /// that wants a chosen instant.
    @objc(_compatRunAnimationEventsAtTime:) func _compatRunAnimationEvents(atTime time: CFTimeInterval) {
        _ = runAnimationEvents(at: time)
    }

    /// Runs the animation events as they stand now.
    @nonobjc final func runAnimationEventsNow() -> CFTimeInterval? {
        runAnimationEvents(at: currentLocalTime())
    }

    /// The keys the animations were added with, in the order added; nil when there are none.
    @objc func animationKeys() -> [String]? {
        let keys = state.animations.map(\.key).filter { !$0.hasPrefix("\u{0}") }
        return keys.isEmpty ? nil : keys
    }

    /// The layer's own time now.
    @nonobjc private final func currentLocalTime() -> CFTimeInterval {
        convertTime(CACurrentMediaTime(), from: nil)
    }

    /// The key paths an animation, or the animations of a group, change.
    @nonobjc private final func keyPaths(of animation: CAAnimation) -> [String] {
        keyPaths(of: animation.state)
    }

    @nonobjc private final func keyPaths(of state: AnimationState) -> [String] {
        if state.kind == .group { return (state.childStates ?? []).flatMap { keyPaths(of: $0) } }
        return state.keyPath.map { [$0] } ?? []
    }

    @nonobjc final func addModifier(_ modifier: PresentationModifierState) {
        guard !state.modifiers.contains(where: { $0 === modifier }) else { return }
        modifier.prepare()
        state.modifiers.append(modifier)
    }

    @nonobjc final func removeModifier(_ modifier: PresentationModifierState) {
        state.modifiers.removeAll { $0 === modifier }
    }

    /// Lets the presentation modifiers' shown values replace the presented values, or add to them.
    @nonobjc private final func applyModifiers(models: inout [String: Any], results: inout [String: Any]) {
        for modifier in state.modifiers {
            guard let shown = modifier.shown, !CALayer.colorKeys.contains(modifier.keyPath),
                  let value = AnimatedValue(shown) else { continue }
            var result = value
            if modifier.additive {
                if models[modifier.keyPath] == nil { models[modifier.keyPath] = self.value(forKeyPath: modifier.keyPath) }
                let base = AnimatedValue(results[modifier.keyPath] ?? models[modifier.keyPath])
                if let base { result = AnimatedValue.add(base, value) }
            }
            results[modifier.keyPath] = result.object
        }
    }

    /// Gives a presentation layer the values the animations make at a time of this layer's.
    @nonobjc private final func applyAnimations(to presented: CALayer, at time: CFTimeInterval) {
        var models: [String: Any] = [:]
        var results: [String: Any] = [:]
        for (_, animation) in state.animations {
            for path in keyPaths(of: animation) where models[path] == nil {
                models[path] = CALayer.colorKeys.contains(path) ? color(forKey: path) : value(forKeyPath: path)
            }
            AnimationEvaluator.collect(animation.state, at: time, models: models, into: &results)
        }
        applyModifiers(models: &models, results: &results)
        guard !results.isEmpty else { return }
        // The presented values are not changes: nothing asks for an action.
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        for (path, value) in results {
            if CALayer.colorKeys.contains(path) {
                if CFGetTypeID(value as CFTypeRef) == CGColor.typeID { presented.setColor(value as! CGColor, forKey: path) }
            } else {
                presented.setValue(value, forKeyPath: path)
            }
        }
        CATransaction.commit()
    }

    /// Stops the animations that have ended by a time of the layer's own and are set to be
    /// removed when they do, and returns how many it stopped.
    @objc(_compatRemoveFinishedAnimationsAtTime:) @discardableResult
    func _compatRemoveFinishedAnimations(atTime time: CFTimeInterval) -> Int {
        let ended = state.animations.filter { $0.animation.state.removedOnCompletion && time >= $0.animation._compatEndTime() }
        state.animations.removeAll { entry in ended.contains { $0.animation === entry.animation } }
        for entry in ended { releaseHold(entry.animation) }
        return ended.count
    }

    // MARK: Layout

    /// Marks the layer as needing layout.
    @objc func setNeedsLayout() { state.needsLayout = true }

    /// Whether the layer needs layout; a new layer does.
    @objc func needsLayout() -> Bool { state.needsLayout }

    /// Lays out the layer if marked, then its sublayers and mask.
    @objc func layoutIfNeeded() {
        if state.needsLayout {
            state.needsLayout = false
            layoutSublayers()
        }
        for layer in state.sublayers { layer.layoutIfNeeded() }
        state.mask?.layoutIfNeeded()
    }

    /// Asks the delegate to lay out the sublayers; the layout manager if the delegate does not.
    @objc func layoutSublayers() {
        if let delegate = state.delegate, (delegate as AnyObject).responds(to: #selector(CALayerDelegate.layoutSublayers(of:))) {
            delegate.layoutSublayers?(of: self)
        } else if let manager = state.layoutManager, (manager as AnyObject).responds(to: #selector(CALayoutManager.layoutSublayers(of:))) {
            manager.layoutSublayers?(of: self)
        }
    }

    /// The layout manager's preferred size, or the bounds' size.
    @objc func preferredFrameSize() -> CGSize {
        if let manager = state.layoutManager, (manager as AnyObject).responds(to: #selector(CALayoutManager.preferredSize(of:))),
           let size = manager.preferredSize?(of: self) {
            return size
        }
        return state.bounds.size
    }

    /// The object that lays out the sublayers when the delegate does not.
    @objc var layoutManager: CALayoutManager? {
        get { state.layoutManager }
        set { state.layoutManager = newValue }
    }

    // MARK: Display

    /// Marks the contents out of date.
    @objc func setNeedsDisplay() { state.needsDisplay = true }

    /// Marks part of the contents out of date; the whole layer is marked.
    @objc(setNeedsDisplayInRect:) func setNeedsDisplay(_ r: CGRect) { state.needsDisplay = true }

    /// Whether the contents are out of date.
    @objc func needsDisplay() -> Bool { state.needsDisplay }

    /// Displays the layer if it is marked.
    @objc func displayIfNeeded() {
        if state.needsDisplay { display() }
    }

    /// Whether this layer's class draws its own contents.
    @nonobjc private final var subclassDraws: Bool {
        class_getMethodImplementation(type(of: self), drawSelector) != class_getMethodImplementation(CALayer.self, drawSelector)
    }

    /// Makes the contents: the delegate's displayLayer:, or an image drawn through drawInContext:.
    @objc func display() {
        state.needsDisplay = false
        let delegate = state.delegate
        let delegateObject = delegate as AnyObject?
        if let delegate, delegateObject?.responds(to: #selector(CALayerDelegate.display(_:))) == true {
            delegate.display?(self)
            return
        }
        let delegateDraws = delegateObject?.responds(to: #selector(CALayerDelegate.draw(_:in:))) == true
        guard delegateDraws || subclassDraws else { return }
        let size = state.bounds.size
        let scale = max(state.contentsScale, 1)
        let width = Int((size.width * scale).rounded(.up)), height = Int((size.height * scale).rounded(.up))
        guard width > 0, height > 0, let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: space,
                                      bitmapInfo: (state.opaque ? CGImageAlphaInfo.noneSkipFirst : .premultipliedFirst).rawValue) else {
            perform("contents") { state.contents = nil }
            return
        }
        // What an opaque layer does not draw is black.
        if state.opaque {
            context.setFillColor(CGColor(gray: 0, alpha: 1))
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        }
        context.scaleBy(x: scale, y: scale)
        context.translateBy(x: -state.bounds.minX, y: -state.bounds.minY)
        standContentsUpright(in: context, over: state.bounds)
        delegate?.layerWillDraw?(self)
        draw(in: context)
        let image = context.makeImage()
        perform("contents") { state.contents = image }
    }

    /// Draws what a subclass keeps, for rendering; layers draw nothing here.
    @objc(_compatDrawOwnContentsInContext:) func _compatDrawOwnContents(in ctx: CGContext) {}

    /// Draws the layer and its sublayers into the context; see the header.
    @objc(renderInContext:) func render(in ctx: CGContext) {
        let moment = CALayerMoment.now(), shown = moment.shown(self)
        let base = ctx.ctm
        let scene = CABackdropScene.begin(root: self, context: ctx) { again, scene in
            shown.renderTree(in: again, original: self, base: again.ctm, moment: moment, scene: scene)
        }
        shown.renderTree(in: ctx, original: self, base: base, moment: moment, scene: scene)
    }

    /// Draws this layer's values, then its sublayers placed by their transforms, with its opacity, shadow and mask on the whole.
    /// `moment` has what the layers in it show, and `instance` says which copy of a replicator's sublayer this is.
    /// `scene` is asked for what is behind layers that show it, and says when a pass made for one is over.
    @nonobjc final func renderTree(in ctx: CGContext, original: CALayer, base: CGAffineTransform, moment: CALayerMoment,
                                   instance: Int = 0, scene: CABackdropScene? = nil) {
        guard !state.hidden, state.opacity > 0, scene?.enter(original, instance: instance) != false else { return }
        defer { scene?.leave() }
        ctx.saveGState()
        defer { ctx.restoreGState() }
        let outline = _compatOutline(in: state.bounds, inset: 0)
        composite(in: ctx, base: base, outline: outline, model: original, moment: moment, asWhole: scene?.leadsToEnd != true) {
            let filtered = scene?.draw(self, model: original, in: ctx) { inner in
                renderOwnTree(in: inner, original: original, base: base, outline: outline, moment: moment, scene: scene)
            }
            if filtered != true { renderOwnTree(in: ctx, original: original, base: base, outline: outline, moment: moment, scene: scene) }
        }
    }

    /// Draws the layer's background, contents, sublayers and border.
    @nonobjc private final func renderOwnTree(in ctx: CGContext, original: CALayer, base: CGAffineTransform,
                                              outline: CGPath, moment: CALayerMoment, scene: CABackdropScene?) {
        let bounds = state.bounds
        let showsBackdrop = (self as? CABackdropLayer).flatMap { scene?.drawBackdrop(of: $0, model: original, outline: outline, in: ctx) } == true
        if !showsBackdrop, let color = state.backgroundColor {
            ctx.setFillColor(color)
            ctx.addPath(outline)
            ctx.fillPath()
        }
        // Contents and sublayers are clipped to the corners when the layer masks to its bounds.
        ctx.saveGState()
        if state.masksToBounds { ctx.addPath(outline); ctx.clip() }
        // A layer that waits for its contents makes them now and keeps them; one that was never marked shows none, whoever could draw.
        let waited = original.state.needsDisplay
        if waited { original.display() }
        if let image = (waited ? original : self).state.contents.flatMap({ $0 as CFTypeRef }).flatMap({ CFGetTypeID($0) == CGImage.typeID ? ($0 as! CGImage) : nil }) {
            renderContents(image, in: ctx)
        }
        _compatDrawOwnContents(in: ctx)
        let children = original.state.sublayers.enumerated()
            .sorted { ($0.element.state.zPosition, $0.offset) < ($1.element.state.zPosition, $1.offset) }
        // A replicator draws its sublayers once for each instance, each carried
        // one more instance transform (about the layer's anchor) from the last.
        var step = CGAffineTransform.identity
        var copies = 1
        if let replicator = self as? CAReplicatorLayer {
            copies = max(replicator.instanceCount, 0)
            let anchor = CGPoint(x: bounds.minX + state.anchorPoint.x * bounds.width, y: bounds.minY + state.anchorPoint.y * bounds.height)
            step = CGAffineTransform(translationX: -anchor.x, y: -anchor.y)
                .concatenating(planar(replicator.instanceTransform))
                .concatenating(CGAffineTransform(translationX: anchor.x, y: anchor.y))
        }
        var instance = CGAffineTransform.identity
        for copy in 0..<copies {
            for (_, child) in children where scene?.hasEnded != true {
                ctx.saveGState()
                let shown = moment.shown(child)
                if shown.state.transform.isPlanar {
                    ctx.concatenate(child.ownMatrix.concatenating(sublayerMatrix).concatenating(instance))
                    shown.renderTree(in: ctx, original: child, base: base, moment: moment, instance: copy, scene: scene)
                } else {
                    ctx.concatenate(sublayerMatrix.concatenating(instance))
                    shown.renderProjected(original: child, in: ctx, moment: moment)
                }
                ctx.restoreGState()
            }
            instance = instance.concatenating(step)
        }
        ctx.restoreGState()

        if scene?.hasEnded != true { _compatDrawBorder(in: ctx) }
    }

    /// Draws a layer whose transform reaches into depth: the layer and its sublayers are drawn flat into an image, which is then laid onto where the transform puts the layer's rectangle, in small pieces each moved by the affine map through its projected corners, so that perspective shows. The result is in the superlayer's coordinates, and the layer is left out when it is turned away and not double sided, or when part of it is behind the eye.
    @nonobjc private final func renderProjected(original: CALayer, in ctx: CGContext, moment: CALayerMoment) {
        let b = state.bounds
        guard !state.hidden, state.opacity > 0, b.width > 0, b.height > 0 else { return }
        let anchor = CGPoint(x: b.minX + state.anchorPoint.x * b.width, y: b.minY + state.anchorPoint.y * b.height)
        var m = CATransform3DMakeTranslation(-anchor.x, -anchor.y, -state.anchorPointZ)
        m = CATransform3DConcat(m, state.transform)
        m = CATransform3DConcat(m, CATransform3DMakeTranslation(state.position.x, state.position.y, state.zPosition))
        // The rectangle lies in the plane z = 0 of the layer, so a point's w and its place need only its x and y.
        func project(_ x: CGFloat, _ y: CGFloat) -> CGPoint? {
            let w = x * m.m14 + y * m.m24 + m.m44
            guard w > 1e-6 else { return nil }
            return CGPoint(x: (x * m.m11 + y * m.m21 + m.m41) / w, y: (x * m.m12 + y * m.m22 + m.m42) / w)
        }
        let pieces = 16
        var grid: [[CGPoint]] = []
        for j in 0...pieces {
            var row: [CGPoint] = []
            for i in 0...pieces {
                guard let p = project(b.minX + b.width * CGFloat(i) / CGFloat(pieces), b.minY + b.height * CGFloat(j) / CGFloat(pieces)) else { return }
                row.append(p)
            }
            grid.append(row)
        }
        // Turned away: the corners run the other way round than the flat rectangle's.
        let c = [grid[0][0], grid[0][pieces], grid[pieces][pieces], grid[pieces][0]]
        var area: CGFloat = 0
        for k in 0..<4 { area += c[k].x * c[(k + 1) % 4].y - c[(k + 1) % 4].x * c[k].y }
        if area < 0 && !state.doubleSided { return }

        let scale = max(min(state.contentsScale, 4), 1)
        let width = Int((b.width * scale).rounded(.up)), height = Int((b.height * scale).rounded(.up))
        guard width > 0, height > 0, width <= 4096, height <= 4096, let space = CGColorSpace(name: CGColorSpace.sRGB),
              let flat = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: space,
                                   bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return }
        flat.scaleBy(x: scale, y: scale)
        flat.translateBy(x: -b.minX, y: -b.minY)
        renderTree(in: flat, original: original, base: flat.ctm, moment: moment)
        guard let image = flat.makeImage() else { return }
        for j in 0..<pieces {
            for i in 0..<pieces {
                let x0 = b.minX + b.width * CGFloat(i) / CGFloat(pieces), x1 = b.minX + b.width * CGFloat(i + 1) / CGFloat(pieces)
                let y0 = b.minY + b.height * CGFloat(j) / CGFloat(pieces), y1 = b.minY + b.height * CGFloat(j + 1) / CGFloat(pieces)
                // Image rows start at the top of the layer's rectangle.
                let crop = CGRect(x: (x0 - b.minX) * scale, y: (b.maxY - y1) * scale, width: (x1 - x0) * scale, height: (y1 - y0) * scale).integral
                guard let piece = image.cropping(to: crop) else { continue }
                let p00 = grid[j][i], p10 = grid[j][i + 1], p01 = grid[j + 1][i]
                let a = CGAffineTransform(a: (p10.x - p00.x) / (x1 - x0), b: (p10.y - p00.y) / (x1 - x0),
                                          c: (p01.x - p00.x) / (y1 - y0), d: (p01.y - p00.y) / (y1 - y0), tx: 0, ty: 0)
                // The affine map takes the piece's lower left corner to p00.
                let origin = CGPoint(x: p00.x - (x0 * a.a + y0 * a.c), y: p00.y - (x0 * a.b + y0 * a.d))
                ctx.saveGState()
                ctx.concatenate(CGAffineTransform(a: a.a, b: a.b, c: a.c, d: a.d, tx: origin.x, ty: origin.y))
                ctx.draw(piece, in: CGRect(x: x0, y: y0, width: x1 - x0, height: y1 - y0))
                ctx.restoreGState()
            }
        }
    }

    /// Draws an image into the bounds by the layer's contents rectangle and gravity.
    @nonobjc private final func renderContents(_ image: CGImage, in ctx: CGContext) {
        let bounds = state.bounds
        let unit = state.contentsRect
        // contentsRect is in unit coordinates that grow as the layer's y does over its contents; images start at the top.
        let w = CGFloat(image.width), h = CGFloat(image.height)
        let crop = CGRect(x: unit.minX * w, y: (contentsAreFlipped() ? unit.minY : 1 - unit.maxY) * h, width: unit.width * w, height: unit.height * h).integral
        guard let part = image.cropping(to: crop), bounds.width > 0, bounds.height > 0 else { return }
        let scale = max(state.contentsScale, 1)
        let size = CGSize(width: CGFloat(part.width) / scale, height: CGFloat(part.height) / scale)
        let rect = contentsFrame(imageSize: size, bounds: bounds, gravity: state.contentsGravity.rawValue)
        ctx.saveGState()
        ctx.clip(to: bounds)
        ctx.interpolationQuality = state.minificationFilter.rawValue == "nearest" ? .none : .default
        standContentsUpright(in: ctx, over: rect)
        let center = state.contentsCenter, repeats = state.extra["contentsScaling"] as? String == "repeat"
        if rect.size == size || !repeats && center == CGRect(x: 0, y: 0, width: 1, height: 1) {
            ctx.draw(part, in: rect)
        } else {
            renderSlices(of: part, scale: scale, center: center, repeats: repeats, in: ctx, over: rect)
        }
        ctx.restoreGState()
    }

    /// Draws an image over a rectangle with its edges as large as they are, and only the middle stretched or repeated.
    /// QUIRK: the key `contentsScaling`, which no header names, has the middle repeated when it is `repeat`; observed on macOS 27.0.1
    /// and Mac Catalyst 27.0, where image views set it, pinned by runContentCenterTests.
    @nonobjc private final func renderSlices(of image: CGImage, scale: CGFloat, center: CGRect, repeats: Bool, in ctx: CGContext, over rect: CGRect) {
        let w = Double(image.width), h = Double(image.height)
        let fromBottom = contentsAreFlipped() ? 1 - center.maxY : center.minY
        let columns = ContentSlice.slices(center: (center.minX, center.width), pixels: w, scale: scale, over: (rect.minX, rect.width))
        let rows = ContentSlice.slices(center: (fromBottom, center.height), pixels: h, scale: scale, over: (rect.minY, rect.height))
        for row in rows {
            for column in columns {
                let target = CGRect(x: column.target.start, y: row.target.start, width: column.target.length, height: row.target.length)
                let (sx, sy) = (target.width / column.source.length, target.height / row.source.length)
                ctx.saveGState()
                // Neighbors meet between two pixels, where neither lets the other's edge show through.
                let device = ctx.convertToDeviceSpace(target)
                let edges = (left: device.minX.rounded(), top: device.minY.rounded(), right: device.maxX.rounded(), bottom: device.maxY.rounded())
                ctx.clip(to: ctx.convertToUserSpace(CGRect(x: edges.left, y: edges.top, width: edges.right - edges.left, height: edges.bottom - edges.top)))
                if repeats {
                    repeatPart(of: image, from: CGRect(x: column.source.start, y: row.source.start, width: column.source.length, height: row.source.length),
                               scale: scale, in: ctx, over: target)
                } else {
                    ctx.draw(image, in: CGRect(x: target.minX - column.source.start * sx, y: target.minY - row.source.start * sy, width: w * sx, height: h * sy))
                }
                ctx.restoreGState()
            }
        }
    }

    /// Lays a part of an image (pixels, from the bottom) side by side over a rectangle, from its left and its top as the contents stand.
    @nonobjc private final func repeatPart(of image: CGImage, from source: CGRect, scale: CGFloat, in ctx: CGContext, over target: CGRect) {
        let crop = CGRect(x: source.minX, y: CGFloat(image.height) - source.maxY, width: source.width, height: source.height).integral
        guard let tile = image.cropping(to: crop) else { return }
        let size = CGSize(width: CGFloat(tile.width) / scale, height: CGFloat(tile.height) / scale)
        func count(_ length: CGFloat, _ step: CGFloat) -> Int { Int(min((length / step - 1e-6).rounded(.up), 100_000)) }
        for row in 0..<max(count(target.height, size.height), 1) {
            for column in 0..<max(count(target.width, size.width), 1) {
                ctx.draw(tile, in: CGRect(x: target.minX + CGFloat(column) * size.width, y: target.maxY - CGFloat(row + 1) * size.height, width: size.width, height: size.height))
            }
        }
    }

    /// Draws into the context by asking the delegate; subclasses override this.
    @objc(drawInContext:) func draw(in ctx: CGContext) {
        if let delegate = state.delegate, (delegate as AnyObject).responds(to: #selector(CALayerDelegate.draw(_:in:))) {
            delegate.draw?(self, in: ctx)
        }
    }
}

/// Where an image of a size goes within bounds, by a gravity name.
private func contentsFrame(imageSize size: CGSize, bounds: CGRect, gravity: String) -> CGRect {
    func placed(_ x: CGFloat?, _ y: CGFloat?, _ s: CGSize) -> CGRect {
        // nil centers along the axis; the other values are 0 for the minimum edge and 1 for the maximum.
        CGRect(x: bounds.minX + (bounds.width - s.width) * (x ?? 0.5),
               y: bounds.minY + (bounds.height - s.height) * (y ?? 0.5), width: s.width, height: s.height)
    }
    switch gravity {
    case "center": return placed(nil, nil, size)
    case "top": return placed(nil, 1, size)
    case "bottom": return placed(nil, 0, size)
    case "left": return placed(0, nil, size)
    case "right": return placed(1, nil, size)
    case "topLeft": return placed(0, 1, size)
    case "topRight": return placed(1, 1, size)
    case "bottomLeft": return placed(0, 0, size)
    case "bottomRight": return placed(1, 0, size)
    case "resizeAspect", "resizeAspectFill":
        guard size.width > 0, size.height > 0 else { return bounds }
        let fx = bounds.width / size.width, fy = bounds.height / size.height
        let f = gravity == "resizeAspect" ? min(fx, fy) : max(fx, fy)
        return placed(nil, nil, CGSize(width: size.width * f, height: size.height * f))
    default: return bounds
    }
}

extension CATransform3D {
    /// Whether the transform stays in the plane: nothing moves along z or varies with depth, and there is no perspective.
    fileprivate var isPlanar: Bool {
        m13 == 0 && m14 == 0 && m23 == 0 && m24 == 0 && m31 == 0 && m32 == 0 && m34 == 0 && m43 == 0 && m33 == 1 && m44 == 1
    }
}

@objc(CAConstraintLayoutManager) @implementation
extension CALayer {
    @objc var constraints: [CAConstraint]? {
        get { state.constraints.isEmpty ? nil : state.constraints }
        set { state.constraints = newValue ?? [] }
    }

    @objc func addConstraint(_ c: CAConstraint) { state.constraints.append(c) }
}
