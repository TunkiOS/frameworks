import Foundation
import UIKit

// The stored fields of the arrangement values, which the SDK declares as stored properties and
// which reflection therefore lists by their public names. Arrangements are iOS 27.1 API, which the
// reference machine (Mac Catalyst 27.0) does not run, so this follows the SDK's declarations.
// The values' storage is this framework's own and needs nothing of a 27.1 system, so the checks
// run wherever the UIKit that is loaded has the arrangement classes, whatever the system's
// version: they sit in a class the Objective-C runtime finds by name, which a program built for
// an earlier system can reach without an availability check.

/// The labels of a value's reflected children, in order.
private func labels(_ value: Any) -> [String] {
    Mirror(reflecting: value).children.map { $0.label ?? "" }
}

/// The checks of the arrangement values' storage.
@available(iOS 27.1, macCatalyst 27.1, *)
@objc(UIKitTestsArrangementStorageChecks) private final class ArrangementStorageChecks: NSObject {
    /// Runs every check; called on the main thread, by name.
    @objc static func run() {
        MainActor.assumeIsolated { checkStorage() }
    }

    @MainActor private static func checkStorage() {
        // An overlay place's properties: the edge, leading until set.
        var overlay = UIOverlayArrangement().defaultViewProperties
        check(labels(overlay) == ["edge"], "overlay view properties' reflected fields: \(labels(overlay))")
        check(overlay.edge == .leading, "an overlay place starts at the leading edge")
        overlay.edge = .bottom
        check(overlay.edge == .bottom && String(describing: overlay).hasPrefix("ViewProperties(edge: "), "a set edge is kept and printed by name")

        // A range: the smallest, preferred and largest sizes, in that order.
        var range = UISplitArrangement.DimensionRange()
        check(labels(range) == ["minimum", "preferred", "maximum"], "a dimension range's reflected fields: \(labels(range))")
        check(range.minimum == .automatic && range.preferred == .automatic && range.maximum == .automatic, "a range starts automatic")
        check(range == UISplitArrangement.DimensionRange() && range.hashValue == UISplitArrangement.DimensionRange().hashValue,
              "equal ranges compare and hash alike")
        range.minimum = .absolute(100)
        range.preferred = .fractional(0.5)
        range.maximum = .intrinsic
        check(range.minimum == .absolute(100) && range.preferred == .fractional(0.5) && range.maximum == .intrinsic, "each size is kept apart")
        check(range != UISplitArrangement.DimensionRange(), "a changed range differs")
        var same = UISplitArrangement.DimensionRange()
        same.minimum = .absolute(100)
        same.preferred = .fractional(0.5)
        check(same != range, "ranges differing in one size differ")
        same.maximum = .intrinsic
        check(same == range && same.hashValue == range.hashValue && Set([same, range]).count == 1, "ranges with the same sizes are one in a set")
        var swapped = UISplitArrangement.DimensionRange()
        swapped.minimum = .fractional(0.5)
        swapped.preferred = .absolute(100)
        swapped.maximum = .intrinsic
        check(swapped != range, "the same sizes in other places differ")

        // A split place's properties: the two ranges, then the priority.
        var split = UISplitArrangement().defaultViewProperties
        check(labels(split) == ["width", "height", "layoutPriority"], "split view properties' reflected fields: \(labels(split))")
        check(split.width == UISplitArrangement.DimensionRange() && split.height == UISplitArrangement.DimensionRange() && split.layoutPriority == 0,
              "a split place starts with automatic ranges and no priority")
        split.width = range
        split.layoutPriority = 2
        check(split.width == range && split.height == UISplitArrangement.DimensionRange() && split.layoutPriority == 2, "each property is kept apart")
    }
}

@MainActor func runArrangementStorageTests() {
    // A UIKit without the arrangement classes (the system's, before 27.1) has none of these values.
    guard NSClassFromString("UISplitArrangement") != nil, NSClassFromString("UIOverlayArrangement") != nil else { return }
    guard let checks = NSClassFromString("UIKitTestsArrangementStorageChecks") as? NSObject.Type,
          checks.responds(to: NSSelectorFromString("run")) else {
        check(false, "the arrangement storage checks are found by name")
        return
    }
    _ = checks.perform(NSSelectorFromString("run"))
}
