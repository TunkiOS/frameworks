import Foundation
import CoreGraphics
import SpriteKitPrivate
import SpriteCore
import SpriteGraph
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

// Actions in archives. SpriteKit gives each kind of action a class of its own, and an archive names it, so each
// has one here too; they differ in nothing but their names.
//
// QUIRK: the classes, their keys and what each keeps are those SpriteKit writes, observed on macOS 27.0 by
// archiving an action of every factory; pinned by the action archive checks in Tests/ArchiveTests.swift. Blocks and the
// target of a selector are not kept, nor are an action's speed and timing function, nor whether textures are normal maps.

@objc(SKMove) final class SKMoveAction: SKAction { override class var supportsSecureCoding: Bool { true } }
@objc(SKRotate) final class SKRotateAction: SKAction { override class var supportsSecureCoding: Bool { true } }
@objc(SKResize) final class SKResizeAction: SKAction { override class var supportsSecureCoding: Bool { true } }
@objc(SKScale) final class SKScaleAction: SKAction { override class var supportsSecureCoding: Bool { true } }
@objc(SKFade) final class SKFadeAction: SKAction { override class var supportsSecureCoding: Bool { true } }
@objc(SKSpeed) final class SKSpeedAction: SKAction { override class var supportsSecureCoding: Bool { true } }
@objc(SKStrength) final class SKStrengthAction: SKAction { override class var supportsSecureCoding: Bool { true } }
@objc(SKFalloff) final class SKFalloffAction: SKAction { override class var supportsSecureCoding: Bool { true } }
@objc(SKHide) final class SKHideAction: SKAction { override class var supportsSecureCoding: Bool { true } }
@objc(SKColorize) final class SKColorizeAction: SKAction { override class var supportsSecureCoding: Bool { true } }
@objc(SKWait) final class SKWaitAction: SKAction { override class var supportsSecureCoding: Bool { true } }
@objc(SKRemove) final class SKRemoveAction: SKAction { override class var supportsSecureCoding: Bool { true } }
@objc(SKSequence) final class SKSequenceAction: SKAction { override class var supportsSecureCoding: Bool { true } }
@objc(SKGroup) final class SKGroupAction: SKAction { override class var supportsSecureCoding: Bool { true } }
@objc(SKRepeat) final class SKRepeatAction: SKAction { override class var supportsSecureCoding: Bool { true } }
@objc(SKAnimate) final class SKAnimateAction: SKAction { override class var supportsSecureCoding: Bool { true } }
@objc(SKAnimateWarp) final class SKAnimateWarpAction: SKAction { override class var supportsSecureCoding: Bool { true } }
@objc(SKFollowPath) final class SKFollowPathAction: SKAction { override class var supportsSecureCoding: Bool { true } }
@objc(SKPlaySound) final class SKPlaySoundAction: SKAction { override class var supportsSecureCoding: Bool { true } }
@objc(SKRunAction) final class SKRunActionAction: SKAction { override class var supportsSecureCoding: Bool { true } }
@objc(SKPerformSelector) final class SKPerformSelectorAction: SKAction { override class var supportsSecureCoding: Bool { true } }
@objc(SKRunBlock) final class SKRunBlockAction: SKAction { override class var supportsSecureCoding: Bool { true } }
@objc(SKCustomAction) final class SKCustomActionAction: SKAction { override class var supportsSecureCoding: Bool { true } }
@objc(SKReach) final class SKReachAction: SKAction { override class var supportsSecureCoding: Bool { true } }

/// What an action was made from.
enum ActionOrigin {
    /// Nothing: an action that does nothing.
    case plain
    case recipe(ActionRecipe)
    case sequence([SKAction])
    case group([SKAction])
    /// An action again and again; forever without a count.
    case repeated(SKAction, count: Int?)
    case textures([SKTexture], perFrame: TimeInterval, resize: Bool, restore: Bool, normal: Bool)
    case path(CGPath, asOffset: Bool, orient: Bool)
    case warps([SKWarpGeometry], times: [NSNumber], restore: Bool)
    case sound(String, wait: Bool)
    case child(SKAction, name: String)
    case selector(Selector)
    case block
    case custom
    case reach

    /// The class of such an action.
    var actionClass: SKAction.Type {
        switch self {
        case .plain: SKAction.self
        case .recipe(let recipe): Self.recipeClasses[recipe.className] ?? SKAction.self
        case .sequence: SKSequenceAction.self
        case .group: SKGroupAction.self
        case .repeated: SKRepeatAction.self
        case .textures: SKAnimateAction.self
        case .path: SKFollowPathAction.self
        case .warps: SKAnimateWarpAction.self
        case .sound: SKPlaySoundAction.self
        case .child: SKRunActionAction.self
        case .selector: SKPerformSelectorAction.self
        case .block: SKRunBlockAction.self
        case .custom: SKCustomActionAction.self
        case .reach: SKReachAction.self
        }
    }

    private static let recipeClasses: [String: SKAction.Type] = [
        "SKMove": SKMoveAction.self, "SKRotate": SKRotateAction.self, "SKResize": SKResizeAction.self, "SKScale": SKScaleAction.self,
        "SKFade": SKFadeAction.self, "SKSpeed": SKSpeedAction.self, "SKStrength": SKStrengthAction.self, "SKFalloff": SKFalloffAction.self,
        "SKHide": SKHideAction.self, "SKColorize": SKColorizeAction.self, "SKWait": SKWaitAction.self, "SKRemove": SKRemoveAction.self,
    ]

    /// What the reverse is made from. A path keeps its direction in an archive, as SpriteKit's does.
    var reversed: ActionOrigin {
        switch self {
        case .recipe(let recipe): .recipe(recipe.reversed)
        case .sequence(let actions): .sequence(actions.reversed().map { $0.reversed() })
        case .group(let actions): .group(actions.map { $0.reversed() })
        case let .repeated(action, count): .repeated(action.reversed(), count: count)
        case let .textures(textures, perFrame, resize, restore, normal):
            .textures(textures.reversed(), perFrame: perFrame, resize: resize, restore: restore, normal: normal)
        case let .child(action, name): .child(action.reversed(), name: name)
        default: self
        }
    }
}

/// Reads a simple action's fields from an archive.
private struct ActionCoderReader: ActionRecipe.Reader {
    let coder: NSCoder
    func number(_ key: String) -> Double { Double(coder.number(key)) }
    func flag(_ key: String) -> Bool { coder.flag(key) }
    func size(_ key: String) -> (width: Double, height: Double) {
        let size = coder.archivedSize(forKey: key)
        return (Double(size.width), Double(size.height))
    }
}

extension SKAction {
    @nonobjc final func writeArchive(_ coder: NSCoder) {
        coder.archive(boxed: duration, forKey: "_duration")
        coder.archive(boxed: timingMode.rawValue, forKey: "_timingMode")
        switch origin {
        case .plain, .block, .custom, .reach: break
        case .recipe(let recipe):
            // The numbers of these are objects of their own; those of the others are held in place.
            let isBoxed = ["SKMove", "SKRotate", "SKResize", "SKScale", "SKFade", "SKSpeed", "SKStrength", "SKFalloff", "SKColorize", "SKRemove"]
                .contains(NSStringFromClass(type(of: self)))
            for (key, field) in recipe.fields(isReversal: isReversal) {
                switch field {
                case .number(let value) where isBoxed: coder.archive(boxed: value, forKey: key)
                case .flag(let value) where isBoxed: coder.archive(boxed: value, forKey: key)
                case .number(let value): coder.encode(value, forKey: key)
                case .flag(let value): coder.encode(value, forKey: key)
                case let .size(width, height): coder.archive(CGSize(width: width, height: height), forKey: key)
                }
            }
        case .sequence(let actions):
            coder.encode(actions, forKey: "_actions")
            coder.archive(boxed: 0, forKey: "_mycaction->_animIndex")
        case .group(let actions):
            coder.encode(actions, forKey: "_actions")
        case let .repeated(action, count):
            coder.encode(action, forKey: "_repeatedAction")
            coder.archive(boxed: count == nil, forKey: "_forever")
            coder.archive(boxed: count ?? 0, forKey: "_timesToRepeat")
            coder.archive(boxed: 0, forKey: "_timesRepeated")
        case let .textures(textures, perFrame, resize, restore, _):
            coder.encode(textures, forKey: "_textures")
            coder.archive(boxed: perFrame, forKey: "_timePerFrame")
            coder.encode(resize, forKey: "_resize")
            coder.encode(restore, forKey: "_restore")
        case let .path(path, asOffset, orient):
            coder.encode(ArchivedPath.elements(of: path), forKey: "_cgPath")
            coder.archive(boxed: asOffset, forKey: "_isOffset")
            coder.archive(boxed: orient, forKey: "_orient")
        case let .warps(grids, times, restore):
            coder.encode(grids, forKey: "_grids")
            coder.encode(times, forKey: "_times")
            coder.encode(restore, forKey: "_restore")
        case let .sound(name, wait):
            coder.encode(name, forKey: "_fileName")
            coder.archive(CGPoint.zero, forKey: "_position")
            coder.encode(wait, forKey: "_wait")
        case let .child(action, name):
            coder.encode(action, forKey: "_action")
            coder.encode(name, forKey: "_subSpriteKey")
            coder.archive(boxed: true, forKey: "_runOnSubSprite")
            coder.encode(nil as Any?, forKey: "_actionKey")
            coder.archive(boxed: false, forKey: "_waitForKeyedAction")
        case .selector(let selector):
            coder.encode(NSStringFromSelector(selector), forKey: "_selector")
        }
    }

    /// Takes what an archive of this action's class holds.
    @nonobjc final func readArchive(_ coder: NSCoder) {
        let seconds = Double(coder.number("_duration"))
        let reader = ActionCoderReader(coder: coder)
        func actions(_ key: String) -> [SKAction] {
            (coder.decodeObject(of: [NSArray.self, SKAction.self], forKey: key) as? NSArray)?.compactMap { $0 as? SKAction } ?? []
        }
        let made: SKAction
        switch self {
        case is SKSequenceAction: made = .sequence(actions("_actions"))
        case is SKGroupAction: made = .group(actions("_actions"))
        case is SKRepeatAction:
            guard let action = coder.decodeObject(of: SKAction.self, forKey: "_repeatedAction") else { return }
            made = reader.flag("_forever") ? .repeatForever(action) : .repeat(action, count: UInt(max(coder.integer("_timesToRepeat"), 0)))
        case is SKAnimateAction:
            let textures = (coder.decodeObject(of: [NSArray.self, SKTexture.self], forKey: "_textures") as? NSArray)?.compactMap { $0 as? SKTexture } ?? []
            let perFrame = reader.number("_timePerFrame")
            // One texture and no time is one that is set at once.
            if perFrame == 0, let texture = textures.first, textures.count == 1 {
                made = .setTexture(texture, resize: reader.flag("_resize"))
            } else {
                made = .animate(with: textures, timePerFrame: perFrame, resize: reader.flag("_resize"), restore: reader.flag("_restore"))
            }
        case is SKFollowPathAction:
            let path = ArchivedPath.path(of: coder.decodeObject(of: ArchivedPath.classes, forKey: "_cgPath"))
            made = .follow(path, asOffset: reader.flag("_isOffset"), orientToPath: reader.flag("_orient"), duration: seconds)
        case is SKAnimateWarpAction:
            let grids = (coder.decodeObject(of: [NSArray.self, SKWarpGeometryGrid.self], forKey: "_grids") as? NSArray)?.compactMap { $0 as? SKWarpGeometry } ?? []
            let times = (coder.decodeObject(of: [NSArray.self, NSNumber.self], forKey: "_times") as? NSArray)?.compactMap { $0 as? NSNumber } ?? []
            guard let action = SKAction.animate(withWarps: grids, times: times, restore: reader.flag("_restore")) else { return }
            made = action
        case is SKPlaySoundAction:
            guard let name = coder.decodeObject(of: NSString.self, forKey: "_fileName") as String? else { return }
            made = .playSoundFileNamed(name, waitForCompletion: reader.flag("_wait"))
        case is SKRunActionAction:
            guard let action = coder.decodeObject(of: SKAction.self, forKey: "_action"),
                  let name = coder.decodeObject(of: NSString.self, forKey: "_subSpriteKey") as String? else { return }
            made = .run(action, onChildWithName: name)
        default:
            let name = NSStringFromClass(type(of: self))
            if let recipe = ActionRecipe(className: name, reader: reader) {
                let numbered = ["SKSpeed", "SKStrength", "SKFalloff"].contains(name)
                let unmarked = ["SKFade", "SKHide", "SKColorize", "SKWait", "SKRemove"].contains(name)
                isReversal = unmarked ? false : numbered ? reader.number("_isReversed") != 0 : reader.flag("_isReversed")
                origin = .recipe(recipe)
                model = ActionModel(recipe.action(seconds: seconds, isReversal: isReversal))
            } else {
                // Without its block an action only takes its time.
                switch self {
                case is SKPerformSelectorAction:
                    origin = (coder.decodeObject(of: NSString.self, forKey: "_selector") as String?).map { .selector(NSSelectorFromString($0)) } ?? .plain
                case is SKRunBlockAction: origin = .block
                case is SKCustomActionAction: origin = .custom
                case is SKReachAction: origin = .reach
                default: origin = .plain
                }
                model = ActionModel(.wait(for: ActionModel.duration(seconds)))
            }
            model.timing = ActionTimingCode(code: coder.integer("_timingMode"))
            return
        }
        origin = made.origin
        model = made.model
        model.timing = ActionTimingCode(code: coder.integer("_timingMode"))
    }
}

/// A path as SpriteKit archives one: a dictionary for each element, of its type's number and its points.
enum ArchivedPath {
    static let classes: [AnyClass] = [NSArray.self, NSDictionary.self, NSString.self, NSNumber.self, NSValue.self]

    static func elements(of path: CGPath, scale: CGFloat = 1) -> NSMutableArray {
        let elements = NSMutableArray()
        path.applyWithBlock { pointer in
            let element = pointer.pointee
            let count = switch element.type {
            case .moveToPoint, .addLineToPoint: 1
            case .addQuadCurveToPoint: 2
            case .addCurveToPoint: 3
            default: 0
            }
            elements.add(NSMutableDictionary(dictionary: ["type": NSNumber(value: element.type.rawValue),
                                                          "points": NSMutableArray(array: (0..<count).map { CGPoint(x: element.points[$0].x * scale, y: element.points[$0].y * scale).archivedValue })]))
        }
        return elements
    }

    static func path(of object: Any?, scale: CGFloat = 1) -> CGPath {
        let path = CGMutablePath()
        for case let element as NSDictionary in object as? NSArray ?? [] {
            let points = (element["points"] as? NSArray ?? []).compactMap { ($0 as? NSValue).map(CGPoint.init(archivedValue:)) }
                .map { CGPoint(x: $0.x * scale, y: $0.y * scale) }
            let type = (element["type"] as? NSNumber)?.intValue
            // A path starts with a move; without one there is no point to go on from.
            switch (type, points.count) {
            case (0, 1): path.move(to: points[0])
            case (1, 1) where !path.isEmpty: path.addLine(to: points[0])
            case (2, 2) where !path.isEmpty: path.addQuadCurve(to: points[1], control: points[0])
            case (3, 3) where !path.isEmpty: path.addCurve(to: points[2], control1: points[0], control2: points[1])
            case (4, _) where !path.isEmpty: path.closeSubpath()
            default: break
            }
        }
        return path
    }
}
