import Foundation
import UserNotifications

// Notifications over a mock platform library, against a build of this framework.

func check(_ condition: Bool, _ what: String, line: UInt = #line) { precondition(condition, "\(what) (line \(line))") }

/// Runs the main queue until the condition holds.
func wait(_ what: String, line: UInt = #line, until condition: () -> Bool) {
    let end = Date(timeIntervalSinceNow: 20)
    while !condition(), end.timeIntervalSinceNow > 0 { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.02)) }
    check(condition(), what, line: line)
}

/// What a call answers.
func answer<T>(line: UInt = #line, _ call: (@escaping (T) -> Void) -> Void) -> T {
    var result: T?
    let lock = NSLock()
    call { value in lock.withLock { result = value } }
    wait("an answer", line: line) { lock.withLock { result != nil } }
    return result!
}
func code(_ error: Error?) -> Int { (error as NSError?)?.code ?? 0 }

func archived<T: NSObject & NSSecureCoding>(_ object: T) -> T {
    let data = try! NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
    return try! NSKeyedUnarchiver.unarchivedObject(ofClass: T.self, from: data)!
}

func contents() {
    let content = UNMutableNotificationContent()
    check(content.value(forKey: "title") == nil && content.categoryIdentifier == "" && content.threadIdentifier == "" && content.userInfo.isEmpty, "a new content")
    check(content.attachments.isEmpty && content.badge == nil && content.sound == nil && content.interruptionLevel == .active, "with nothing")
    content.title = "T"
    content.userInfo = ["a": [1]]
    content.sound = .default
    content.relevanceScore = 5
    check(content.relevanceScore == 1, "the greatest score")
    let copy = content.copy() as! UNNotificationContent
    check(type(of: copy) == UNNotificationContent.self && copy.title == "T" && copy != content && copy == content.copy() as! NSObject, "a copy")
    content.title = "U"
    check(copy.title == "T" && (copy.mutableCopy() as! UNMutableNotificationContent).title == "T", "a content of its own")
    check(archived(copy) == copy && archived(content) == content, "archives")
    check(NSString.localizedUserNotificationString(forKey: "%@ has 100%% %2$@", arguments: ["A", "B"]) == "A has 100% B", "a text")
}

func triggers() {
    let interval = UNTimeIntervalNotificationTrigger(timeInterval: 100, repeats: false)
    check(abs(interval.nextTriggerDate()!.timeIntervalSinceNow - 100) < 1 && archived(interval) == interval, "an interval")
    Thread.sleep(forTimeInterval: 0.2)
    check(interval.nextTriggerDate()!.timeIntervalSinceNow > 99.9, "from now")
    let calendar = UNCalendarNotificationTrigger(dateMatching: DateComponents(hour: 8), repeats: true)
    check(Calendar.current.component(.hour, from: calendar.nextTriggerDate()!) == 8 && calendar.repeats && archived(calendar) == calendar, "an hour")
    check(UNCalendarNotificationTrigger(dateMatching: DateComponents(year: 2001), repeats: false).nextTriggerDate() == nil, "a past year")
}

func attachments() {
    let attachment = try! UNNotificationAttachment(identifier: "x", url: URL(fileURLWithPath: "/none.png"))
    check(attachment.type == "public.png" && attachment.identifier == "x" && archived(attachment) == attachment, "a picture")
    do {
        _ = try UNNotificationAttachment(identifier: "x", url: URL(fileURLWithPath: "/none.txt"))
        check(false, "a text")
    } catch { check(code(error) == UNError.Code.attachmentUnrecognizedType.rawValue, "no text") }
}

func categories() {
    let reply = UNTextInputNotificationAction(identifier: "reply", title: "Reply", options: [], textInputButtonTitle: "Send", textInputPlaceholder: "…")
    let open = UNNotificationAction(identifier: "open", title: "Open", options: .foreground)
    check(archived(reply).textInputButtonTitle == "Send" && archived(open) == open && open.icon == nil, "actions")
    let category = UNNotificationCategory(identifier: "c", actions: [reply, open], intentIdentifiers: [], options: [])
    check(category.hiddenPreviewsBodyPlaceholder == "" && archived(category) == category, "a category")
    check(UNNotificationSound.default == UNNotificationSound.default && UNNotificationSound(named: .init("a")) != UNNotificationSound.default, "sounds")
    UNUserNotificationCenter.current().setNotificationCategories([category])
    check(answer(UNUserNotificationCenter.current().getNotificationCategories) == [category], "the center's")
}

let mock = dlopen(ProcessInfo.processInfo.environment["TKP_PLATFORM_LIBRARY"]!, RTLD_NOW)
/// The last notification that the desktop showed or closed.
func shown() -> String {
    typealias Function = @convention(c) (UnsafeMutablePointer<CChar>, Int) -> Void
    var text = [CChar](repeating: 0, count: 512)
    unsafeBitCast(dlsym(mock, "mockShown"), to: Function.self)(&text, text.count)
    return String(cString: text)
}
func choose(_ identifier: String, _ action: String?) {
    unsafeBitCast(dlsym(mock, "mockChoose"), to: (@convention(c) (UnsafePointer<CChar>, UnsafePointer<CChar>?) -> Void).self)(identifier, action)
}

final class Delegate: NSObject, UNUserNotificationCenterDelegate {
    var options: UNNotificationPresentationOptions = []
    var log: [String] = []
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        check(Thread.isMainThread, "the main thread")
        log.append("present \(notification.request.identifier)")
        completionHandler(options)
    }
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        log.append("\(response.actionIdentifier) \(response.notification.request.identifier) \(response is UNTextInputNotificationResponse)")
        completionHandler()
    }
}

func center() {
    let center = UNUserNotificationCenter.current(), delegate = Delegate()
    check(center === UNUserNotificationCenter.current() && center.delegate == nil, "one center")
    center.delegate = delegate

    let content = UNMutableNotificationContent()
    content.title = "Title"
    content.subtitle = "Sub"
    content.body = "Body"
    content.categoryIdentifier = "c"
    func add(_ identifier: String, _ trigger: UNNotificationTrigger? = nil) -> Int {
        code(answer { center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger), withCompletionHandler: $0) } as Error?)
    }

    check(answer(center.getNotificationSettings).authorizationStatus == .notDetermined && add("early") == 1, "not asked yet")
    check(answer { done in center.requestAuthorization(options: .alert) { allowed, error in done(allowed && error == nil) } }, "allowed")
    let settings = answer(center.getNotificationSettings)
    check(settings.authorizationStatus == .authorized && settings.alertSetting == .enabled, "settings")
    check(center.value(forKey: "notificationSettings") as? UNNotificationSettings == settings, "the settings at once")

    check(add("hidden") == 0, "a request")
    wait("the delegate") { delegate.log == ["present hidden"] }
    check(answer(center.getDeliveredNotifications).isEmpty && shown() == "", "nothing shown")

    delegate.options = .banner
    check(add("a", UNTimeIntervalNotificationTrigger(timeInterval: 0.1, repeats: false)) == 0, "a request for later")
    wait("the desktop") { shown() == "a|Title|Sub\nBody|reply|Reply|open|Open" }
    check(answer(center.getDeliveredNotifications).map(\.request.identifier) == ["a"], "it was delivered")
    choose("a", "reply")
    wait("the response") { delegate.log.last == "reply a true" }
    check(answer(center.getDeliveredNotifications).isEmpty, "it went")

    center.delegate = nil
    check(add("b") == 0, "without a delegate")
    wait("the desktop") { shown().hasPrefix("b|") }
    center.delegate = delegate
    choose("b", nil)
    wait("the response") { delegate.log.last == "\(UNNotificationDefaultActionIdentifier) b false" }

    check(add("d") == 0, "one to remove")
    wait("the desktop") { shown().hasPrefix("d|") }
    center.removeDeliveredNotifications(withIdentifiers: ["d"])
    wait("the desktop") { shown() == "closed d" }

    let later = UNTimeIntervalNotificationTrigger(timeInterval: 60, repeats: true)
    check(add("p", later) == 0 && add("q", later) == 0, "pending ones")
    check(add("r", UNCalendarNotificationTrigger(dateMatching: DateComponents(year: 2001), repeats: false)) == UNError.Code.notificationInvalidNoDate.rawValue, "no date")
    center.removePendingNotificationRequests(withIdentifiers: ["p"])
    check(answer(center.getPendingNotificationRequests).map(\.identifier) == ["q"], "one is left")
    center.removeAllPendingNotificationRequests()
    check(answer(center.getPendingNotificationRequests).isEmpty, "none is left")
    check(code(answer { center.setBadgeCount(1, withCompletionHandler: $0) } as Error?) == 0, "a badge")
}

for test in [contents, triggers, attachments, categories, center] { test() }
print("UserNotifications tests passed")
