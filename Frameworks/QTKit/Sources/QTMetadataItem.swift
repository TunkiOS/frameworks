import Foundation
import QTKitPrivate

/// One piece of a movie's or a track's metadata: a value under a key, in the key space of a
/// format, perhaps for a language and a time.
@objc @implementation
extension QTMetadataItem {
    @nonobjc fileprivate(set) final var storedKey: (any NSCopying)?
    @nonobjc fileprivate(set) final var storedValue: (any NSCopying)?
    @nonobjc fileprivate(set) final var storedKeySpace: String?
    @nonobjc fileprivate(set) final var storedLocale: NSLocale?
    @nonobjc fileprivate(set) final var storedTime = QTIndefiniteTime
    @nonobjc fileprivate(set) final var storedAttributes: [AnyHashable: Any]?

    @nonobjc convenience init(key: (any NSCopying)?, keySpace: String?, locale: Locale? = nil, time: QTTime = QTIndefiniteTime,
                              value: (any NSCopying)?, extraAttributes: [AnyHashable: Any]? = nil) {
        self.init()
        storedKey = key
        storedKeySpace = keySpace
        storedLocale = locale as NSLocale?
        storedTime = time
        storedValue = value
        storedAttributes = extraAttributes
    }

    var key: (any NSCopying)? { storedKey }
    var keySpace: String? { storedKeySpace }
    var locale: Locale? { storedLocale as Locale? }
    var time: QTTime { storedTime }
    var value: (any NSCopying)? { storedValue }
    var extraAttributes: [AnyHashable: Any]? { storedAttributes }

    /// Items never change, so a copy is the item itself.
    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any { self }

    /// An item like this one, of the class that stands for items that change.
    @objc(mutableCopyWithZone:)
    func mutableCopy(with zone: NSZone? = nil) -> Any {
        let type = NSClassFromString("QTMutableMetadataItem") as? NSObject.Type ?? QTMetadataItem.self
        let copy = type.init() as! QTMetadataItem
        copy.storedKey = storedKey
        copy.storedKeySpace = storedKeySpace
        copy.storedLocale = storedLocale
        copy.storedTime = storedTime
        copy.storedValue = storedValue
        copy.storedAttributes = storedAttributes
        return copy
    }

    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        coder.encode(storedKey, forKey: "key")
        coder.encode(storedKeySpace as NSString?, forKey: "keySpace")
        coder.encode(storedLocale, forKey: "locale")
        coder.encode(storedTime, forKey: "time")
        coder.encode(storedValue, forKey: "value")
        coder.encode(storedAttributes as NSDictionary?, forKey: "extraAttributes")
    }

    @objc(initWithCoder:)
    public required convenience init?(coder: NSCoder) {
        self.init(key: coder.decodeObject(forKey: "key") as? any NSCopying,
                  keySpace: coder.decodeObject(forKey: "keySpace") as? String,
                  locale: (coder.decodeObject(forKey: "locale") as? NSLocale) as Locale?,
                  time: coder.decodeQTTime(forKey: "time"),
                  value: coder.decodeObject(forKey: "value") as? any NSCopying,
                  extraAttributes: coder.decodeObject(forKey: "extraAttributes") as? [AnyHashable: Any])
    }
}

@objc(QTMetadataItem_TypeCoercion) @implementation
extension QTMetadataItem {
    /// The value as text. A number is written out; data has none.
    var stringValue: String? {
        switch storedValue {
        case let text as String: return text
        case let number as NSNumber: return number.stringValue
        default: return nil
        }
    }

    /// The value as a number, which text may spell.
    var numberValue: NSNumber? {
        switch storedValue {
        case let number as NSNumber: return number
        case let text as String: return MetadataText.number(text).map { NSNumber(value: $0) }
        default: return nil
        }
    }

    /// The value as a date, which ISO 8601 text may spell.
    var dateValue: Date? {
        switch storedValue {
        case let date as Date: return date
        case let text as String: return MetadataText.date(text)
        default: return nil
        }
    }

    var dataValue: Data? { storedValue as? Data }
}

@objc(QTMetadataItem_ArrayFiltering) @implementation
extension QTMetadataItem {
    /// The items for a locale. Without one, those that are for none.
    @objc(metadataItemsFromArray:withLocale:)
    class func metadataItems(from array: [Any], with locale: Locale?) -> [Any] {
        array.filter { ($0 as? QTMetadataItem).map { $0.storedLocale?.localeIdentifier == locale?.identifier } ?? false }
    }

    /// The items with a key. A key or key space that is not given matches every one.
    @objc(metadataItemsFromArray:withKey:keySpace:)
    class func metadataItems(from array: [Any], withKey key: Any?, keySpace: String?) -> [Any] {
        array.filter {
            guard let item = $0 as? QTMetadataItem else { return false }
            return (key == nil || (item.storedKey as? NSObject)?.isEqual(key) == true)
                && (keySpace == nil || item.storedKeySpace == keySpace)
        }
    }
}
