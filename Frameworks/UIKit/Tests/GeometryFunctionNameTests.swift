import Foundation
import UIKit

// The Swift names of UIKit's C geometry and orientation helpers, and the
// header-only helpers Swift can still call. Expected values were recorded
// from the system's UIKit on Mac Catalyst 27.0 with the same calls; the
// names that Swift must not see are checked by
// Tests/Headers/GeometryFunctionNames.swift (Scripts/test-uikit-headers.sh).

private func testMakeFunctionsAsInitializers() {
    let insets = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    check(insets.top == 1 && insets.left == 2 && insets.bottom == 3 && insets.right == 4, "UIEdgeInsetsMake is UIEdgeInsets.init(top:left:bottom:right:)")
    let directional = NSDirectionalEdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4)
    check(directional.top == 1 && directional.leading == 2 && directional.bottom == 3 && directional.trailing == 4, "NSDirectionalEdgeInsetsMake is an initializer")
    let offset = UIOffset(horizontal: 1, vertical: 2)
    check(offset.horizontal == 1 && offset.vertical == 2, "UIOffsetMake is UIOffset.init(horizontal:vertical:)")
    let range = UIFloatRange(minimum: 1, maximum: 2)
    check(range.minimum == 1 && range.maximum == 2, "UIFloatRangeMake is UIFloatRange.init(minimum:maximum:)")
}

private func testInsetBy() {
    let square = CGRect(x: 0, y: 0, width: 10, height: 10)
    check(square.inset(by: UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)) == CGRect(x: 2, y: 1, width: 4, height: 6), "inset(by:) moves each side in")
    check(square.inset(by: UIEdgeInsets(top: -1, left: -2, bottom: -3, right: -4)) == CGRect(x: -2, y: -1, width: 16, height: 14), "a negative inset moves a side out")
    check(square.inset(by: .zero) == square, "no inset leaves the rectangle")
    // Plain arithmetic: nothing is standardized or clamped (as the system does).
    let tight = CGRect(x: 0, y: 0, width: 2, height: 2).inset(by: UIEdgeInsets(top: 3, left: 3, bottom: 3, right: 3))
    check(tight.origin == CGPoint(x: 3, y: 3) && tight.size == CGSize(width: -4, height: -4), "insets larger than the rectangle give a negative size")
    let flipped = CGRect(x: 0, y: 0, width: -10, height: -10).inset(by: UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4))
    check(flipped.origin == CGPoint(x: 2, y: 1) && flipped.size == CGSize(width: -16, height: -14), "a negative size is not standardized first")
    let null = CGRect.null.inset(by: UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4))
    check(null.origin.x == .infinity && null.origin.y == .infinity && null.size == CGSize(width: -6, height: -4), "the null rectangle is not special")
}

private func testOrientationGetters() {
    // rawValue: (isPortrait, isLandscape, isFlat, isValidInterfaceOrientation)
    let device: [(Int, Bool, Bool, Bool, Bool)] = [
        (0, false, false, false, false), (1, true, false, false, true), (2, true, false, false, true),
        (3, false, true, false, true), (4, false, true, false, true), (5, false, false, true, false),
        (6, false, false, true, false),
    ]
    for (raw, portrait, landscape, flat, valid) in device {
        let orientation = UIDeviceOrientation(rawValue: raw)!
        check(orientation.isPortrait == portrait && orientation.isLandscape == landscape && orientation.isFlat == flat
              && orientation.isValidInterfaceOrientation == valid, "device orientation \(raw)'s properties")
    }
    let interface: [(Int, Bool, Bool)] = [(0, false, false), (1, true, false), (2, true, false), (3, false, true), (4, false, true)]
    for (raw, portrait, landscape) in interface {
        let orientation = UIInterfaceOrientation(rawValue: raw)!
        check(orientation.isPortrait == portrait && orientation.isLandscape == landscape, "interface orientation \(raw)'s properties")
    }
}

private func testInfiniteRangeProperty() {
    check(UIFloatRange.infinite.isInfinite, "UIFloatRangeIsInfinite is UIFloatRange.isInfinite")
    check(!UIFloatRange.zero.isInfinite && !UIFloatRange(minimum: -.infinity, maximum: 1).isInfinite
          && !UIFloatRange(minimum: 1, maximum: .infinity).isInfinite, "a range with a finite end is not infinite")
    check(UIFloatRange(minimum: -.infinity, maximum: .infinity).isInfinite, "a range made from both infinities is")
}

private func testTextFormsOnCoder() {
    // The text forms are class members of NSCoder; GeometryTests covers their parsing.
    check(NSCoder.string(for: CGPoint(x: 1, y: 2)) == "{1, 2}" && NSCoder.cgPoint(for: "{1, 2}") == CGPoint(x: 1, y: 2), "points")
    check(NSCoder.string(for: CGVector(dx: 1, dy: 2)) == "{1, 2}" && NSCoder.cgVector(for: "{1, 2}") == CGVector(dx: 1, dy: 2), "vectors")
    check(NSCoder.string(for: CGSize(width: 1, height: 2)) == "{1, 2}" && NSCoder.cgSize(for: "{1, 2}") == CGSize(width: 1, height: 2), "sizes")
    check(NSCoder.string(for: CGRect(x: 1, y: 2, width: 3, height: 4)) == "{{1, 2}, {3, 4}}"
          && NSCoder.cgRect(for: "{{1, 2}, {3, 4}}") == CGRect(x: 1, y: 2, width: 3, height: 4), "rectangles")
    let transform = CGAffineTransform(a: 1, b: 2, c: 3, d: 4, tx: 5, ty: 6)
    check(NSCoder.string(for: transform) == "[1, 2, 3, 4, 5, 6]" && NSCoder.cgAffineTransform(for: "[1, 2, 3, 4, 5, 6]") == transform, "transforms")
    let insets = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    check(NSCoder.string(for: insets) == "{1, 2, 3, 4}" && NSCoder.uiEdgeInsets(for: "{1, 2, 3, 4}") == insets, "insets")
    let directional = NSDirectionalEdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4)
    check(NSCoder.string(for: directional) == "{1, 2, 3, 4}" && NSCoder.nsDirectionalEdgeInsets(for: "{1, 2, 3, 4}") == directional, "directional insets")
    let offset = UIOffset(horizontal: 1, vertical: 2)
    check(NSCoder.string(for: offset) == "{1, 2}" && NSCoder.uiOffset(for: "{1, 2}") == offset, "offsets")
}

private func testPrivateHelpers() {
    let a = NSDirectionalEdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4)
    check(__NSDirectionalEdgeInsetsEqualToDirectionalEdgeInsets(a, a), "directional insets equal themselves")
    for changed in [NSDirectionalEdgeInsets(top: 0, leading: 2, bottom: 3, trailing: 4), NSDirectionalEdgeInsets(top: 1, leading: 0, bottom: 3, trailing: 4),
                    NSDirectionalEdgeInsets(top: 1, leading: 2, bottom: 0, trailing: 4), NSDirectionalEdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 0)] {
        check(!__NSDirectionalEdgeInsetsEqualToDirectionalEdgeInsets(a, changed), "directional insets differ in \(changed)")
    }
    check(__UIEdgeInsetsEqualToEdgeInsets(UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4), UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)), "the C insets equality, under its private name")
    let position = __UIPointerAccessoryPositionMake(5, 0.5)
    check(position.offset == 5 && position.angle == 0.5, "the C pointer accessory position, under its private name")
}

private func testDrawingOptionCase() {
    guard #available(iOS 26.0, *) else { return }
    let options: NSStringDrawingOptions = [.usesLineFragmentOrigin, .optionsResolvesNaturalAlignmentWithBaseWritingDirection]
    check(options.rawValue == 513, "the natural alignment option is a case of NSStringDrawingOptions, 1 << 9")
}

@MainActor private func testInterfaceIdiomFunction() {
    // The system answers 1 (pad) for both on Mac Catalyst 27.0.
    check(UI_USER_INTERFACE_IDIOM() == UIDevice.current.userInterfaceIdiom, "UI_USER_INTERFACE_IDIOM() is the device's idiom")
}

@MainActor func runGeometryFunctionNameTests() {
    testMakeFunctionsAsInitializers()
    testInsetBy()
    testOrientationGetters()
    testInfiniteRangeProperty()
    testTextFormsOnCoder()
    testPrivateHelpers()
    testDrawingOptionCase()
    testInterfaceIdiomFunction()
}
