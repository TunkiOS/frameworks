import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKRange {
    @objc(initWithLowerLimit:upperLimit:) init(lowerLimit lower: CGFloat, upperLimit upper: CGFloat) { super.init() }
    @objc(rangeWithLowerLimit:) convenience init(lowerLimit lower: CGFloat) { self.init() }
    @objc(rangeWithUpperLimit:) convenience init(upperLimit upper: CGFloat) { self.init() }
    @objc(rangeWithConstantValue:) convenience init(constantValue value: CGFloat) { self.init() }
    @objc(rangeWithValue:variance:) convenience init(value: CGFloat, variance: CGFloat) { self.init() }
    @objc(rangeWithNoLimits) class func withNoLimits() -> Self { self.init() }
    var lowerLimit: CGFloat = 0
    var upperLimit: CGFloat = 0
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { self }
}
