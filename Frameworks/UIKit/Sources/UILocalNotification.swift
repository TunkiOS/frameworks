import Foundation

// Local notifications as values the application keeps. They archive under
// the keys the system's UIKit writes (observed by archiving one on Mac
// Catalyst 27), so archives pass between the two.

/// A notification's values.
final class LocalNotificationRecord {
    var fireDate: Date?
    var timeZone: TimeZone?
    var repeatInterval: NSCalendar.Unit = []
    var repeatCalendar: Calendar?
    var regionTriggersOnce = true
    var alertBody: String?
    var hasAction = true
    var alertAction: String?
    var alertLaunchImage: String?
    var alertTitle: String?
    var soundName: String?
    var badge = 0
    var userInfo: [AnyHashable: Any]?
    var category: String?

    func copy() -> LocalNotificationRecord {
        let made = LocalNotificationRecord()
        made.fireDate = fireDate
        made.timeZone = timeZone
        made.repeatInterval = repeatInterval
        made.repeatCalendar = repeatCalendar
        made.regionTriggersOnce = regionTriggersOnce
        made.alertBody = alertBody
        made.hasAction = hasAction
        made.alertAction = alertAction
        made.alertLaunchImage = alertLaunchImage
        made.alertTitle = alertTitle
        made.soundName = soundName
        made.badge = badge
        made.userInfo = userInfo
        made.category = category
        return made
    }
}

/// The archive keys.
private enum LocalNotificationKey {
    static let fireDate = "_UILocalNotificationFireDate"
    static let timeZone = "_UILocalNotificationTimeZone"
    static let repeatInterval = "_UILocalNotificationRepeatInterval"
    static let repeatCalendar = "_UILocalNotificationRepeatCalendar"
    static let region = "_UILocalNotificationRegionKey"
    static let regionTriggersOnce = "_UILocalNotificationRegionTriggersOnceKey"
    static let alertBody = "_UILocalNotificationAlertBody"
    static let hasAction = "_UILocalNotificationHasAction"
    static let alertAction = "_UILocalNotificationAlertAction"
    static let alertLaunchImage = "_UILocalNotificationAlertLaunchImage"
    static let alertTitle = "_UILocalNotificationAlertTitle"
    static let soundName = "_UILocalNotificationSoundName"
    static let badge = "_UILocalNotificationApplicationIconBadgeNumber"
    static let userInfo = "_UILocalNotificationUserInfoData"
    static let category = "_UILocalNotificationCategoryKey"
}

/// The user info as a binary property list, or the reason it is not one.
func propertyListData(_ userInfo: [AnyHashable: Any]) -> Result<Data, NSError> {
    do {
        return .success(try PropertyListSerialization.data(fromPropertyList: userInfo, format: .binary, options: 0))
    } catch {
        return .failure(error as NSError)
    }
}

@objc @implementation
extension UILocalNotification {
    @nonobjc final var record = LocalNotificationRecord()

    @objc override init() { super.init() }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        typealias K = LocalNotificationKey
        record.fireDate = coder.decodeObject(of: NSDate.self, forKey: K.fireDate) as Date?
        record.timeZone = coder.decodeObject(of: NSTimeZone.self, forKey: K.timeZone) as TimeZone?
        record.repeatInterval = NSCalendar.Unit(rawValue: UInt(max(coder.decodeInteger(forKey: K.repeatInterval), 0)))
        record.repeatCalendar = coder.decodeObject(of: NSCalendar.self, forKey: K.repeatCalendar) as Calendar?
        if coder.containsValue(forKey: K.regionTriggersOnce) { record.regionTriggersOnce = coder.decodeBool(forKey: K.regionTriggersOnce) }
        record.alertBody = coder.decodeObject(of: NSString.self, forKey: K.alertBody) as String?
        if coder.containsValue(forKey: K.hasAction) { record.hasAction = coder.decodeBool(forKey: K.hasAction) }
        record.alertAction = coder.decodeObject(of: NSString.self, forKey: K.alertAction) as String?
        record.alertLaunchImage = coder.decodeObject(of: NSString.self, forKey: K.alertLaunchImage) as String?
        record.alertTitle = coder.decodeObject(of: NSString.self, forKey: K.alertTitle) as String?
        record.soundName = coder.decodeObject(of: NSString.self, forKey: K.soundName) as String?
        record.badge = coder.decodeInteger(forKey: K.badge)
        if let data = coder.decodeObject(of: NSData.self, forKey: K.userInfo) as Data? {
            record.userInfo = (try? PropertyListSerialization.propertyList(from: data, format: nil)) as? [AnyHashable: Any]
        }
        record.category = coder.decodeObject(of: NSString.self, forKey: K.category) as String?
        if let region = coder.decodeObject(forKey: K.region) { setValue(region, forKey: "region") }
    }

    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        typealias K = LocalNotificationKey
        coder.encode(record.fireDate, forKey: K.fireDate)
        coder.encode(record.timeZone, forKey: K.timeZone)
        coder.encode(Int(record.repeatInterval.rawValue), forKey: K.repeatInterval)
        coder.encode(record.repeatCalendar, forKey: K.repeatCalendar)
        coder.encode(value(forKey: "region"), forKey: K.region)
        coder.encode(record.regionTriggersOnce, forKey: K.regionTriggersOnce)
        coder.encode(record.alertBody, forKey: K.alertBody)
        coder.encode(record.hasAction, forKey: K.hasAction)
        coder.encode(record.alertAction, forKey: K.alertAction)
        coder.encode(record.alertLaunchImage, forKey: K.alertLaunchImage)
        coder.encode(record.alertTitle, forKey: K.alertTitle)
        coder.encode(record.soundName, forKey: K.soundName)
        coder.encode(record.badge, forKey: K.badge)
        coder.encode(record.userInfo.flatMap { try? propertyListData($0).get() }, forKey: K.userInfo)
        coder.encode(record.category, forKey: K.category)
    }

    /// A new notification with the same values.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = UILocalNotification()
        made.record = record.copy()
        made.setValue(value(forKey: "region"), forKey: "region")
        return made
    }

    @objc var fireDate: Date? {
        get { record.fireDate }
        set { record.fireDate = newValue }
    }
    @objc var timeZone: TimeZone? {
        get { record.timeZone }
        set { record.timeZone = newValue }
    }
    @objc var repeatInterval: NSCalendar.Unit {
        get { record.repeatInterval }
        set { record.repeatInterval = newValue }
    }
    @objc var repeatCalendar: Calendar? {
        get { record.repeatCalendar }
        set { record.repeatCalendar = newValue }
    }
    @objc var regionTriggersOnce: Bool {
        get { record.regionTriggersOnce }
        set { record.regionTriggersOnce = newValue }
    }
    @objc var alertBody: String? {
        get { record.alertBody }
        set { record.alertBody = newValue }
    }
    @objc var hasAction: Bool {
        get { record.hasAction }
        set { record.hasAction = newValue }
    }
    @objc var alertAction: String? {
        get { record.alertAction }
        set { record.alertAction = newValue }
    }
    @objc var alertLaunchImage: String? {
        get { record.alertLaunchImage }
        set { record.alertLaunchImage = newValue }
    }
    @objc var alertTitle: String? {
        get { record.alertTitle }
        set { record.alertTitle = newValue }
    }
    @objc var soundName: String? {
        get { record.soundName }
        set { record.soundName = newValue }
    }
    @objc var applicationIconBadgeNumber: Int {
        get { record.badge }
        set { record.badge = newValue }
    }

    /// Property-list values only: anything else raises an invalid argument exception.
    @objc var userInfo: [AnyHashable: Any]? {
        get { record.userInfo }
        set {
            if let newValue, case .failure(let error) = propertyListData(newValue) {
                NSException(name: .invalidArgumentException, reason: "unable to serialize userInfo: \(error)", userInfo: nil).raise()
            }
            record.userInfo = newValue
        }
    }
    @objc var category: String? {
        get { record.category }
        set { record.category = newValue }
    }

    /// Notifications are equal when all their values are.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UILocalNotification else { return false }
        if other === self { return true }
        let a = record, b = other.record
        return a.fireDate == b.fireDate && a.timeZone == b.timeZone && a.repeatInterval == b.repeatInterval
            && a.repeatCalendar == b.repeatCalendar && a.regionTriggersOnce == b.regionTriggersOnce
            && a.alertBody == b.alertBody && a.hasAction == b.hasAction && a.alertAction == b.alertAction
            && a.alertLaunchImage == b.alertLaunchImage && a.alertTitle == b.alertTitle && a.soundName == b.soundName
            && a.badge == b.badge && a.category == b.category
            && (a.userInfo.map { $0 as NSDictionary } == b.userInfo.map { $0 as NSDictionary })
            && ((value(forKey: "region") as AnyObject?)?.isEqual(other.value(forKey: "region")) ?? (other.value(forKey: "region") == nil))
    }

    @objc public override var hash: Int { record.fireDate?.hashValue ?? 0 }

    /// The class, the fire date and time zone, the repeat interval, the next
    /// time it fires, and the user info.
    @objc public override var description: String {
        let next = record.fireDate.flatMap { $0 > Date() ? $0 : nil }
        func show(_ value: Any?) -> String { value.map { "\($0)" } ?? "(null)" }
        return "<\(NSStringFromClass(type(of: self))): \(Unmanaged.passUnretained(self).toOpaque())>{fire date = \(show(record.fireDate)), time zone = \(show(record.timeZone)), repeat interval = \(record.repeatInterval.rawValue), next fire date = \(show(next)), user info = \(show(record.userInfo))}"
    }
}
