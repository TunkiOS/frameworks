import Foundation
import UIKit

// A segmented control's images and offsets per bar metrics. The values were
// observed on the system's UIKit on Mac Catalyst 27.0.

func runSegmentedAppearanceTests() {
    let control = UISegmentedControl(items: ["a", "b"])
    check(control.backgroundImage(for: .normal, barMetrics: .default) == nil, "no background image at first")
    check(control.contentPositionAdjustment(forSegmentType: .left, barMetrics: .default) == .zero, "no adjustment at first")
    let image = UIImage()
    control.setBackgroundImage(image, for: .selected, barMetrics: .compact)
    check(control.backgroundImage(for: .selected, barMetrics: .compact) === image, "a background image is kept for its state and metrics")
    check(control.backgroundImage(for: .selected, barMetrics: .default) == nil, "and not for other metrics")
    control.setDividerImage(image, forLeftSegmentState: .normal, rightSegmentState: .selected, barMetrics: .default)
    check(control.dividerImage(forLeftSegmentState: .normal, rightSegmentState: .selected, barMetrics: .default) === image, "a divider image")
    check(control.dividerImage(forLeftSegmentState: .selected, rightSegmentState: .normal, barMetrics: .default) == nil, "for its pair of states")
    control.setContentPositionAdjustment(UIOffset(horizontal: 2, vertical: 3), forSegmentType: .center, barMetrics: .default)
    check(control.contentPositionAdjustment(forSegmentType: .center, barMetrics: .default) == UIOffset(horizontal: 2, vertical: 3),
          "an adjustment for a kind of segment")
    check(control.contentPositionAdjustment(forSegmentType: .right, barMetrics: .default) == .zero, "not for other kinds")
}
