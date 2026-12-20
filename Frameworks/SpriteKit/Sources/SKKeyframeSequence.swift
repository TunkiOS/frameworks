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
extension SKKeyframeSequence {
    @objc(initWithKeyframeValues:times:) init(keyframeValues values: [Any], times: [NSNumber]) { super.init() }
    @objc(initWithCapacity:) convenience init(capacity numItems: UInt) { self.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }
    @objc(count) func count() -> UInt { 0 }
    @objc(addKeyframeValue:time:) func addKeyframeValue(_ value: Any, time: CGFloat) {}
    @objc(removeLastKeyframe) func removeLastKeyframe() {}
    @objc(removeKeyframeAtIndex:) func removeKeyframe(at index: UInt) {}
    @objc(setKeyframeValue:forIndex:) func setKeyframeValue(_ value: Any, for index: UInt) {}
    @objc(setKeyframeTime:forIndex:) func setKeyframeTime(_ time: CGFloat, for index: UInt) {}
    @objc(setKeyframeValue:time:forIndex:) func setKeyframeValue(_ value: Any, time: CGFloat, for index: UInt) {}
    @objc(getKeyframeValueForIndex:) func getKeyframeValue(for index: UInt) -> Any { NSNull() }
    @objc(getKeyframeTimeForIndex:) func getKeyframeTime(for index: UInt) -> CGFloat { 0 }
    @objc(sampleAtTime:) func sample(atTime time: CGFloat) -> Any? { nil }
    var interpolationMode: SKInterpolationMode = SKInterpolationMode(rawValue: 0)!
    var repeatMode: SKRepeatMode = SKRepeatMode(rawValue: 0)!
    @objc(init) public required override init() { super.init() }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { self }
}
