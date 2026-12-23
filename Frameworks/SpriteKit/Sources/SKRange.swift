import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
import SpriteGraph
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKRange {
    @objc(initWithLowerLimit:upperLimit:) init(lowerLimit lower: CGFloat, upperLimit upper: CGFloat) {
        super.init()
        lowerBound = lower
        upperBound = upper
    }
    @objc(rangeWithLowerLimit:) convenience init(lowerLimit lower: CGFloat) { self.init(limits: .lowerOnly(Double(lower))) }
    @objc(rangeWithUpperLimit:) convenience init(upperLimit upper: CGFloat) { self.init(limits: .upperOnly(Double(upper))) }
    @objc(rangeWithConstantValue:) convenience init(constantValue value: CGFloat) { self.init(limits: .constant(Double(value))) }
    @objc(rangeWithValue:variance:) convenience init(value: CGFloat, variance: CGFloat) { self.init(limits: .around(Double(value), variance: Double(variance))) }
    @objc(rangeWithNoLimits) class func withNoLimits() -> Self { self.init() }
    @nonobjc final fileprivate var lowerBound: CGFloat = -CGFloat.greatestFiniteMagnitude
    @nonobjc final fileprivate var upperBound: CGFloat = CGFloat.greatestFiniteMagnitude
    var lowerLimit: CGFloat { get { lowerBound } set { lowerBound = newValue } }
    var upperLimit: CGFloat { get { upperBound } set { upperBound = newValue } }
    @objc(init) public required override init() { super.init() }
    /// Reads the limits SpriteKit writes. A missing limit reads as zero, as SpriteKit's do.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        lowerBound = CGFloat(coder.decodeDouble(forKey: "_lowerLimit"))
        upperBound = CGFloat(coder.decodeDouble(forKey: "_upperLimit"))
    }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    /// Writes the limits as doubles under SpriteKit's keys, the largest finite value standing for no limit.
    ///
    /// QUIRK: SpriteKit writes `_lowerLimit` and `_upperLimit`, and reads zeros for a range from an archive
    /// that has neither (observed on macOS 27.0.1 with NSKeyedArchiver; pinned by the archive checks in
    /// Tests/main.swift).
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(Double(lowerBound), forKey: "_lowerLimit")
        coder.encode(Double(upperBound), forKey: "_upperLimit")
    }
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { SKRange(lowerLimit: lowerBound, upperLimit: upperBound) }
}

extension SKRange {
    @nonobjc fileprivate convenience init(limits: RangeLimits) {
        self.init(lowerLimit: CGFloat(limits.lower), upperLimit: CGFloat(limits.upper))
    }

    /// The range an engine's constraint has.
    @nonobjc convenience init(engine range: ConstraintRange) {
        self.init(lowerLimit: range.lowerLimit == -.infinity ? -.greatestFiniteMagnitude : CGFloat(range.lowerLimit),
                  upperLimit: range.upperLimit == .infinity ? .greatestFiniteMagnitude : CGFloat(range.upperLimit))
    }

    /// The range as the engine's constraints take it.
    @nonobjc final var engineRange: ConstraintRange {
        RangeLimits(lower: Double(lowerBound), upper: Double(upperBound)).engine
    }
}
