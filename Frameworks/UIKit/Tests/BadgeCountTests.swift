import Foundation
import ObjectiveC
import UIKit

// A bar button item's badge takes its count as a signed number, although the header declares
// NSUInteger: the method's type encoding says so, a negative count is shown as one, and the text
// is written for the locale. Recorded from the system's UIKit on Mac Catalyst 27.0, and this file
// passes against it as well as ours.

@MainActor func runBadgeCountTests() {
    guard #available(iOS 26.0, macCatalyst 26.0, *), let badgeClass = NSClassFromString("UIBarButtonItemBadge") else { return }
    let selector = NSSelectorFromString("badgeWithCount:")
    guard let method = class_getClassMethod(badgeClass, selector) else {
        check(false, "the badge class makes a badge with a count")
        return
    }
    let encoding = String(cString: method_getTypeEncoding(method)!)
    check(encoding == "@24@0:8q16", "badgeWithCount: takes a signed count: \(encoding)")
    for (name, expected) in [("badgeWithString:", "@24@0:8@16"), ("indicatorBadge", "@16@0:8")] {
        let found = class_getClassMethod(badgeClass, NSSelectorFromString(name)).map { String(cString: method_getTypeEncoding($0)!) }
        check(found == expected, "\(name)'s encoding: \(found ?? "none")")
    }

    typealias Maker = @convention(c) (AnyClass, Selector, Int) -> NSObject
    let make = unsafeBitCast(method_getImplementation(method), to: Maker.self)
    func text(_ count: Int) -> String? { make(badgeClass, selector, count).value(forKey: "stringValue") as? String }
    func local(_ count: Int) -> String { NumberFormatter.localizedString(from: NSNumber(value: count), number: .decimal) }
    check(text(0) == "0" && text(5) == "5" && text(999) == "999", "small counts: \(String(describing: text(999)))")
    check(text(-1) == local(-1) && text(-1)?.contains("1") == true && text(-1) != "1", "the largest unsigned number is minus one: \(String(describing: text(-1)))")
    check(text(1000) == local(1000) && text(1_234_567) == local(1_234_567), "a count is written for the locale: \(String(describing: text(1000)))")
    check(text(-1000) == local(-1000), "a negative count is written for the locale: \(String(describing: text(-1000)))")
    check(text(.max) == local(.max) && text(.min) == local(.min), "the largest and smallest counts: \(String(describing: text(.min)))")

    // Swift's badge keeps a negative count through the item.
    let item = UIBarButtonItem()
    item.badge = .count(-5)
    check(item.badge?.stringValue == (-5).formatted() && item.badge == .count(-5), "a negative count is kept: \(String(describing: item.badge?.stringValue))")
    check((item.value(forKey: "badge") as? NSObject)?.value(forKey: "stringValue") as? String == local(-5), "the item's Objective-C badge shows it")
    item.badge = .count(1500)
    check(item.badge?.stringValue == 1500.formatted() && (item.value(forKey: "badge") as? NSObject)?.value(forKey: "stringValue") as? String == local(1500),
          "a count with a thousands separator")

    // A copy shows the same.
    let copy = make(badgeClass, selector, -7).copy() as? NSObject
    check(copy?.value(forKey: "stringValue") as? String == local(-7), "a copy of a negative count")
}
