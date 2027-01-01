import Foundation
import ObjectiveC
import QuartzCore
import UIKitPrivate

// Corner radii and corner configurations, over UIKitPrivate's CornerSpecs,
// and the configuration a view keeps.

@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, *)
@objc @implementation
extension __UICornerRadius {
    @nonobjc final var spec: CornerRadiusSpec = .fixed(radius: 0)

    @objc(fixedRadius:) class func fixedRadius(_ radius: CGFloat) -> Self { make(.fixed(radius: Double(radius))) }
    @objc(containerConcentricRadius) class func containerConcentric() -> Self { make(.containerConcentric(minimumRadius: 0)) }
    @objc(containerConcentricRadiusWithMinimum:) class func containerConcentricRadius(withMinimum minimum: CGFloat) -> Self {
        make(.containerConcentric(minimumRadius: Double(minimum)))
    }

    /// A new radius with the same value.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { __UICornerRadius.make(spec) }
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool { (object as? __UICornerRadius)?.spec == spec }
    public override var hash: Int { spec.hashValue }
    public override var description: String { "<UICornerRadius: \(CornerObjects.address(self)); style = \(spec.text)>" }
}

@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, *)
extension __UICornerRadius {
    /// A radius of this class with the value, made through NSObject's
    /// initializer since the class's own is unavailable.
    @nonobjc class func make(_ spec: CornerRadiusSpec) -> Self {
        let radius = (self as NSObject.Type).init() as! Self
        radius.spec = spec
        return radius
    }
}

/// Archives, which the SDK does not declare and the system's class writes and reads (UndeclaredConformances.m).
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, *)
extension __UICornerRadius {
    private enum Key {
        static let kind = "representation"
        static let fixed = "fixedRadius"
        static let minimum = "containerConcentricMinimumRadius"
    }

    @objc class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        let (kind, length) = spec.archived
        coder.encode(kind, forKey: Key.kind)
        coder.encode(length, forKey: kind == CornerRadiusSpec.fixedKind ? Key.fixed : Key.minimum)
    }

    @objc(initWithCoder:) convenience init?(coder: NSCoder) {
        let kind = coder.decodeObject(of: NSString.self, forKey: Key.kind) as String? ?? ""
        let length = coder.decodeDouble(forKey: kind == CornerRadiusSpec.fixedKind ? Key.fixed : Key.minimum)
        guard let kept = CornerRadiusSpec(archivedKind: kind, length: length) else { return nil }
        self.init(archived: kept)
    }

    /// A radius of the value, for the archive's initializer.
    @nonobjc private convenience init(archived kept: CornerRadiusSpec) {
        self.init()
        spec = kept
    }
}

@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, *)
@objc @implementation
extension __UICornerConfiguration {
    @nonobjc final var specs = CornerSpecs.unspecified

    @objc(configurationWithRadius:) class func corners(radius: __UICornerRadius) -> Self { make(.all(radius.spec)) }
    @objc(configurationWithTopLeftRadius:topRightRadius:bottomLeftRadius:bottomRightRadius:)
    class func corners(topLeftRadius: __UICornerRadius?, topRightRadius: __UICornerRadius?, bottomLeftRadius: __UICornerRadius?, bottomRightRadius: __UICornerRadius?) -> Self {
        make(CornerSpecs(topLeft: topLeftRadius?.spec, topRight: topRightRadius?.spec, bottomLeft: bottomLeftRadius?.spec, bottomRight: bottomRightRadius?.spec))
    }
    @objc(capsuleConfiguration) class func capsule() -> Self { make(.capsule(maximumRadius: nil)) }
    @objc(capsuleConfigurationWithMaximumRadius:) class func capsule(maximumRadius: CGFloat) -> Self {
        make(.capsule(maximumRadius: Double(maximumRadius)))
    }
    @objc(configurationWithUniformRadius:) class func uniformCorners(radius: __UICornerRadius) -> Self { make(.uniform(radius.spec)) }
    @objc(configurationWithUniformTopRadius:uniformBottomRadius:)
    class func uniformEdges(topRadius: __UICornerRadius, bottomRadius: __UICornerRadius) -> Self {
        make(.edges(top: topRadius.spec, bottom: bottomRadius.spec))
    }
    @objc(configurationWithUniformLeftRadius:uniformRightRadius:)
    class func uniformEdges(leftRadius: __UICornerRadius, rightRadius: __UICornerRadius) -> Self {
        make(.edges(left: leftRadius.spec, right: rightRadius.spec))
    }
    @objc(configurationWithUniformTopRadius:bottomLeftRadius:bottomRightRadius:)
    class func uniformTopRadius(_ uniformTopRadius: __UICornerRadius, bottomLeftRadius: __UICornerRadius?, bottomRightRadius: __UICornerRadius?) -> Self {
        make(.edge(CornerSpecs.top, uniformTopRadius.spec, bottomLeftRadius?.spec, bottomRightRadius?.spec))
    }
    @objc(configurationWithUniformBottomRadius:topLeftRadius:topRightRadius:)
    class func uniformBottomRadius(_ uniformBottomRadius: __UICornerRadius, topLeftRadius: __UICornerRadius?, topRightRadius: __UICornerRadius?) -> Self {
        make(.edge(CornerSpecs.bottom, uniformBottomRadius.spec, topLeftRadius?.spec, topRightRadius?.spec))
    }
    @objc(configurationWithUniformLeftRadius:topRightRadius:bottomRightRadius:)
    class func uniformLeftRadius(_ uniformLeftRadius: __UICornerRadius, topRightRadius: __UICornerRadius?, bottomRightRadius: __UICornerRadius?) -> Self {
        make(.edge(CornerSpecs.left, uniformLeftRadius.spec, topRightRadius?.spec, bottomRightRadius?.spec))
    }
    @objc(configurationWithUniformRightRadius:topLeftRadius:bottomLeftRadius:)
    class func uniformRightRadius(_ uniformRightRadius: __UICornerRadius, topLeftRadius: __UICornerRadius?, bottomLeftRadius: __UICornerRadius?) -> Self {
        make(.edge(CornerSpecs.right, uniformRightRadius.spec, topLeftRadius?.spec, bottomLeftRadius?.spec))
    }

    /// A new configuration with the same corners.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { __UICornerConfiguration.make(specs) }
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool { (object as? __UICornerConfiguration)?.specs == specs }
    public override var hash: Int { specs.hashValue }
    public override var description: String { "<UICornerConfiguration: \(CornerObjects.address(self)); \(specs.objectFields)>" }
}

@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, *)
extension __UICornerConfiguration {
    /// A configuration of this class with the corners, made through
    /// NSObject's initializer since the class's own is unavailable.
    @nonobjc class func make(_ specs: CornerSpecs) -> Self {
        let configuration = (self as NSObject.Type).init() as! Self
        configuration.specs = specs
        return configuration
    }
}

/// Archives, which the SDK does not declare and the system's class writes and reads (UndeclaredConformances.m).
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, *)
extension __UICornerConfiguration {
    private enum Key {
        static let topLeft = "topLeftRadius", topRight = "topRightRadius"
        static let bottomLeft = "bottomLeftRadius", bottomRight = "bottomRightRadius"
        static let uniform = "uniformCorners"
    }

    @objc class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        for (key, spec) in [(Key.topLeft, specs.topLeft), (Key.topRight, specs.topRight),
                            (Key.bottomLeft, specs.bottomLeft), (Key.bottomRight, specs.bottomRight)] {
            coder.encode(spec.map { __UICornerRadius.make($0) }, forKey: key)
        }
        coder.encode(specs.uniformGroups.map { NSNumber(value: $0) } as NSArray, forKey: Key.uniform)
    }

    /// The corners an archive has.
    ///
    /// QUIRK: an archive read without secure coding raises an exception, while a radius alone is read from one; observed on
    /// Mac Catalyst 27.0, pinned by runValueOddityTests and runClassCreationTests.
    @objc(initWithCoder:) convenience init?(coder: NSCoder) {
        if !coder.requiresSecureCoding {
            NSException(name: NSExceptionName("NSInvalidUnarchiveOperationException"),
                        reason: "A corner configuration can only be read with secure coding: set requiresSecureCoding on the coder.").raise()
        }
        func radius(_ key: String) -> CornerRadiusSpec? { (coder.decodeObject(of: [__UICornerRadius.self], forKey: key) as? __UICornerRadius)?.spec }
        let groups = coder.decodeObject(of: [NSArray.self, NSNumber.self], forKey: Key.uniform) as? [NSNumber]
        self.init()
        specs = CornerSpecs(topLeft: radius(Key.topLeft), topRight: radius(Key.topRight), bottomLeft: radius(Key.bottomLeft),
                            bottomRight: radius(Key.bottomRight), uniformGroups: (groups ?? []).map(\.uintValue))
    }
}

@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, *)
@objc(UICornerConfiguration) @implementation
extension UIView {
    /// The view's corners, every one unspecified until set.
    @objc(cornerConfiguration) var __cornerConfiguration: __UICornerConfiguration {
        get { (objc_getAssociatedObject(self, &CornerObjects.key) as? __UICornerConfiguration)?.copy() as? __UICornerConfiguration ?? .make(.unspecified) }
        set {
            objc_setAssociatedObject(self, &CornerObjects.key, newValue.copy(), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            // QUIRK: setting a configuration makes the layer's corners
            // continuous and leaves its corner radius alone; observed with a
            // probe on Mac Catalyst 27.0, pinned by runViewOverlayTests.
            layer.cornerCurve = .continuous
            record.hasCornerConfiguration = true
            applyCornerConfiguration()
        }
    }
}

extension UIView {
    /// Gives the layer the radii the view's corner configuration has at its size and place: when it is set, and in
    /// each layout after that.
    @nonobjc final func applyCornerConfiguration() {
        guard record.hasCornerConfiguration, #available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, *),
              let specs = (objc_getAssociatedObject(self, &CornerObjects.key) as? __UICornerConfiguration)?.specs else { return }
        // QUIRK: the container is the nearest superview with a configuration of its own; one whose layer has a corner
        // radius is not one. Observed with a probe on Mac Catalyst 27.0, pinned by runEffectDrawingTests.
        var ancestor = superview
        while let here = ancestor, !here.record.hasCornerConfiguration { ancestor = here.superview }
        let container = ancestor.map { container -> CornerSpecs.Container in
            let radii = container.layer.cornerRadii, outer = container.bounds, inner = container.convert(bounds, from: self)
            return CornerSpecs.Container(radii: CornerSpecs.Radii(topLeft: Double(radii.minXMinY.width), topRight: Double(radii.maxXMinY.width),
                                                                  bottomLeft: Double(radii.minXMaxY.width), bottomRight: Double(radii.maxXMaxY.width)),
                                         left: Double(inner.minX - outer.minX), top: Double(inner.minY - outer.minY),
                                         right: Double(outer.maxX - inner.maxX), bottom: Double(outer.maxY - inner.maxY))
        }
        let radii = specs.radii(width: Double(bounds.width), height: Double(bounds.height), in: container)
        func size(_ radius: Double) -> CGSize { CGSize(width: radius, height: radius) }
        layer.cornerRadii = CACornerRadii(minXMaxY: size(radii.bottomLeft), maxXMaxY: size(radii.bottomRight),
                                          maxXMinY: size(radii.topRight), minXMinY: size(radii.topLeft))
    }
}

/// What the corner classes share.
enum CornerObjects {
    nonisolated(unsafe) static var key: UInt8 = 0

    /// The address as the system's descriptions of these classes print it:
    /// sixteen hex digits.
    static func address(_ object: AnyObject) -> String {
        let bits = UInt(bitPattern: Unmanaged.passUnretained(object).toOpaque())
        let digits = String(bits, radix: 16)
        return "0x" + String(repeating: "0", count: max(0, 16 - digits.count)) + digits
    }
}
