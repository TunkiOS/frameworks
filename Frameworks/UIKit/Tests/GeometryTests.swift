import Foundation
import UIKit

// The text forms of geometry values, the zero and infinite values, and the
// constants UIKit exports. Expected strings and values were recorded from the
// system's library on Mac Catalyst (Darwin 27.0).

private func same(_ a: UIEdgeInsets, _ b: UIEdgeInsets) -> Bool { UIEdgeInsetsEqualToEdgeInsets(a, b) }
private func same(_ a: UIOffset, _ b: UIOffset) -> Bool { UIOffsetEqualToOffset(a, b) }
private func same(_ a: NSDirectionalEdgeInsets, _ b: NSDirectionalEdgeInsets) -> Bool {
    a.top == b.top && a.leading == b.leading && a.bottom == b.bottom && a.trailing == b.trailing
}

func runGeometryTests() {
    check(NSCoder.string(for: CGPoint(x: 1.5, y: -2)) == "{1.5, -2}", "a point as text")
    check(NSCoder.string(for: CGRect(x: 1, y: 2, width: 3.25, height: 1e10)) == "{{1, 2}, {3.25, 10000000000}}", "a rectangle as text")
    check(NSCoder.string(for: CGAffineTransform(a: 1, b: 2, c: 3, d: 4, tx: 5.5, ty: 6)) == "[1, 2, 3, 4, 5.5, 6]", "a transform as text")
    check(NSCoder.string(for: CGVector(dx: 1, dy: 2)) == "{1, 2}", "a vector as text")
    check(NSCoder.string(for: UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)) == "{1, 2, 3, 4}", "insets as text")
    check(NSCoder.string(for: UIOffset(horizontal: 1, vertical: 2)) == "{1, 2}", "an offset as text")
    check(NSCoder.string(for: NSDirectionalEdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4)) == "{1, 2, 3, 4}", "directional insets as text")
    check(NSCoder.string(for: CGPoint(x: 1.0 / 3, y: 1e-7)) == "{0.33333333333333331, 9.9999999999999995e-08}", "17 significant digits")
    check(NSCoder.string(for: CGSize(width: Double.nan, height: Double.infinity)) == "{nan, inf}", "not a number and infinity")

    check(NSCoder.cgPoint(for: "{1, 2}") == CGPoint(x: 1, y: 2), "a point from text")
    check(NSCoder.cgPoint(for: "  { 1 ,\n2}") == CGPoint(x: 1, y: 2), "whitespace is ignored")
    check(NSCoder.cgPoint(for: "{1,2,3}") == CGPoint(x: 1, y: 2), "extra numbers are ignored")
    check(NSCoder.cgPoint(for: "[1,2}") == CGPoint(x: 1, y: 2), "either bracket opens and closes")
    check(NSCoder.cgPoint(for: "{-1,+2}") == CGPoint(x: -1, y: 2) && NSCoder.cgPoint(for: "{.5,2.}") == CGPoint(x: 0.5, y: 2), "signs and bare decimals")
    check(NSCoder.cgPoint(for: "{1.5e2, -3}") == CGPoint(x: 150, y: -3), "an exponent")
    check(NSCoder.cgPoint(for: "{0x10, 2}") == CGPoint(x: 0, y: 2) && NSCoder.cgPoint(for: "{a,b}") == .zero, "text that is not decimal reads as zero")
    for bad in ["", "1 2", "{1}", "{1, 2", "{1 2}", "{1;2}"] {
        check(NSCoder.cgPoint(for: bad) == .zero, "'\(bad)' is not a point")
    }
    check(NSCoder.cgSize(for: "{3, 4}") == CGSize(width: 3, height: 4), "a size from text")
    check(NSCoder.cgVector(for: "{3, 4}") == CGVector(dx: 3, dy: 4), "a vector from text")
    check(NSCoder.cgRect(for: "{{1,2},{3,4}}x") == CGRect(x: 1, y: 2, width: 3, height: 4), "a rectangle from text, with trailing text")
    check(NSCoder.cgRect(for: "{{1,2}, {3,4}}") == CGRect(x: 1, y: 2, width: 3, height: 4), "a space between the halves")
    check(NSCoder.cgRect(for: "{1,2,3,4}") == .zero && NSCoder.cgRect(for: "{{1, 2}, {3, 4}") == .zero && NSCoder.cgRect(for: "{1, 2}") == .zero, "a rectangle needs both halves and the outer braces")
    check(NSCoder.cgAffineTransform(for: "[1,2,3,4,5,6]") == CGAffineTransform(a: 1, b: 2, c: 3, d: 4, tx: 5, ty: 6), "a transform from text")
    check(NSCoder.cgAffineTransform(for: "{1,2,3,4,5,6,7}") == CGAffineTransform(a: 1, b: 2, c: 3, d: 4, tx: 5, ty: 6), "a transform in braces")
    check(NSCoder.cgAffineTransform(for: "{1,2,3,4}") == .identity && NSCoder.cgAffineTransform(for: "x") == .identity, "a bad transform is the identity")
    check(same(NSCoder.uiEdgeInsets(for: "{1,2,3,4}"), UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)), "insets from text")
    check(same(NSCoder.uiEdgeInsets(for: "{1,2,3}"), UIEdgeInsets.zero), "three numbers are not insets")
    check(same(NSCoder.nsDirectionalEdgeInsets(for: "{1,2,3,4}"), NSDirectionalEdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4)), "directional insets from text")
    check(same(NSCoder.uiOffset(for: "{1,2}"), UIOffset(horizontal: 1, vertical: 2)), "an offset from text")

    check(same(UIEdgeInsets.zero, UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)), "zero insets")
    check(same(UIOffset.zero, UIOffset(horizontal: 0, vertical: 0)), "the zero offset")
    check(UIFloatRange.infinite.isInfinite && !UIFloatRange.zero.isInfinite, "the infinite range")
    check(UIFloatRange.infinite.minimum == -Double.infinity && UIFloatRange.infinite.maximum == Double.infinity, "its ends")

    check(UIWindow.Level.normal.rawValue == 0 && UIWindow.Level.alert.rawValue == 2000 && UIWindow.Level.statusBar.rawValue == 1000, "window levels")
    check(UIFont.Weight.regular.rawValue == 0 && abs(UIFont.Weight.bold.rawValue - 0.4) < 1e-6 && abs(UIFont.Weight.ultraLight.rawValue + 0.8) < 1e-6, "font weights")
    check(UIView.noIntrinsicMetric == -1 && UITableView.automaticDimension == -1, "automatic dimensions")
    check(UIScrollView.DecelerationRate.normal.rawValue == 0.998 && UIScrollView.DecelerationRate.fast.rawValue == 0.99, "deceleration rates")
    check(UIResponder.keyboardAnimationDurationUserInfoKey == "UIKeyboardAnimationDurationUserInfoKey", "a notification key")
    check(UIScreen.didConnectNotification.rawValue == "UIScreenDidConnectNotification", "a notification name")
    check(UIPasteboard.typeListURL as? [String] == ["public.url"], "pasteboard type lists")
    check(UIAccessibility.Notification.screenChanged.rawValue == 1000 && UIAccessibility.Notification.announcement.rawValue == 1008, "accessibility notification codes")
}
