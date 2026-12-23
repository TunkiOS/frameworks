import Foundation
import ObjectiveC

// The user activity of responders, and user activities in item providers.

nonisolated(unsafe) private var userActivityKey: UInt8 = 0

@objc(UIResponderUserActivity) @implementation
extension UIResponder {
    /// Kept as an associated object, as responders have no storage of their own for it.
    @objc var userActivity: NSUserActivity? {
        get { objc_getAssociatedObject(self, &userActivityKey) as? NSUserActivity }
        set { objc_setAssociatedObject(self, &userActivityKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }

    @objc(updateUserActivityState:) func updateUserActivityState(_ activity: NSUserActivity) {}

    @objc(restoreUserActivityState:) func restoreUserActivityState(_ activity: NSUserActivity) {}
}

/// The type a user activity travels under.
private let userActivityType = "com.apple.uikit.useractivity"

/// The archive keys of an activity in an item provider.
private enum ActivityKey {
    static let type = "activityType"
    static let title = "title"
    static let userInfo = "userInfo"
    static let target = "targetContentIdentifier"
    static let url = "webpageURL"
    static let persistentIdentifier = "persistentIdentifier"
    static let keywords = "keywords"
    static let required = "requiredUserInfoKeys"
}

@objc(NSItemProvider) @implementation
extension NSUserActivity {
    @objc class var readableTypeIdentifiersForItemProvider: [String] { [userActivityType] }
    @objc class var writableTypeIdentifiersForItemProvider: [String] { [userActivityType] }

    /// An activity read back from the data `loadDataWithTypeIdentifier:` gives; nil for other data.
    @objc(objectWithItemProviderData:typeIdentifier:error:)
    class func object(withItemProviderData data: Data, typeIdentifier: String) throws -> Self {
        let classes: [AnyClass] = [NSDictionary.self, NSString.self, NSNumber.self, NSArray.self, NSSet.self, NSDate.self, NSData.self, NSURL.self]
        guard typeIdentifier == userActivityType,
              let table = try? NSKeyedUnarchiver.unarchivedObject(ofClasses: classes, from: data) as? [String: Any],
              let type = table[ActivityKey.type] as? String else {
            throw NSError(domain: NSCocoaErrorDomain, code: NSPropertyListReadCorruptError, userInfo: nil)
        }
        let made = self.init(activityType: type)
        made.title = table[ActivityKey.title] as? String
        made.userInfo = table[ActivityKey.userInfo] as? [AnyHashable: Any]
        made.targetContentIdentifier = table[ActivityKey.target] as? String
        made.webpageURL = table[ActivityKey.url] as? URL
        made.persistentIdentifier = table[ActivityKey.persistentIdentifier] as? String
        if let keywords = table[ActivityKey.keywords] as? Set<String> { made.keywords = keywords }
        made.requiredUserInfoKeys = table[ActivityKey.required] as? Set<String>
        return made
    }

    /// The activity's type, title, user info, target, web page, identifier
    /// and keywords, archived; it finishes before this returns.
    @objc(loadDataWithTypeIdentifier:forItemProviderCompletionHandler:)
    func loadData(withTypeIdentifier typeIdentifier: String, forItemProviderCompletionHandler completionHandler: @escaping @Sendable (Data?, (any Error)?) -> Void) -> Progress? {
        let progress = Progress(totalUnitCount: 1)
        var table: [String: Any] = [ActivityKey.type: activityType]
        table[ActivityKey.title] = title
        table[ActivityKey.userInfo] = userInfo
        table[ActivityKey.target] = targetContentIdentifier
        table[ActivityKey.url] = webpageURL
        table[ActivityKey.persistentIdentifier] = persistentIdentifier
        if !keywords.isEmpty { table[ActivityKey.keywords] = keywords }
        table[ActivityKey.required] = requiredUserInfoKeys
        do {
            let data = try NSKeyedArchiver.archivedData(withRootObject: table, requiringSecureCoding: true)
            progress.completedUnitCount = 1
            completionHandler(data, nil)
        } catch {
            completionHandler(nil, error)
        }
        return progress
    }
}
