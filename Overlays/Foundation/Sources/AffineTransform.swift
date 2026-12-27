// AffineTransform, and its bridge to NSAffineTransform. What the arithmetic gives was observed through the public API on
// macOS 27.0.1 (Tests/AffineTransforms.swift).
//
// macOS alone has them: the SDK declares neither for iOS, and not the structure for Mac Catalyst.

#if os(macOS)

/// A map of the plane that keeps lines straight and parallel. The point (x, y) goes to
/// (x · m11 + y · m21 + tX, x · m12 + y · m22 + tY).
@available(macOS 10.10, iOS 8.0, watchOS 2.0, tvOS 9.0, *)
public struct AffineTransform: ReferenceConvertible, Sendable {
    /// The class with the same purpose in Objective-C.
    public typealias ReferenceType = NSAffineTransform

    /// How much of a point's x its new x has.
    public var m11: CGFloat
    /// How much of a point's x its new y has.
    public var m12: CGFloat
    /// How much of a point's y its new x has.
    public var m21: CGFloat
    /// How much of a point's y its new y has.
    public var m22: CGFloat
    /// What is added to x last.
    public var tX: CGFloat
    /// What is added to y last.
    public var tY: CGFloat

    /// Makes a transform of its six numbers.
    public init(m11: CGFloat, m12: CGFloat, m21: CGFloat, m22: CGFloat, tX: CGFloat, tY: CGFloat) {
        (self.m11, self.m12, self.m21, self.m22) = (m11, m12, m21, m22)
        (self.tX, self.tY) = (tX, tY)
    }

    /// Makes the transform that changes nothing.
    public init() { self.init(scale: 1) }

    /// Makes one that moves points.
    public init(translationByX x: CGFloat, byY y: CGFloat) {
        self.init(m11: 1, m12: 0, m21: 0, m22: 1, tX: x, tY: y)
    }

    /// Makes one that stretches points away from the origin, each way by its own factor.
    public init(scaleByX x: CGFloat, byY y: CGFloat) {
        self.init(m11: x, m12: 0, m21: 0, m22: y, tX: 0, tY: 0)
    }

    /// Makes one that stretches points away from the origin.
    public init(scale factor: CGFloat) { self.init(scaleByX: factor, byY: factor) }

    /// Makes one that turns points about the origin, from the x axis towards the y axis.
    public init(rotationByRadians angle: CGFloat) {
        let across = CGFloat(cos(Double(angle))), up = CGFloat(sin(Double(angle)))
        self.init(m11: across, m12: up, m21: -up, m22: across, tX: 0, tY: 0)
    }

    /// Makes one that turns points about the origin, by an angle in degrees.
    public init(rotationByDegrees angle: CGFloat) { self.init(rotationByRadians: angle * .pi / 180) }

    /// The transform that changes nothing.
    public static let identity = AffineTransform()

    /// Moves points before doing what this did already.
    ///
    /// QUIRK: this and the scaling methods change only the numbers that a finite transform would have changed. An infinity
    /// or a NaN among the others stays where it is, though prepending the same transform spreads it. Observed through the
    /// public API on macOS 27.0.1; see Tests/AffineTransforms.swift.
    public mutating func translate(x: CGFloat, y: CGFloat) {
        let origin = transform(NSPoint(x: x, y: y))
        (tX, tY) = (origin.x, origin.y)
    }

    /// Turns points before doing what this did already, by an angle in degrees.
    public mutating func rotate(byDegrees angle: CGFloat) { prepend(AffineTransform(rotationByDegrees: angle)) }

    /// Turns points before doing what this did already.
    public mutating func rotate(byRadians angle: CGFloat) { prepend(AffineTransform(rotationByRadians: angle)) }

    /// Stretches points before doing what this did already.
    public mutating func scale(_ scale: CGFloat) { self.scale(x: scale, y: scale) }

    /// Stretches points before doing what this did already, each way by its own factor.
    public mutating func scale(x: CGFloat, y: CGFloat) {
        (m11, m12) = (m11 * x, m12 * x)
        (m21, m22) = (m21 * y, m22 * y)
    }

    /// Adds a transform to be done after this one.
    public mutating func append(_ transform: AffineTransform) { self = followed(by: transform) }

    /// Adds a transform to be done before this one.
    public mutating func prepend(_ transform: AffineTransform) { self = transform.followed(by: self) }

    /// Makes this undo what it did. The program stops if nothing can.
    public mutating func invert() {
        guard let opposite = inverted() else { preconditionFailure("The transform can't be undone: points fall together") }
        self = opposite
    }

    /// The transform that undoes this one, or nil if this takes different points to the same one.
    public func inverted() -> AffineTransform? {
        let area = m11 * m22 - m12 * m21
        // QUIRK: what counts as no area is up to 2.22045e-16, whatever the size of the numbers it is made of. Not a number
        // counts as an area. Observed through the public API on macOS 27.0.1; see Tests/AffineTransforms.swift.
        if abs(area) <= 2.22045e-16 { return nil }
        return AffineTransform(m11: m22 / area, m12: -m12 / area, m21: -m21 / area, m22: m11 / area,
                               tX: (m21 * tY - m22 * tX) / area, tY: (m12 * tX - m11 * tY) / area)
    }

    /// Where a point goes.
    public func transform(_ point: NSPoint) -> NSPoint {
        let moved = turned(point.x, point.y)
        return NSPoint(x: moved.x + tX, y: moved.y + tY)
    }

    /// What a size becomes. It has no place, so it isn't moved.
    public func transform(_ size: NSSize) -> NSSize {
        let (width, height) = turned(size.width, size.height)
        return NSSize(width: width, height: height)
    }

    private func turned(_ x: CGFloat, _ y: CGFloat) -> (x: CGFloat, y: CGFloat) {
        (x * m11 + y * m21, x * m12 + y * m22)
    }

    private func followed(by next: AffineTransform) -> AffineTransform {
        let first = next.turned(m11, m12), second = next.turned(m21, m22), origin = next.transform(NSPoint(x: tX, y: tY))
        return AffineTransform(m11: first.x, m12: first.y, m21: second.x, m22: second.y, tX: origin.x, tY: origin.y)
    }

    /// The six numbers with their names.
    public var description: String { "{m11:\(m11), m12:\(m12), m21:\(m21), m22:\(m22), tX:\(tX), tY:\(tY)}" }

    /// The same as the description.
    public var debugDescription: String { description }
}

@available(macOS 10.10, iOS 8.0, watchOS 2.0, tvOS 9.0, *)
extension AffineTransform: Codable {
    /// Reads the six numbers in a row: m11, m12, m21, m22, tX and tY.
    public init(from decoder: any Decoder) throws {
        var row = try decoder.unkeyedContainer()
        func next() throws -> CGFloat { try row.decode(CGFloat.self) }
        self.init(m11: try next(), m12: try next(), m21: try next(), m22: try next(), tX: try next(), tY: try next())
    }

    /// Writes the six numbers in a row.
    public func encode(to encoder: any Encoder) throws {
        var row = encoder.unkeyedContainer()
        try row.encode(contentsOf: [m11, m12, m21, m22, tX, tY])
    }
}

@available(macOS 10.10, iOS 8.0, watchOS 2.0, tvOS 9.0, *)
extension AffineTransform: _ObjectiveCBridgeable {
    /// The class that this becomes in Objective-C.
    public typealias _ObjectiveCType = NSAffineTransform

    private init(_ numbers: NSAffineTransformStruct) {
        self.init(m11: numbers.m11, m12: numbers.m12, m21: numbers.m21, m22: numbers.m22, tX: numbers.tX, tY: numbers.tY)
    }

    /// An object with the same six numbers.
    @_semantics("convertToObjectiveC")
    public func _bridgeToObjectiveC() -> NSAffineTransform {
        let object = NSAffineTransform()
        object.transformStruct = NSAffineTransformStruct(m11: m11, m12: m12, m21: m21, m22: m22, tX: tX, tY: tY)
        return object
    }

    /// Takes an object's numbers.
    public static func _forceBridgeFromObjectiveC(_ source: NSAffineTransform, result: inout AffineTransform?) {
        result = AffineTransform(source.transformStruct)
    }

    /// Takes an object's numbers. Every object has them.
    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSAffineTransform, result: inout AffineTransform?) -> Bool {
        result = AffineTransform(source.transformStruct)
        return true
    }

    /// Takes an object's numbers, or those of the transform that changes nothing.
    @_effects(readonly)
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSAffineTransform?) -> AffineTransform {
        source.map { AffineTransform($0.transformStruct) } ?? .identity
    }
}
#endif
