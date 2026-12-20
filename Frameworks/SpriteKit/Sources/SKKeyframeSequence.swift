import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
import SpriteCore
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif


@objc @implementation
extension SKKeyframeSequence {
    @nonobjc final fileprivate var storedValues: [Any] = []
    @nonobjc final fileprivate var storedTimes: [CGFloat] = []
    @nonobjc final fileprivate var interpolation: Int = 1
    @nonobjc final fileprivate var repetition: Int = 1
    @objc(initWithKeyframeValues:times:) init(keyframeValues values: [Any], times: [NSNumber]) {
        super.init()
        storedValues = values
        storedTimes = times.map { CGFloat($0.doubleValue) }
        if values.contains(where: { components(of: $0) == nil }) {
            NSLog("SKKeyframeSequence values must be either SKColors or NSNumbers")
        }
    }
    @objc(initWithCapacity:) convenience init(capacity numItems: UInt) { self.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }
    @objc(count) func count() -> UInt { UInt(min(storedValues.count, storedTimes.count)) }
    @objc(addKeyframeValue:time:) func addKeyframeValue(_ value: Any, time: CGFloat) {
        storedValues.append(value)
        storedTimes.append(time)
    }
    @objc(removeLastKeyframe) func removeLastKeyframe() {
        guard !storedValues.isEmpty else { return }
        storedValues.removeLast()
        storedTimes.removeLast()
    }
    @objc(removeKeyframeAtIndex:) func removeKeyframe(at index: UInt) {
        guard Int(index) < storedValues.count else { return }
        storedValues.remove(at: Int(index))
        storedTimes.remove(at: Int(index))
    }
    @objc(setKeyframeValue:forIndex:) func setKeyframeValue(_ value: Any, for index: UInt) {
        guard Int(index) < storedValues.count else { return }
        storedValues[Int(index)] = value
    }
    @objc(setKeyframeTime:forIndex:) func setKeyframeTime(_ time: CGFloat, for index: UInt) {
        guard Int(index) < storedTimes.count else { return }
        storedTimes[Int(index)] = time
    }
    @objc(setKeyframeValue:time:forIndex:) func setKeyframeValue(_ value: Any, time: CGFloat, for index: UInt) {
        setKeyframeValue(value, for: index)
        setKeyframeTime(time, for: index)
    }
    @objc(getKeyframeValueForIndex:) func getKeyframeValue(for index: UInt) -> Any { Int(index) < storedValues.count ? storedValues[Int(index)] : NSNull() }
    @objc(getKeyframeTimeForIndex:) func getKeyframeTime(for index: UInt) -> CGFloat { Int(index) < storedTimes.count ? storedTimes[Int(index)] : 0 }
    @objc(sampleAtTime:) func sample(atTime time: CGFloat) -> Any? {
        guard let sampler = sampler(), let sampled = sampler.sample(at: Float(time)) else { return nil }
        if sampled.count == 4, storedValues.first is SKColor {
            return SKColor(red: CGFloat(sampled[0]), green: CGFloat(sampled[1]), blue: CGFloat(sampled[2]), alpha: CGFloat(sampled[3]))
        }
        return NSNumber(value: Double(sampled[0]))
    }
    var interpolationMode: SKInterpolationMode {
        get { SKInterpolationMode(rawValue: interpolation) ?? .linear }
        set { interpolation = newValue.rawValue }
    }
    var repeatMode: SKRepeatMode {
        get { SKRepeatMode(rawValue: repetition) ?? .clamp }
        set { repetition = newValue.rawValue }
    }
    @objc(init) public required override init() { super.init() }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let result = SKKeyframeSequence(keyframeValues: storedValues, times: storedTimes.map { NSNumber(value: Double($0)) })
        result.interpolationMode = interpolationMode
        result.repeatMode = repeatMode
        return result
    }
}

extension SKKeyframeSequence {
    /// The values and times as stored, in the order they were given.
    @nonobjc final func storedKeyframes() -> (values: [Any], times: [CGFloat]) {
        let count = Int(self.count())
        return (Array(storedValues.prefix(count)), Array(storedTimes.prefix(count)))
    }
}
