import FoundationPrivate
import ObjectiveC

private struct DecimalBehaviorSettings {
    var mode = NSRoundingMode(rawValue: 0)!
    var scale = Int16.max
    var exact = false
    var overflow = true
    var underflow = true
    var division = true
}

private final class DecimalBehaviorStorage {
    var settings = DecimalBehaviorSettings()
}

enum DecimalHandlerDefaults {
    static let shared = NSDecimalNumberHandler(roundingMode: NSRoundingMode(rawValue: 0)!, scale: Int16.max,
        raiseOnExactness: false, raiseOnOverflow: true, raiseOnUnderflow: true, raiseOnDivideByZero: true)
}

/// The current thread's dictionary is the Objective-C boundary for a default behavior.
enum DecimalThreadBehavior {
    private static var dictionary: AnyObject? {
        let current = sel_registerName("currentThread")
        let dictionary = sel_registerName("threadDictionary")
        guard let cls = objc_lookUpClass("NSThread"), let currentMethod = class_getClassMethod(cls, current) else { return nil }
        typealias Current = @convention(c) (AnyClass, Selector) -> AnyObject?
        guard let thread = unsafeBitCast(method_getImplementation(currentMethod), to: Current.self)(cls, current),
              let type = object_getClass(thread), let method = class_getInstanceMethod(type, dictionary) else { return nil }
        typealias Get = @convention(c) (AnyObject, Selector) -> AnyObject?
        return unsafeBitCast(method_getImplementation(method), to: Get.self)(thread, dictionary)
    }

    static var current: (any NSDecimalNumberBehaviors)? {
        let selector = sel_registerName("objectForKey:")
        guard let dictionary, let type = object_getClass(dictionary), let method = class_getInstanceMethod(type, selector),
              let key = makeNSString("NSDecimalNumberBehaviors") else { return nil }
        typealias Get = @convention(c) (AnyObject, Selector, UnsafeMutableRawPointer) -> AnyObject?
        return unsafeBitCast(method_getImplementation(method), to: Get.self)(dictionary, selector, key) as? any NSDecimalNumberBehaviors
    }

    static func set(_ value: any NSDecimalNumberBehaviors) {
        let selector = sel_registerName("setObject:forKey:")
        guard let dictionary, let type = object_getClass(dictionary), let method = class_getInstanceMethod(type, selector),
              let key = makeNSString("NSDecimalNumberBehaviors") else { return }
        typealias Set = @convention(c) (AnyObject, Selector, AnyObject, UnsafeMutableRawPointer) -> Void
        unsafeBitCast(method_getImplementation(method), to: Set.self)(dictionary, selector, value as AnyObject, key)
    }
}

@objc @implementation
extension NSDecimalNumberHandler {
    @nonobjc private let storage = DecimalBehaviorStorage()

    @objc override init() { super.init() }

    @objc(initWithRoundingMode:scale:raiseOnExactness:raiseOnOverflow:raiseOnUnderflow:raiseOnDivideByZero:)
    init(roundingMode: NSRoundingMode, scale: Int16, raiseOnExactness: Bool, raiseOnOverflow: Bool, raiseOnUnderflow: Bool, raiseOnDivideByZero: Bool) {
        super.init()
        storage.settings = DecimalBehaviorSettings(mode: roundingMode, scale: scale, exact: raiseOnExactness,
            overflow: raiseOnOverflow, underflow: raiseOnUnderflow, division: raiseOnDivideByZero)
    }

    @objc(defaultDecimalNumberHandler) class var `default`: NSDecimalNumberHandler { DecimalHandlerDefaults.shared }

    @objc func roundingMode() -> NSRoundingMode { storage.settings.mode }
    @objc func scale() -> Int16 { storage.settings.scale }

    @objc(exceptionDuringOperation:error:leftOperand:rightOperand:)
    func exceptionDuringOperation(_ operation: Selector, error: NSCalculationError, leftOperand: NSDecimalNumber, rightOperand: NSDecimalNumber?) -> NSDecimalNumber? {
        let name: String
        let raises: Bool
        switch error.rawValue {
        case 1: name = "NSDecimalNumberExactnessException"; raises = storage.settings.exact
        case 2: name = "NSDecimalNumberUnderflowException"; raises = storage.settings.underflow
        case 3: name = "NSDecimalNumberOverflowException"; raises = storage.settings.overflow
        case 4: name = "NSDecimalNumberDivideByZeroException"; raises = storage.settings.division
        default: return nil
        }
        if raises { raiseFoundationException(name, "Decimal calculation failed in \(String(cString: sel_getName(operation)))") }
        return nil
    }

    /// Decodes the rounding rules and exception switches from a keyed archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        let archive = ObjectiveCCoding(object: coder)
        guard let mode = archive.integer(forKey: "NS.roundingmode").flatMap(NSRoundingMode.init(rawValue:)),
              let scale = archive.signedInteger(forKey: "NS.scale").flatMap(Int16.init(exactly:)) else { return nil }
        storage.settings = DecimalBehaviorSettings(mode: mode, scale: scale,
            exact: archive.bool(forKey: "NS.raise.exactness"), overflow: archive.bool(forKey: "NS.raise.overflow"),
            underflow: archive.bool(forKey: "NS.raise.underflow"), division: archive.bool(forKey: "NS.raise.dividebyzero"))
    }

    /// Writes the observed SDK keyed representation of the behavior.
    @objc(encodeWithCoder:) public func encode(with coder: NSCoder) {
        let archive = ObjectiveCCoding(object: coder), settings = storage.settings
        archive.encode(settings.mode.rawValue, forKey: "NS.roundingmode")
        archive.encodeSignedInteger(Int(settings.scale), forKey: "NS.scale")
        if settings.exact { archive.encodeBool(true, forKey: "NS.raise.exactness") }
        if settings.overflow { archive.encodeBool(true, forKey: "NS.raise.overflow") }
        if settings.underflow { archive.encodeBool(true, forKey: "NS.raise.underflow") }
        if settings.division { archive.encodeBool(true, forKey: "NS.raise.dividebyzero") }
    }
}
