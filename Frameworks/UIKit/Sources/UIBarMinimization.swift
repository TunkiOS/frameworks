import Foundation

@available(iOS 27.0, macCatalyst 27.0, *)
@objc @implementation
extension __UIBarMinimization {
    /// When the bar shrinks; automatic at first.
    @objc var minimizationBehavior: UIBarMinimizationBehavior = .automatic
    /// Whether the safe area follows the shrunken bar; automatic at first.
    @objc var safeAreaAdjustment: UIBarMinimizationSafeAreaAdjustment = .automatic
    /// When the bar grows back; automatic at first.
    @objc var restorationBehavior: UIBarMinimizationRestorationBehavior = .automatic

    /// Three automatic choices.
    @objc public override init() { super.init() }

    /// Reads the three choices.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        minimizationBehavior = UIBarMinimizationBehavior(rawValue: coder.decodeInteger(forKey: "minimizationBehavior")) ?? .automatic
        safeAreaAdjustment = UIBarMinimizationSafeAreaAdjustment(rawValue: coder.decodeInteger(forKey: "safeAreaAdjustment")) ?? .automatic
        restorationBehavior = UIBarMinimizationRestorationBehavior(rawValue: coder.decodeInteger(forKey: "restorationBehavior")) ?? .automatic
        super.init()
    }

    /// Writes the three choices.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(minimizationBehavior.rawValue, forKey: "minimizationBehavior")
        coder.encode(safeAreaAdjustment.rawValue, forKey: "safeAreaAdjustment")
        coder.encode(restorationBehavior.rawValue, forKey: "restorationBehavior")
    }

    /// Minimizations can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// A new object with the same choices.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = __UIBarMinimization()
        copy.minimizationBehavior = minimizationBehavior
        copy.safeAreaAdjustment = safeAreaAdjustment
        copy.restorationBehavior = restorationBehavior
        return copy
    }

    /// Equal when the three choices are.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? __UIBarMinimization else { return false }
        return other.minimizationBehavior == minimizationBehavior && other.safeAreaAdjustment == safeAreaAdjustment
            && other.restorationBehavior == restorationBehavior
    }

    /// A hash over the three choices.
    @objc public override var hash: Int {
        minimizationBehavior.rawValue &* 31 &+ safeAreaAdjustment.rawValue &* 7 &+ restorationBehavior.rawValue
    }
}
