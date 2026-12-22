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
    /// The keyframes and the modes that sample them.
    @nonobjc final var keyframes = KeyframeList<Any>()
    @objc(initWithKeyframeValues:times:) init(keyframeValues values: [Any], times: [NSNumber]) {
        // QUIRK: the system raises NSInvalidArgumentException when the arrays differ in length.
        // Observed by calling the initializer with three values and two times on macOS 27;
        // pinned by the keyframe block of Tests/main.swift.
        if values.count != times.count {
            NSException(name: .invalidArgumentException, reason: "'values' and 'times' arrays must have equal counts", userInfo: nil).raise()
        }
        super.init()
        keyframes = KeyframeList(values: values, times: times.map(\.doubleValue))
        if values.contains(where: { components(of: $0) == nil }) {
            NSLog("SKKeyframeSequence values must be either SKColors or NSNumbers")
        }
    }
    @objc(initWithCapacity:) convenience init(capacity numItems: UInt) { self.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        decode(from: coder)
    }
    @objc(count) func count() -> UInt { UInt(keyframes.count) }
    @objc(addKeyframeValue:time:) func addKeyframeValue(_ value: Any, time: CGFloat) { keyframes.append(value, time: Double(time)) }
    @objc(removeLastKeyframe) func removeLastKeyframe() { keyframes.removeLast() }
    @objc(removeKeyframeAtIndex:) func removeKeyframe(at index: UInt) { keyframes.remove(at: Int(clamping: index)) }
    @objc(setKeyframeValue:forIndex:) func setKeyframeValue(_ value: Any, for index: UInt) { keyframes.setValue(value, at: Int(clamping: index)) }
    @objc(setKeyframeTime:forIndex:) func setKeyframeTime(_ time: CGFloat, for index: UInt) { keyframes.setTime(Double(time), at: Int(clamping: index)) }
    @objc(setKeyframeValue:time:forIndex:) func setKeyframeValue(_ value: Any, time: CGFloat, for index: UInt) {
        setKeyframeValue(value, for: index)
        setKeyframeTime(time, for: index)
    }
    @objc(getKeyframeValueForIndex:) func getKeyframeValue(for index: UInt) -> Any { keyframes.value(at: Int(clamping: index)) ?? NSNull() }
    @objc(getKeyframeTimeForIndex:) func getKeyframeTime(for index: UInt) -> CGFloat { CGFloat(keyframes.time(at: Int(clamping: index))) }
    @objc(sampleAtTime:) func sample(atTime time: CGFloat) -> Any? {
        guard let sampler = sampler(), let sampled = sampler.sample(at: Float(time)) else { return nil }
        if sampled.count == 4, keyframes.value(at: 0) is SKColor {
            return SKColor(red: CGFloat(sampled[0]), green: CGFloat(sampled[1]), blue: CGFloat(sampled[2]), alpha: CGFloat(sampled[3]))
        }
        return NSNumber(value: Double(sampled[0]))
    }
    var interpolationMode: SKInterpolationMode {
        get { SKInterpolationMode(rawValue: keyframes.interpolation.rawValue) ?? .linear }
        set { keyframes.interpolation = KeyframeSampler.Interpolation(rawValue: newValue.rawValue) ?? .linear }
    }
    var repeatMode: SKRepeatMode {
        get { SKRepeatMode(rawValue: keyframes.repeatMode.rawValue) ?? .clamp }
        set { keyframes.repeatMode = KeyframeSampler.Repeat(rawValue: newValue.rawValue) ?? .clamp }
    }
    @objc(init) public required override init() { super.init() }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        guard coder.allowsKeyedCoding else { return }
        coder.encode(Array(keyframes.values.prefix(keyframes.count)) as NSArray, forKey: "_values")
        coder.encode(keyframes.times.prefix(keyframes.count).map { NSNumber(value: $0) } as NSArray, forKey: "_times")
        coder.encode(keyframes.interpolation.rawValue, forKey: "_interpolationMode")
        coder.encode(keyframes.repeatMode.rawValue, forKey: "_repeatMode")
    }
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let result = SKKeyframeSequence()
        result.keyframes = keyframes
        return result
    }
}
