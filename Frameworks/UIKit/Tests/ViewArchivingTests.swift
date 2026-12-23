import Foundation
import UIKit

// A view written to and read from an archive. The keys, which values the
// system writes and how it reads each one were recorded from the system's
// UIKit on Mac Catalyst 27.0, with the coders below: one that keeps what it is
// given, and one that answers from a table.

/// A keyed coder that keeps what is written to it.
private final class RecordingCoder: NSCoder {
    var values: [String: Any] = [:]
    override var allowsKeyedCoding: Bool { true }
    override func encode(_ object: Any?, forKey key: String) { values[key] = object }
    override func encodeConditionalObject(_ object: Any?, forKey key: String) { values[key] = object }
    override func encode(_ value: Bool, forKey key: String) { values[key] = value }
    override func encode(_ value: Int, forKey key: String) { values[key] = value }
    override func encode(_ value: Int32, forKey key: String) { values[key] = Int(value) }
    override func encode(_ value: Int64, forKey key: String) { values[key] = Int(value) }
    override func encode(_ value: Float, forKey key: String) { values[key] = Double(value) }
    override func encode(_ value: Double, forKey key: String) { values[key] = value }
}

/// A keyed coder that answers from a table, and notes the keys it is asked for.
private final class TableCoder: NSCoder {
    var values: [String: Any]
    var asked: [String] = []
    init(_ values: [String: Any]) { self.values = values }
    override var allowsKeyedCoding: Bool { true }
    override func containsValue(forKey key: String) -> Bool { asked.append(key); return values[key] != nil }
    override func decodeObject(forKey key: String) -> Any? { asked.append(key); return values[key] }
    override func __decodeObject(ofClasses classes: Set<AnyHashable>?, forKey key: String) -> Any? { asked.append(key); return values[key] }
    override func decodeBool(forKey key: String) -> Bool { asked.append(key); return (values[key] as? Bool) ?? false }
    override func decodeInteger(forKey key: String) -> Int { asked.append(key); return (values[key] as? Int) ?? 0 }
    override func decodeInt32(forKey key: String) -> Int32 { asked.append(key); return Int32((values[key] as? Int) ?? 0) }
    override func decodeInt64(forKey key: String) -> Int64 { asked.append(key); return Int64((values[key] as? Int) ?? 0) }
    override func decodeFloat(forKey key: String) -> Float { asked.append(key); return Float((values[key] as? Double) ?? 0) }
    override func decodeDouble(forKey key: String) -> Double { asked.append(key); return (values[key] as? Double) ?? 0 }
    override func decodeBytes(forKey key: String, returnedLength lengthp: UnsafeMutablePointer<Int>?) -> UnsafePointer<UInt8>? {
        asked.append(key)
        lengthp?.pointee = 0
        return nil
    }
    override var systemVersion: UInt32 { 2000 }
    override func version(forClassName className: String) -> Int { 0 }
}

func runViewArchivingTests() {
    // What a plain view writes.
    let plain = RecordingCoder()
    UIView(frame: CGRect(x: 1, y: 2, width: 3, height: 4)).encode(with: plain)
    check(plain.values["UIBounds"] as? String == "{{0, 0}, {3, 4}}" && plain.values["UICenter"] as? String == "{2.5, 4}", "a view's bounds and center are written as text")
    check(plain.values["UIOpaque"] as? Bool == true && plain.values["UIAutoresizeSubviews"] as? Bool == true, "a new view is written opaque, resizing its subviews")
    check(plain.values["UIViewSemanticContentAttribute"] as? Int == 0, "the semantic content attribute is always written")
    for key in ["UIAlpha", "UIHidden", "UITag", "UITransform", "UISubviews", "UIBackgroundColor", "UIClipsToBounds", "UIContentMode", "UIAutoresizingMask", "UIUserInteractionDisabled", "UIMultipleTouchEnabled", "UIViewContentHuggingPriority", "UIViewLayoutMargins", "UIViewDoesNotTranslateAutoresizingMaskIntoConstraints", "UIRestorationIdentifier", "UIFrame"] {
        check(plain.values[key] == nil, "a plain view leaves \(key) out")
    }

    // What a changed view writes.
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
    let subview = UIView()
    view.addSubview(subview)
    view.tag = 7
    view.alpha = 0.25
    view.isHidden = true
    view.clipsToBounds = true
    view.isOpaque = false
    view.contentMode = .center
    view.autoresizingMask = [.flexibleWidth]
    view.autoresizesSubviews = false
    view.isUserInteractionEnabled = false
    view.isMultipleTouchEnabled = true
    view.isExclusiveTouch = true
    view.backgroundColor = .red
    view.transform = CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: 5, ty: 0)
    view.translatesAutoresizingMaskIntoConstraints = false
    view.setContentHuggingPriority(UILayoutPriority(100), for: .horizontal)
    view.setContentCompressionResistancePriority(UILayoutPriority(300), for: .vertical)
    view.layoutMargins = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    view.preservesSuperviewLayoutMargins = true
    view.insetsLayoutMarginsFromSafeArea = false
    let changed = RecordingCoder()
    view.encode(with: changed)
    let v = changed.values
    check(v["UITag"] as? Int == 7 && (v["UIAlpha"] as? Double) == 0.25, "the tag and alpha are written")
    check(v["UIHidden"] as? Bool == true && v["UIClipsToBounds"] as? Bool == true && v["UIOpaque"] == nil, "hidden, clipping and not opaque")
    check(v["UIContentMode"] as? Int == 4 && v["UIAutoresizingMask"] as? Int == 2 && v["UIAutoresizeSubviews"] == nil, "the content mode and resizing")
    check(v["UIUserInteractionDisabled"] as? Bool == true && v["UIMultipleTouchEnabled"] as? Bool == true && v["UIExclusiveTouch"] as? Bool == true, "the touch values")
    check((v["UISubviews"] as? [UIView])?.first === subview, "the subviews are written")
    check(v["UIBackgroundColor"] is UIColor, "the background color is written")
    check(v["UITransform"] as? String == "[1, 0, 0, 1, 5, 0]", "a transform that is not the identity is written as text")
    check(v["UIViewDoesNotTranslateAutoresizingMaskIntoConstraints"] as? Bool == true, "constraint-only layout is written")
    check(v["UIViewContentHuggingPriority"] as? String == "{100, 250}" && v["UIViewContentCompressionResistancePriority"] as? String == "{750, 300}", "priorities are written per axis as a size")
    check(v["UIViewLayoutMargins"] as? String == "{1, 2, 3, 4}", "the margins are written as text")
    check(v["UIViewPreservesSuperviewMargins"] as? Bool == true && v["UIViewPreservesSpecificSuperviewMargins"] as? Int == 15, "preserving the superview's margins is written for all four edges")
    check(v["UIViewInsetsLayoutMarginsFromSafeArea"] as? Int == 0, "not insetting the margins from the safe area is written")

    // Reading: a frame wins over bounds and center.
    let framed = TableCoder(["UIFrame": "{{1, 2}, {30, 40}}", "UIBounds": "{{0, 0}, {5, 5}}", "UICenter": "{0, 0}"])
    let fromFrame = UIView(coder: framed)!
    check(fromFrame.frame == CGRect(x: 1, y: 2, width: 30, height: 40), "a view is placed by its archived frame")
    check(!framed.asked.contains("UIBounds"), "with a frame, the bounds are not read")

    // Reading: an empty archive's defaults.
    let empty = TableCoder([:])
    let blank = UIView(coder: empty)!
    check(blank.frame == .zero && blank.alpha == 1 && !blank.isHidden && blank.tag == 0, "an empty archive makes an empty, visible view")
    check(!blank.isOpaque && !blank.autoresizesSubviews && blank.isUserInteractionEnabled && blank.translatesAutoresizingMaskIntoConstraints, "an empty archive's flags")
    check(blank.contentHuggingPriority(for: .horizontal).rawValue == 250 && blank.contentCompressionResistancePriority(for: .vertical).rawValue == 750, "an empty archive keeps the default priorities")
    check(UIEdgeInsetsEqualToEdgeInsets(blank.layoutMargins, UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)) && !blank.preservesSuperviewLayoutMargins, "an empty archive keeps the default margins and does not preserve the superview's")
    for key in ["UIFrame", "UIBounds", "UICenter", "UITransform", "UISubviews", "UIOpaque", "UIHidden", "UITag", "UIAlpha", "UIContentMode", "UIClipsToBounds", "UIViewAutolayoutConstraints", "UIViewLayoutGuides", "UIViewContentHuggingPriority", "UIViewLayoutMargins", "UIRestorationIdentifier", "UIViewSemanticContentAttribute"] {
        check(empty.asked.contains(key), "reading a view asks for \(key)")
    }

    // Reading: archived values.
    let child = UIView()
    let full = TableCoder([
        "UIBounds": "{{0, 0}, {30, 40}}", "UICenter": "{15, 20}", "UISubviews": [child],
        "UIOpaque": true, "UIHidden": true, "UITag": 5, "UIAlpha": 0.25, "UIContentMode": 4,
        "UIClipsToBounds": true, "UIUserInteractionDisabled": true, "UIAutoresizeSubviews": true, "UIAutoresizingMask": 18,
        "UIViewDoesNotTranslateAutoresizingMaskIntoConstraints": true,
        "UIViewContentHuggingPriority": "{100, 200}", "UIViewContentCompressionResistancePriority": "{300, 400}",
        "UIViewLayoutMargins": "{1, 2, 3, 4}", "UIViewPreservesSpecificSuperviewMargins": 15, "UIViewInsetsLayoutMarginsFromSafeArea": 0,
    ])
    let read = UIView(coder: full)!
    check(read.frame == CGRect(x: 0, y: 0, width: 30, height: 40) && read.subviews.first === child && child.superview === read, "bounds, center and subviews are read")
    check(read.isOpaque && read.isHidden && read.tag == 5 && read.alpha == 0.25 && read.contentMode == .center && read.clipsToBounds, "appearance values are read")
    check(!read.isUserInteractionEnabled && read.autoresizesSubviews && read.autoresizingMask == [.flexibleWidth, .flexibleHeight], "touch and resizing values are read")
    check(!read.translatesAutoresizingMaskIntoConstraints, "constraint-only layout is read")
    check(read.contentHuggingPriority(for: .horizontal).rawValue == 100 && read.contentHuggingPriority(for: .vertical).rawValue == 200, "hugging priorities are read")
    check(read.contentCompressionResistancePriority(for: .horizontal).rawValue == 300 && read.contentCompressionResistancePriority(for: .vertical).rawValue == 400, "compression priorities are read")
    check(UIEdgeInsetsEqualToEdgeInsets(read.layoutMargins, UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)), "margins are read")
    check(read.preservesSuperviewLayoutMargins && !read.insetsLayoutMarginsFromSafeArea, "margin flags are read")
}
