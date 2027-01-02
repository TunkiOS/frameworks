import UIKitPrivate
import Foundation
import CoreGraphics
import QuartzCore

/// A part of a change that a view's animation blocks animate: the key path it moves and the values it goes between.
///
/// QUIRK: a change of a place, a size, a transform or a corner radius is animated as what is left of it, added to the new
/// value, so that one begun while another runs goes on smoothly; the two parts of a rectangle have animations of their
/// own, the size's first, and an origin that stays has none. What is left of a transform is the old one after the new one's
/// inverse. Any other change goes from the value before, or what is shown, to the layer's own. A transform that cannot be undone, such as a scale to nothing, shows at once. Observed with the
/// animations of a view's layer on Mac Catalyst 27.0, pinned by runAnimatedChangeTests.
struct AnimatedChange {
    let path: String
    let from: Any?
    /// The value at the end; nil for the layer's own.
    let to: Any?
    var isAdditive: Bool { to != nil }

    /// The parts of a change of a layer's key. `shown` is what the layer shows before it, and `old` and `new` are its values.
    static func parts(of key: String, shown: Any?, old: Any?, new: Any?) -> [AnimatedChange] {
        let whole = [AnimatedChange(path: key, from: shown, to: nil)]
        switch key {
        case "position":
            guard let old = read(old, CGPoint.zero), let new = read(new, CGPoint.zero) else { return whole }
            return [AnimatedChange(path: key, from: value(CGPoint(x: old.x - new.x, y: old.y - new.y)), to: value(CGPoint.zero))]
        case "bounds", "contentsRect", "contentsCenter":
            guard let old = read(old, CGRect.zero), let new = read(new, CGRect.zero) else { return whole }
            let size = CGSize(width: old.size.width - new.size.width, height: old.size.height - new.size.height)
            var parts = [AnimatedChange(path: key + ".size", from: value(size), to: value(CGSize.zero))]
            if old.origin != new.origin {
                let left = CGPoint(x: old.origin.x - new.origin.x, y: old.origin.y - new.origin.y)
                parts.append(AnimatedChange(path: key + ".origin", from: value(left), to: value(CGPoint.zero)))
            }
            return parts
        case "transform":
            guard let old = read(old, CATransform3DIdentity), let new = read(new, CATransform3DIdentity) else { return whole }
            let back = CATransform3DInvert(new)
            let isUndone = new.m11 * new.m22 - new.m12 * new.m21 != 0 || !CATransform3DIsAffine(new)
            return [AnimatedChange(path: key, from: NSValue(caTransform3D: CATransform3DConcat(back, old)),
                                   to: NSValue(caTransform3D: isUndone ? CATransform3DIdentity : CATransform3DConcat(new, back)))]
        case "cornerRadius":
            guard let old = old as? NSNumber, let new = new as? NSNumber else { return whole }
            return [AnimatedChange(path: key, from: NSNumber(value: old.doubleValue - new.doubleValue), to: NSNumber(value: 0))]
        default:
            return whole
        }
    }

    /// Gives a layer an animation under the key's path, or under that with the next free number.
    @discardableResult
    static func add(_ animation: CAAnimation, to layer: CALayer, path: String, isAdditive: Bool) -> String {
        let key = freeKey(path, in: layer, isAdditive: isAdditive)
        layer.add(animation, forKey: key)
        return key
    }

    /// The key an animation of a path goes under. Those that are added to the value stand beside each other, as `position`,
    /// `position-2` and so on; any other takes the place of the one before it.
    static func freeKey(_ path: String, in layer: CALayer, isAdditive: Bool) -> String {
        guard isAdditive, layer.animation(forKey: path) != nil else { return path }
        var number = 2
        while layer.animation(forKey: "\(path)-\(number)") != nil { number += 1 }
        return "\(path)-\(number)"
    }

    /// A structure read from a value by its bytes: Foundation's names for a value's point, size and rectangle are the Mac's only.
    private static func read<Structure>(_ value: Any?, _ initial: Structure) -> Structure? {
        guard let value = value as? NSValue, !(value is NSNumber) else { return nil }
        var size = 0
        NSGetSizeAndAlignment(value.objCType, &size, nil)
        guard size == MemoryLayout<Structure>.size else { return nil }
        var structure = initial
        value.getValue(&structure, size: size)
        return structure
    }

    private static func value(_ point: CGPoint) -> NSValue { withUnsafeBytes(of: point) { NSValue(bytes: $0.baseAddress!, objCType: "{CGPoint=dd}") } }
    private static func value(_ size: CGSize) -> NSValue { withUnsafeBytes(of: size) { NSValue(bytes: $0.baseAddress!, objCType: "{CGSize=dd}") } }
}
