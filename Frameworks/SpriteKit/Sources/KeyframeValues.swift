import Foundation
import CoreGraphics
import SpriteCore
import SpriteKitPrivate
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

// How keyframe values become float components, and how a sequence is read from an archive.

extension SKKeyframeSequence {
    /// The components of a keyframe value: one for a number, four for a color; `nil` for others.
    @nonobjc final func components(of value: Any) -> [Float]? {
        if let color = value as? SKColor {
            let engine = color.engine
            return [engine.red, engine.green, engine.blue, engine.alpha]
        }
        if let number = value as? NSNumber { return [number.floatValue] }
        return nil
    }

    /// The keyframes as the engine's sampler takes them.
    @nonobjc final func sampler() -> KeyframeSampler? { keyframes.sampler(components: components(of:)) }

    /// The sequence of numbers, for an emitter, or `nil` when the values are not numbers.
    @nonobjc final func engineFloatSequence() -> KeyframeSequence<Float>? { sampler()?.numberSequence }

    /// The sequence of colors, for an emitter, or `nil` when the values are not colors.
    @nonobjc final func engineColorSequence() -> KeyframeSequence<Color>? { sampler()?.colorSequence }

    /// Reads the keyframes and modes from an archive, under the keys the system writes:
    /// `_values`, `_times`, `_interpolationMode` and `_repeatMode`.
    @nonobjc final func decode(from coder: NSCoder) {
        guard coder.allowsKeyedCoding else { return }
        let values = coder.decodeObject(of: [NSArray.self, NSNumber.self, SKColor.self], forKey: "_values") as? [Any] ?? []
        let times = coder.decodeObject(of: [NSArray.self, NSNumber.self], forKey: "_times") as? [NSNumber] ?? []
        var list = KeyframeList<Any>(values: values, times: times.map(\.doubleValue))
        if coder.containsValue(forKey: "_interpolationMode") {
            list.interpolation = KeyframeSampler.Interpolation(rawValue: coder.decodeInteger(forKey: "_interpolationMode")) ?? .linear
        }
        if coder.containsValue(forKey: "_repeatMode") {
            list.repeatMode = KeyframeSampler.Repeat(rawValue: coder.decodeInteger(forKey: "_repeatMode")) ?? .clamp
        }
        keyframes = list
    }
}
