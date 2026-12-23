import SpriteCore
import SpriteGraph

/// What a simple action does, as an archive keeps it: enough to make the engine's action again.
///
/// The engine's actions do not say what they were made from, so an `SKAction` keeps its recipe beside
/// them. Each kind has a class of its own in an archive, with the target under named keys.
///
/// QUIRK: the class names, keys and values are those SpriteKit writes, observed on macOS 27.0 by archiving
/// an action of every factory and its reverse; pinned by `ActionRecipeTests` and the action archive checks
/// in Tests/ArchiveTests.swift.
public enum ActionRecipe: Equatable, Sendable {
    /// A move to or by a target; an axis the action leaves alone is nil.
    case move(x: Double?, y: Double?, relative: Bool)
    case rotate(Double, relative: Bool, shortest: Bool)
    case resize(width: Double?, height: Double?, relative: Bool)
    case scale(x: Double?, y: Double?, relative: Bool)
    case scaleToSize(width: Double, height: Double)
    /// A fade; `back` is the target of its reverse.
    case fade(Double, back: Double, relative: Bool)
    case speed(Double, relative: Bool)
    case strength(Double, relative: Bool)
    case falloff(Double, relative: Bool)
    case hide(Bool)
    case colorize(red: Double, green: Double, blue: Double, alpha: Double, mix: Double)
    /// A change of the blend factor alone.
    case blend(Double)
    case wait
    case remove

    /// A value under a key.
    public enum Field: Equatable, Sendable {
        case number(Double)
        case flag(Bool)
        case size(width: Double, height: Double)
    }

    /// Reads an archive's fields by key; a missing one is zero or false.
    public protocol Reader {
        func number(_ key: String) -> Double
        func flag(_ key: String) -> Bool
        func size(_ key: String) -> (width: Double, height: Double)
    }

    /// The archive's class.
    public var className: String {
        switch self {
        case .move: "SKMove"
        case .rotate: "SKRotate"
        case .resize: "SKResize"
        case .scale, .scaleToSize: "SKScale"
        case .fade: "SKFade"
        case .speed: "SKSpeed"
        case .strength: "SKStrength"
        case .falloff: "SKFalloff"
        case .hide: "SKHide"
        case .colorize, .blend: "SKColorize"
        case .wait: "SKWait"
        case .remove: "SKRemove"
        }
    }

    /// The recipe of the reverse. A change is undone; an action to a fixed target keeps it, and does nothing
    /// when run (see `action(seconds:isReversal:)`).
    public var reversed: ActionRecipe {
        switch self {
        case let .move(x, y, true): .move(x: x.map { -$0 }, y: y.map { -$0 }, relative: true)
        case let .rotate(angle, true, shortest): .rotate(-angle, relative: true, shortest: shortest)
        case let .resize(width, height, true): .resize(width: width.map { -$0 }, height: height.map { -$0 }, relative: true)
        case let .scale(x, y, true): .scale(x: x.map(Self.inverse), y: y.map(Self.inverse), relative: true)
        case let .fade(target, back, relative): .fade(back, back: target, relative: relative)
        case let .speed(factor, true): .speed(Self.inverse(factor), relative: true)
        case let .strength(change, true): .strength(Self.inverse(change), relative: true)
        case let .falloff(change, true): .falloff(Self.inverse(change), relative: true)
        case let .hide(hidden): .hide(!hidden)
        case let .colorize(red, green, blue, alpha, mix): .colorize(red: 1 - red, green: 1 - green, blue: 1 - blue, alpha: 1 - alpha, mix: 1 - mix)
        case let .blend(mix): .blend(1 - mix)
        default: self
        }
    }

    private static func inverse(_ factor: Double) -> Double { factor == 0 ? 0 : 1 / factor }

    /// What the archive holds besides the duration and timing mode; `isReversal` says the action was made
    /// by reversing another.
    public func fields(isReversal: Bool) -> [String: Field] {
        let back = reversed
        switch self {
        case let .move(x, y, relative):
            guard case let .move(backX, backY, _) = back else { return [:] }
            return ["_posTarget.x": .number(x ?? 0), "_posTarget.y": .number(y ?? 0),
                    "_posTargetReversed.x": .number(backX ?? 0), "_posTargetReversed.y": .number(backY ?? 0),
                    "_posStart.x": .number(0), "_posStart.y": .number(0), "_lastRatio": .number(0),
                    "_useX": .flag(x != nil), "_useY": .flag(y != nil), "_isRelative": .flag(relative), "_isReversed": .flag(isReversal)]
        case let .rotate(angle, relative, shortest):
            return ["_rotX": .number(0), "_rotY": .number(0), "_rotZ": .number(angle),
                    "_lastRotX": .number(0), "_lastRotY": .number(0), "_lastRotZ": .number(0), "_lastRatio": .number(0),
                    "_useX": .flag(false), "_useY": .flag(false), "_useZ": .flag(true),
                    "_isUnitArc": .flag(shortest), "_isRelative": .flag(relative), "_isReversed": .flag(isReversal)]
        case let .resize(width, height, relative):
            guard case let .resize(backWidth, backHeight, _) = back else { return [:] }
            return ["_sizeTarget.width": .number(width ?? 0), "_sizeTarget.height": .number(height ?? 0),
                    "_sizeTargetReversed.width": .number(backWidth ?? 0), "_sizeTargetReversed.height": .number(backHeight ?? 0),
                    "_sizeResidual.width": .number(0), "_sizeResidual.height": .number(0), "_lastRatio": .number(0),
                    "_useW": .flag(width != nil), "_useH": .flag(height != nil), "_isRelative": .flag(relative), "_isReversed": .flag(isReversal)]
        case let .scale(x, y, relative):
            guard case let .scale(backX, backY, _) = back else { return [:] }
            // The size is unused, and always this one.
            return Self.scaleFields(x: x, y: y, backX: backX, backY: backY, relative: relative, isReversal: isReversal, size: nil)
        case let .scaleToSize(width, height):
            return Self.scaleFields(x: 1, y: 1, backX: 1, backY: 1, relative: false, isReversal: isReversal, size: (width, height))
        case let .fade(target, back, relative):
            return ["_alphaTarget": .number(target), "_alphaTargetReversed": .number(back), "_lastAlpha": .number(0), "_isRelative": .number(relative ? 1 : 0)]
        case let .speed(factor, relative):
            guard case let .speed(undo, _) = back else { return [:] }
            return ["_speedTarget": .number(factor), "_speedTargetReversed": .number(undo), "_deltaSpeed": .number(0)]
                .merging(Self.changeFields(relative, isReversal)) { first, _ in first }
        case let .strength(change, relative):
            guard case let .strength(undo, _) = back else { return [:] }
            return ["_strengthTarget": .number(change), "_strengthTargetReversed": .number(undo), "_deltastrength": .number(0)]
                .merging(Self.changeFields(relative, isReversal)) { first, _ in first }
        case let .falloff(change, relative):
            guard case let .falloff(undo, _) = back else { return [:] }
            return ["_target": .number(change), "_targetReversed": .number(undo), "_deltafalloff": .number(0)]
                .merging(Self.changeFields(relative, isReversal)) { first, _ in first }
        case let .hide(hidden):
            return ["_hiddenValue": .flag(hidden)]
        case let .colorize(red, green, blue, alpha, mix):
            return ["_colorBlendR": .number(red), "_colorBlendG": .number(green), "_colorBlendB": .number(blue), "_colorBlendA": .number(alpha),
                    "_colorMix": .number(mix), "_isMixOnly": .flag(false)]
        case let .blend(mix):
            return ["_colorBlendR": .number(1), "_colorBlendG": .number(1), "_colorBlendB": .number(1), "_colorBlendA": .number(0),
                    "_colorMix": .number(mix), "_isMixOnly": .flag(true)]
        case .wait:
            return [:]
        case .remove:
            return ["_hasFired": .flag(false)]
        }
    }

    private static func changeFields(_ relative: Bool, _ isReversal: Bool) -> [String: Field] {
        ["_isRelative": .number(relative ? 1 : 0), "_isReversed": .number(isReversal ? 1 : 0), "_lastRatio": .number(0)]
    }

    private static func scaleFields(x: Double?, y: Double?, backX: Double?, backY: Double?, relative: Bool, isReversal: Bool,
                                    size: (width: Double, height: Double)?) -> [String: Field] {
        ["_scaleTargetX": .number(x ?? 1), "_scaleTargetY": .number(y ?? 1), "_scaleTargetReversedX": .number(backX ?? 1), "_scaleTargetReversedY": .number(backY ?? 1),
         "_deltaScaleX": .number(0), "_deltaScaleY": .number(0), "_lastRatio": .number(0), "_useX": .flag(x != nil), "_useY": .flag(y != nil),
         "_targetSize": .size(width: size?.width ?? 100, height: size?.height ?? 100), "_isTargetSizeBased": .flag(size != nil),
         "_isRelative": .flag(relative), "_isReversed": .flag(isReversal)]
    }

    /// The recipe an archive of the class holds; nil for a class that is not a simple action's.
    public init?(className: String, reader: some Reader) {
        switch className {
        case "SKMove":
            self = .move(x: reader.flag("_useX") ? reader.number("_posTarget.x") : nil, y: reader.flag("_useY") ? reader.number("_posTarget.y") : nil,
                         relative: reader.flag("_isRelative"))
        case "SKRotate":
            self = .rotate(reader.number("_rotZ"), relative: reader.flag("_isRelative"), shortest: reader.flag("_isUnitArc"))
        case "SKResize":
            self = .resize(width: reader.flag("_useW") ? reader.number("_sizeTarget.width") : nil,
                           height: reader.flag("_useH") ? reader.number("_sizeTarget.height") : nil, relative: reader.flag("_isRelative"))
        case "SKScale":
            if reader.flag("_isTargetSizeBased") {
                let size = reader.size("_targetSize")
                self = .scaleToSize(width: size.width, height: size.height)
            } else {
                self = .scale(x: reader.flag("_useX") ? reader.number("_scaleTargetX") : nil, y: reader.flag("_useY") ? reader.number("_scaleTargetY") : nil,
                              relative: reader.flag("_isRelative"))
            }
        case "SKFade":
            self = .fade(reader.number("_alphaTarget"), back: reader.number("_alphaTargetReversed"), relative: reader.number("_isRelative") != 0)
        case "SKSpeed": self = .speed(reader.number("_speedTarget"), relative: reader.number("_isRelative") != 0)
        case "SKStrength": self = .strength(reader.number("_strengthTarget"), relative: reader.number("_isRelative") != 0)
        case "SKFalloff": self = .falloff(reader.number("_target"), relative: reader.number("_isRelative") != 0)
        case "SKHide": self = .hide(reader.flag("_hiddenValue"))
        case "SKColorize":
            let mix = reader.number("_colorMix")
            self = reader.flag("_isMixOnly") ? .blend(mix)
                : .colorize(red: reader.number("_colorBlendR"), green: reader.number("_colorBlendG"), blue: reader.number("_colorBlendB"),
                            alpha: reader.number("_colorBlendA"), mix: mix)
        case "SKWait": self = .wait
        case "SKRemove": self = .remove
        default: return nil
        }
    }

    /// The engine's action, taking `seconds`; for a reversal, the engine's own reverse of what was reversed.
    public func action(seconds: Double, isReversal: Bool) -> Action {
        isReversal ? reversed.action(seconds: seconds).reversed() : action(seconds: seconds)
    }

    /// The engine's action, taking `seconds`.
    public func action(seconds: Double) -> Action {
        let duration = Duration.seconds(seconds.isFinite ? seconds : 0)
        func vector(_ x: Double?, _ y: Double?, _ missing: Float) -> Vector2 { Vector2(x.map { Float($0) } ?? missing, y.map { Float($0) } ?? missing) }
        switch self {
        case let .move(x, y, true): return .move(by: vector(x, y, 0), duration: duration)
        case let .move(x?, nil, _): return .moveTo(x: Float(x), duration: duration)
        case let .move(nil, y?, _): return .moveTo(y: Float(y), duration: duration)
        case .move(nil, nil, _): return .wait(for: duration)
        case let .move(x, y, _): return .move(to: vector(x, y, 0), duration: duration)
        case let .rotate(angle, true, _): return .rotate(by: Float(angle), duration: duration)
        case let .rotate(angle, _, shortest):
            return shortest ? .rotate(to: Float(angle), duration: duration, shortestUnitArc: true) : .rotate(to: Float(angle), duration: duration)
        case let .resize(width, height, true): return .resize(by: vector(width, height, 0), duration: duration)
        case let .resize(width?, nil, _): return .resizeTo(width: Float(width), duration: duration)
        case let .resize(nil, height?, _): return .resizeTo(height: Float(height), duration: duration)
        case .resize(nil, nil, _): return .wait(for: duration)
        case let .resize(width, height, _): return .resize(to: vector(width, height, 0), duration: duration)
        case let .scale(x, y, true): return .scale(by: vector(x, y, 1), duration: duration)
        case let .scale(x?, nil, _): return .scaleTo(x: Float(x), duration: duration)
        case let .scale(nil, y?, _): return .scaleTo(y: Float(y), duration: duration)
        case .scale(nil, nil, _): return .wait(for: duration)
        case let .scale(x, y, _): return .scale(to: vector(x, y, 1), duration: duration)
        case let .scaleToSize(width, height): return .scale(toSize: vector(width, height, 0), duration: duration)
        case .fade(1, 0, false): return .fadeIn(duration: duration)
        case .fade(0, 1, false): return .fadeOut(duration: duration)
        case let .fade(target, _, relative):
            return relative ? .fadeAlpha(by: Float(target), duration: duration) : .fadeAlpha(to: Float(target), duration: duration)
        case let .speed(factor, relative):
            return relative ? .changeSpeed(by: Float(factor), duration: duration) : .changeSpeed(to: Float(factor), duration: duration)
        case let .strength(change, relative):
            return relative ? .strength(by: Float(change), duration: duration) : .strength(to: Float(change), duration: duration)
        case let .falloff(change, relative):
            return relative ? .falloff(by: Float(change), duration: duration) : .falloff(to: Float(change), duration: duration)
        case let .hide(hidden): return hidden ? .hide : .unhide
        case let .colorize(red, green, blue, alpha, mix):
            return .colorize(with: Color(red: Float(red), green: Float(green), blue: Float(blue), alpha: Float(alpha)), blendFactor: Float(mix), duration: duration)
        case let .blend(mix): return .colorize(withBlendFactor: Float(mix), duration: duration)
        case .wait: return .wait(for: duration)
        case .remove: return .removeFromParent()
        }
    }
}
