import Foundation

/// Which way a device points. No platform has a compass yet, so these come from archives only; one that is made
/// has a negative accuracy, which says it is not valid.
@objc @implementation
extension CLHeading {
    let magneticHeading: CLLocationDirection
    let trueHeading: CLLocationDirection
    let headingAccuracy: CLLocationDirection
    let x: CLHeadingComponentValue
    let y: CLHeadingComponentValue
    let z: CLHeadingComponentValue
    @nonobjc private final let time: Double

    var timestamp: Date { Date(timeIntervalSinceReferenceDate: time) }

    public override init() {
        (magneticHeading, trueHeading, headingAccuracy) = (-1, -1, -1)
        (x, y, z) = (0, 0, 0)
        time = Date().timeIntervalSinceReferenceDate
        super.init()
    }

    /// A heading doesn't change, so it is its own copy.
    @objc(copyWithZone:) public func copy(with zone: NSZone? = nil) -> Any { self }

    public class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:) public func encode(with coder: NSCoder) {
        coder.encode(magneticHeading, forKey: "magneticHeading")
        coder.encode(trueHeading, forKey: "trueHeading")
        coder.encode(headingAccuracy, forKey: "headingAccuracy")
        coder.encode(x, forKey: "x")
        coder.encode(y, forKey: "y")
        coder.encode(z, forKey: "z")
        coder.encode(time, forKey: "timestamp")
    }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        magneticHeading = coder.decodeDouble(forKey: "magneticHeading")
        trueHeading = coder.decodeDouble(forKey: "trueHeading")
        headingAccuracy = coder.decodeDouble(forKey: "headingAccuracy")
        x = coder.decodeDouble(forKey: "x")
        y = coder.decodeDouble(forKey: "y")
        z = coder.decodeDouble(forKey: "z")
        time = coder.decodeDouble(forKey: "timestamp")
        super.init()
    }
}
