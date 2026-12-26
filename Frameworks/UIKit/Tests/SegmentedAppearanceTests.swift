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

@MainActor func runSegmentImageTests() {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    func image(_ color: UIColor, width: CGFloat = 10, height: CGFloat = 20) -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).image { context in
            color.setFill()
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        }
    }
    func draw(_ view: UIView) -> UIImage {
        UIGraphicsImageRenderer(size: view.bounds.size, format: format).image { _ in
            _ = view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
        }
    }
    let control = UISegmentedControl(items: ["", "", ""])
    control.frame = CGRect(x: 0, y: 0, width: 300, height: 30)
    let width = control.intrinsicContentSize.width
    check(!control.isOpaque && !UISegmentedControl().isOpaque && !UISegmentedControl(frame: .zero).isOpaque, "a segmented control lets what is under it show")
    control.setBackgroundImage(image(.red), for: .normal, barMetrics: .compact)
    check(control.intrinsicContentSize.height == 31, "images for other metrics are not shown")
    control.setBackgroundImage(image(.red), for: .normal, barMetrics: .default)
    control.setBackgroundImage(image(.blue), for: .selected, barMetrics: .default)
    control.setDividerImage(image(.green, width: 6), forLeftSegmentState: .normal, rightSegmentState: .normal, barMetrics: .default)
    check(control.intrinsicContentSize == CGSize(width: width + 12, height: 20), "the images' height, and room for the dividers")
    control.selectedSegmentIndex = 0
    let shown = draw(control)
    check(near(pixel(shown, 1, 1), [0, 0, 255, 255]) && near(pixel(shown, 90, 29), [0, 0, 255, 255]), "the selected segment's image over all of it")
    check(near(pixel(shown, 103, 1), [255, 0, 0, 255]) && near(pixel(shown, 299, 29), [255, 0, 0, 255]), "the others' in place of the track")
    check(near(pixel(shown, 200, 15), [0, 255, 0, 255]), "the divider between two segments in its states")
    check(pixel(shown, 99, 15)[3] == 0, "and an empty gap where none was set for them")
    control.setEnabled(false, forSegmentAt: 2)
    check(near(pixel(draw(control), 250, 15), [255, 0, 0, 255]), "a state without an image takes the normal one")

    // The position adjustment of a segment's kind, or that for any.
    func left(_ control: UISegmentedControl, _ range: Range<Int>) -> Int? {
        let picture = draw(control)
        return range.first { x in (0..<30).contains { pixel(picture, x, $0)[2] > 200 && pixel(picture, x, $0)[0] < 100 } }
    }
    let marks = UISegmentedControl(items: [image(.blue, width: 4, height: 4), image(.blue, width: 4, height: 4)])
    marks.frame = CGRect(x: 0, y: 0, width: 200, height: 30)
    let first = left(marks, 0..<100), second = left(marks, 100..<200)
    marks.setContentPositionAdjustment(UIOffset(horizontal: 5, vertical: 0), forSegmentType: .any, barMetrics: .default)
    marks.setContentPositionAdjustment(UIOffset(horizontal: -7, vertical: 0), forSegmentType: .left, barMetrics: .default)
    check(first != nil && left(marks, 0..<100) == first.map { $0 - 7 } && left(marks, 100..<200) == second.map { $0 + 5 }, "content moves by its kind")

    // QUIRK: the style of old reads as 5 whatever is set.
    control.setValue(2, forKey: "segmentedControlStyle")
    check(control.value(forKey: "segmentedControlStyle") as? Int == 5, "the old style has no effect")
}
