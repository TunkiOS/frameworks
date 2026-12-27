import Foundation
import CoreGraphics
import UIKitPrivate

// Motion effects. The three classes keep their state in one record of the
// base class, so that archiving, copying and the values for an offset are
// written once.

@objc @implementation
extension UIMotionEffect {
    @nonobjc final let motionRecord = MotionEffectRecord()

    /// Makes an effect that changes nothing.
    override init() {
        super.init()
    }

    /// Reads an effect, and an interpolating or group effect's values.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        motionRecord.read(from: coder)
    }

    /// Writes the effect's values.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        motionRecord.write(to: coder)
    }

    /// A copy of the same class with the same values, made by archiving.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let archiver = NSKeyedArchiver(requiringSecureCoding: false)
        archiver.encode(self, forKey: NSKeyedArchiveRootObjectKey)
        archiver.finishEncoding()
        guard let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else { return self }
        unarchiver.requiresSecureCoding = false
        return unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) ?? self
    }

    /// The values for a viewer's offset: none for a plain effect, one key
    /// path for an interpolating one, and the sums of its effects' for a
    /// group.
    @objc(keyPathsAndRelativeValuesForViewerOffset:) func keyPathsAndRelativeValues(forViewerOffset viewerOffset: UIOffset) -> [String: Any]? {
        motionRecord.values(for: viewerOffset)
    }
}

@objc @implementation
extension UIInterpolatingMotionEffect {
    /// Makes an effect for a key path along an axis.
    @objc(initWithKeyPath:type:) init(keyPath: String, type: UIInterpolatingMotionEffectType) {
        super.init()
        motionRecord.kind = .interpolating(keyPath: keyPath, type: type)
    }

    /// Makes an effect for no key path, which has no values.
    @objc override convenience init() {
        self.init(keyPath: "", type: .tiltAlongHorizontalAxis)
    }

    /// Reads the key path, axis and values.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    /// The key path changed.
    @objc var keyPath: String {
        if case .interpolating(let keyPath, _) = motionRecord.kind { return keyPath }
        return ""
    }

    /// The axis read.
    @objc var type: UIInterpolatingMotionEffectType {
        if case .interpolating(_, let type) = motionRecord.kind { return type }
        return .tiltAlongHorizontalAxis
    }

    /// The value at the minimum end.
    @objc var minimumRelativeValue: Any? {
        get { motionRecord.minimum }
        set { motionRecord.minimum = newValue }
    }

    /// The value at the maximum end.
    @objc var maximumRelativeValue: Any? {
        get { motionRecord.maximum }
        set { motionRecord.maximum = newValue }
    }
}

@objc @implementation
extension UIMotionEffectGroup {
    /// The effects of the group.
    @objc var motionEffects: [UIMotionEffect]? {
        get {
            if case .group(let effects) = motionRecord.kind { return effects }
            return nil
        }
        set { motionRecord.kind = .group(newValue) }
    }
}

/// The state of an effect of any of the three classes.
final class MotionEffectRecord {
    enum Kind {
        case plain
        case interpolating(keyPath: String, type: UIInterpolatingMotionEffectType)
        case group([UIMotionEffect]?)
    }

    var kind = Kind.plain
    var minimum: Any?
    var maximum: Any?

    func values(for offset: UIOffset) -> [String: Any]? {
        switch kind {
        case .plain:
            return nil
        case .interpolating(let keyPath, let type):
            guard !keyPath.isEmpty, let low = minimum.flatMap(MotionValueBridge.value), let high = maximum.flatMap(MotionValueBridge.value) else { return nil }
            let along = type == .tiltAlongHorizontalAxis ? offset.horizontal : offset.vertical
            guard let value = MotionValue.interpolate(low, high, fraction: MotionTilt.fraction(offset: Double(along))) else { return nil }
            return [keyPath: MotionValueBridge.object(value)]
        case .group(let effects):
            var sums: [String: MotionValue] = [:]
            var others: [String: Any] = [:]
            for effect in effects ?? [] {
                for (keyPath, object) in effect.keyPathsAndRelativeValues(forViewerOffset: offset) ?? [:] {
                    guard let value = MotionValueBridge.value(object) else { others[keyPath] = object; continue }
                    if let sum = sums[keyPath] {
                        sums[keyPath] = MotionValue.add(sum, value) ?? sum
                    } else {
                        sums[keyPath] = value
                    }
                }
            }
            for (keyPath, value) in sums { others[keyPath] = MotionValueBridge.object(value) }
            return others.isEmpty ? nil : others
        }
    }

    func write(to coder: NSCoder) {
        switch kind {
        case .plain:
            break
        case .interpolating(let keyPath, let type):
            coder.encode(keyPath, forKey: "UIKeyPath")
            coder.encode(type.rawValue, forKey: "UIType")
            if let minimum { coder.encode(minimum, forKey: "UIMinimumRelativeValue") }
            if let maximum { coder.encode(maximum, forKey: "UIMaximumRelativeValue") }
        case .group(let effects):
            if let effects { coder.encode(effects as NSArray, forKey: "UIMotionEffects") }
        }
    }

    func read(from coder: NSCoder) {
        if let keyPath = coder.decodeObject(forKey: "UIKeyPath") as? String {
            kind = .interpolating(keyPath: keyPath, type: UIInterpolatingMotionEffectType(rawValue: coder.decodeInteger(forKey: "UIType")) ?? .tiltAlongHorizontalAxis)
            minimum = coder.decodeObject(forKey: "UIMinimumRelativeValue")
            maximum = coder.decodeObject(forKey: "UIMaximumRelativeValue")
        } else if let effects = coder.decodeObject(forKey: "UIMotionEffects") as? [UIMotionEffect] {
            kind = .group(effects)
        }
    }
}

/// Turns the numbers and geometry values effects are given into
/// `MotionValue`s and back. Geometry values are read and made by their
/// bytes and type encoding, as NSValue keeps them.
enum MotionValueBridge {
    static func value(_ object: Any) -> MotionValue? {
        if let number = object as? NSNumber, !(object is NSDecimalNumber) {
            return MotionValue(kind: .number, components: [number.doubleValue])
        }
        guard let value = object as? NSValue else { return nil }
        let type = String(cString: value.objCType)
        func read<T>(_ empty: T) -> T {
            var result = empty
            withUnsafeMutableBytes(of: &result) { value.getValue($0.baseAddress!, size: $0.count) }
            return result
        }
        func has(_ name: String) -> Bool { type.hasPrefix("{" + name + "=") }
        if has("CGPoint") { let p = read(CGPoint.zero); return MotionValue(kind: .point, components: [p.x, p.y].map(Double.init)) }
        if has("CGSize") { let s = read(CGSize.zero); return MotionValue(kind: .size, components: [s.width, s.height].map(Double.init)) }
        if has("CGRect") {
            let r = read(CGRect.zero)
            return MotionValue(kind: .rect, components: [r.origin.x, r.origin.y, r.width, r.height].map(Double.init))
        }
        if has("CGVector") { let v = read(CGVector.zero); return MotionValue(kind: .vector, components: [v.dx, v.dy].map(Double.init)) }
        if has("UIOffset") { let o = read(UIOffset.zero); return MotionValue(kind: .offset, components: [o.horizontal, o.vertical].map(Double.init)) }
        if has("CGAffineTransform") {
            let t = read(CGAffineTransform.identity)
            return MotionValue(kind: .affineTransform, components: [t.a, t.b, t.c, t.d, t.tx, t.ty].map(Double.init))
        }
        return nil
    }

    static func object(_ value: MotionValue) -> Any {
        let c = value.components.map { CGFloat($0) }
        func make<T>(_ geometry: T, _ encoding: String) -> NSValue {
            var copy = geometry
            return withUnsafeBytes(of: &copy) { bytes in
                encoding.withCString { NSValue(bytes: bytes.baseAddress!, objCType: $0) }
            }
        }
        switch value.kind {
        case .number: return NSNumber(value: value.components[0])
        case .point: return make(CGPoint(x: c[0], y: c[1]), "{CGPoint=dd}")
        case .size: return make(CGSize(width: c[0], height: c[1]), "{CGSize=dd}")
        case .rect: return make(CGRect(x: c[0], y: c[1], width: c[2], height: c[3]), "{CGRect={CGPoint=dd}{CGSize=dd}}")
        case .vector: return make(CGVector(dx: c[0], dy: c[1]), "{CGVector=dd}")
        case .offset: return make(UIOffset(horizontal: c[0], vertical: c[1]), "{UIOffset=dd}")
        case .affineTransform: return make(CGAffineTransform(a: c[0], b: c[1], c: c[2], d: c[3], tx: c[4], ty: c[5]), "{CGAffineTransform=dddddd}")
        }
    }
}
