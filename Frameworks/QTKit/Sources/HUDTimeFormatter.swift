// The formatter of times over a movie. No header declares it: its methods and what they do
// were observed in the system's framework, on macOS 27.0.1.
import CoreMedia
import Foundation
import QTKitPrivate

/// Keeps how a time is to be written, and writes none.
///
/// QUIRK: every text it makes is empty, and it reads no time from any text. Its settings are
/// kept, copied and archived, all but the order of the components. Observed on macOS 27.0.1;
/// pinned by `checkFormatter` in `Tests/Undeclared.m`.
@objc(QTHUDTimeFormatter)
public class QTHUDTimeFormatter: Formatter {
    /// Always 1.
    @objc public var componentOrder: UInt {
        get { 1 }
        set {}
    }
    /// What goes between two components.
    @objc public var componentSeparator: String?
    /// What goes before the fraction of a second.
    @objc public var decimalSeparator: String?
    /// What goes between groups of digits.
    @objc public var digitGroupingSeparator: String?
    /// The locale whose rules apply where nothing else is set.
    @objc public var locale: NSLocale?
    /// The latest and earliest times to accept.
    @objc public var maximum: NSNumber?, minimum: NSNumber?
    /// How many digits there may and must be. The largest number means that none was set.
    @objc public var maximumFractionDigits = UInt.max, minimumFractionDigits = UInt.max
    @objc public var maximumIntegerDigits = UInt.max, minimumIntegerDigits = UInt.max
    /// What goes around a time before zero.
    @objc public var negativePrefix: String?, negativeSuffix: String?
    /// What goes around any other.
    @objc public var positivePrefix: String?, positiveSuffix: String?
    /// The text of a time that isn't finite.
    @objc public var nonfiniteSymbol: String?
    /// The components shown when they aren't zero, and those always shown.
    @objc public var optionalComponents: Set<String>! = [], requiredComponents: Set<String>! = []
    /// Whether each component has the sign.
    @objc public var showsSignInAllComponents = false
    /// Whether digits are in groups.
    @objc public var usesDigitGroupingSeparator = false

    private static let texts = ["componentSeparator", "decimalSeparator", "digitGroupingSeparator", "locale", "maximum", "minimum",
                                "negativePrefix", "negativeSuffix", "nonfiniteSymbol", "positivePrefix", "positiveSuffix"]
    private static let digits = ["maximumFractionDigits", "maximumIntegerDigits", "minimumFractionDigits", "minimumIntegerDigits"]
    private static let flags = ["showsSignInAllComponents", "usesDigitGroupingSeparator"]
    private static let sets = ["optionalComponents", "requiredComponents"]
    /// Each component's bit in an archive.
    private static let bits = ["Seconds": 1, "Minutes": 2, "Hours": 4, "Days": 8]

    private static func archiveKey(_ key: String) -> String {
        // The archive's name for one of them isn't that of its property.
        let name = key == "componentSeparator" ? "componentsSeparator" : key
        return "QTHUDTimeFormatter" + name.prefix(1).uppercased() + name.dropFirst() + "Key"
    }

    public override init() { super.init() }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        for key in Self.texts { setValue(coder.decodeObject(forKey: Self.archiveKey(key)), forKey: key) }
        for key in Self.digits { setValue(UInt(bitPattern: coder.decodeInteger(forKey: Self.archiveKey(key))), forKey: key) }
        for key in Self.flags { setValue(coder.decodeBool(forKey: Self.archiveKey(key)), forKey: key) }
        for key in Self.sets {
            let mask = coder.decodeInteger(forKey: Self.archiveKey(key))
            setValue(Set(Self.bits.filter { mask & $0.value != 0 }.map { "QTHUDTimeFormatterComponent" + $0.key }), forKey: key)
        }
    }

    public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(0, forKey: "QTHUDTimeFormatterComponentOrderKey")
        for key in Self.texts { coder.encode(value(forKey: key), forKey: Self.archiveKey(key)) }
        for key in Self.digits { coder.encode((value(forKey: key) as? NSNumber)?.intValue ?? -1, forKey: Self.archiveKey(key)) }
        for key in Self.flags { coder.encode((value(forKey: key) as? NSNumber)?.boolValue ?? false, forKey: Self.archiveKey(key)) }
        for key in Self.sets {
            let names = value(forKey: key) as? Set<String> ?? []
            let mask = Self.bits.reduce(0) { names.contains("QTHUDTimeFormatterComponent" + $1.key) ? $0 | $1.value : $0 }
            coder.encode(mask, forKey: Self.archiveKey(key))
        }
    }

    public override func copy(with zone: NSZone? = nil) -> Any {
        let copy = QTHUDTimeFormatter()
        for key in Self.texts + Self.digits + Self.flags + Self.sets { copy.setValue(value(forKey: key), forKey: key) }
        return copy
    }

    // MARK: Texts, of which there are none

    public override func string(for object: Any?) -> String? { "" }
    public override func editingString(for object: Any) -> String? { "" }
    public override func attributedString(for object: Any, withDefaultAttributes attributes: [NSAttributedString.Key: Any]? = nil) -> NSAttributedString? {
        NSAttributedString()
    }
    @objc public func stringFromTimeInterval(_ time: Double) -> String { "" }
    @objc public func stringFromQTTime(_ time: QTTime) -> String { "" }
    @objc public func stringFromCMTime(_ time: CMTime) -> String { "" }

    public override func getObjectValue(_ object: AutoreleasingUnsafeMutablePointer<AnyObject?>?, for string: String,
                                        errorDescription error: AutoreleasingUnsafeMutablePointer<NSString?>?) -> Bool { false }
    /// Not a number.
    @objc public func timeIntervalFromString(_ string: String?) -> Double { .nan }
    /// An indefinite time.
    @objc(QTTimeFromString:) public func timeFromString(_ string: String?) -> QTTime { QTIndefiniteTime }
    @objc(CMTimeFromString:) public func mediaTimeFromString(_ string: String?) -> CMTime { .indefinite }
}

/// Splits seconds into whole days, hours, minutes and seconds, and what is left of a second.
/// All have the sign of the time.
@_cdecl("QTGetComponentsFromFloatTime")
public func getComponents(_ time: Double, _ days: UnsafeMutablePointer<Int64>?, _ hours: UnsafeMutablePointer<Int64>?,
                          _ minutes: UnsafeMutablePointer<Int64>?, _ seconds: UnsafeMutablePointer<Int64>?, _ fraction: UnsafeMutablePointer<Double>?) {
    let (parts, rest) = TimeComponents.split(time)
    days?.pointee = parts.days
    hours?.pointee = parts.hours
    minutes?.pointee = parts.minutes
    seconds?.pointee = parts.seconds
    fraction?.pointee = rest
}

/// Splits a number of units, some of which make a second, into whole days, hours, minutes
/// and seconds, and the units that are left.
@_cdecl("QTGetComponentsFromRationalTime")
public func getComponents(_ value: Int64, _ scale: Int64, _ days: UnsafeMutablePointer<Int64>?, _ hours: UnsafeMutablePointer<Int64>?,
                          _ minutes: UnsafeMutablePointer<Int64>?, _ seconds: UnsafeMutablePointer<Int64>?, _ units: UnsafeMutablePointer<Int64>?) {
    let (parts, rest) = TimeComponents.split(value, scale: scale)
    days?.pointee = parts.days
    hours?.pointee = parts.hours
    minutes?.pointee = parts.minutes
    seconds?.pointee = parts.seconds
    units?.pointee = rest
}
