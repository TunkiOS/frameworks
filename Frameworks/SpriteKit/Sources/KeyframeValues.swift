import Foundation
import CoreGraphics
import SpriteCore
import SpriteKitPrivate
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

// How keyframe values become float components, and back.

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
    @nonobjc final func sampler() -> KeyframeSampler? {
        let stored = storedKeyframes()
        let values = stored.values.compactMap { components(of: $0) }
        guard !values.isEmpty, values.count == stored.values.count else { return nil }
        return KeyframeSampler(times: stored.times.map { Float($0) }, values: values,
                               interpolation: KeyframeSampler.Interpolation(rawValue: interpolationMode.rawValue) ?? .linear,
                               repeatMode: KeyframeSampler.Repeat(rawValue: repeatMode.rawValue) ?? .clamp)
    }

    /// The sequence of numbers, for an emitter, or `nil` when the values are not numbers.
    @nonobjc final func engineFloatSequence() -> KeyframeSequence<Float>? {
        guard let sampler = sampler(), sampler.values.allSatisfy({ $0.count == 1 }) else { return nil }
        let keyframes = zip(sampler.times, sampler.values).map { KeyframeSequence<Float>.Keyframe(time: $0, value: $1[0]) }
        return KeyframeSequence<Float>(keyframes, interpolationMode: engineMode(sampler.interpolation),
                                       repeatMode: sampler.repeatMode == .loop ? .loop : .clamp)
    }

    /// The sequence of colors, for an emitter, or `nil` when the values are not colors.
    @nonobjc final func engineColorSequence() -> KeyframeSequence<Color>? {
        guard let sampler = sampler(), sampler.values.allSatisfy({ $0.count == 4 }) else { return nil }
        let keyframes = zip(sampler.times, sampler.values).map {
            KeyframeSequence<Color>.Keyframe(time: $0, value: Color(red: $1[0], green: $1[1], blue: $1[2], alpha: $1[3]))
        }
        return KeyframeSequence<Color>(keyframes, interpolationMode: engineMode(sampler.interpolation),
                                       repeatMode: sampler.repeatMode == .loop ? .loop : .clamp)
    }

    private func engineMode<Value>(_ mode: KeyframeSampler.Interpolation) -> KeyframeSequence<Value>.InterpolationMode {
        switch mode {
        case .linear: .linear
        case .spline: .spline
        case .step: .step
        }
    }
}
