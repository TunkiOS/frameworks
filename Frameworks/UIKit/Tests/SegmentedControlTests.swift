import Foundation
import UIKit

// UISegmentedControl. Values marked "observed" were read from the system's
// UIKit on Mac Catalyst 27.0 through the same calls.

func runSegmentedControlTests() {
    // Observed: items size the control, 32 high; two short titles make 64 by 32.
    let control = UISegmentedControl(items: ["a", "b"])
    check(control.frame == CGRect(x: 0, y: 0, width: 64, height: 32), "two short items: \(control.frame)")
    check(control.numberOfSegments == 2 && control.selectedSegmentIndex == UISegmentedControlNoSegment, "no selection")
    check(control.sizeThatFits(.zero) == CGSize(width: 64, height: 32) && control.intrinsicContentSize == CGSize(width: 64, height: 31), "sizes")
    let empty = UISegmentedControl(items: nil)
    check(empty.frame == CGRect(x: 0, y: 0, width: 0, height: 32) && empty.numberOfSegments == 0, "no items")
    check(UISegmentedControl(frame: CGRect(x: 0, y: 0, width: 300, height: 50)).intrinsicContentSize == CGSize(width: -1, height: 31), "no segments")
    let long = UISegmentedControl(items: ["a", "a much longer title", "c"])
    check(long.frame.width > 96 && long.frame.width.truncatingRemainder(dividingBy: 3) == 0, "equal segments as wide as the widest: \(long.frame)")
    check(!control.isMomentary && !control.apportionsSegmentWidthsByContent, "defaults")
    check(control.widthForSegment(at: 0) == 0 && control.isEnabledForSegment(at: 0) && control.contentOffsetForSegment(at: 0) == .zero, "segment defaults")
    check(control.titleTextAttributes(for: .normal) == nil && control.selectedSegmentTintColor == nil, "no attributes or tint")

    // Observed: inserting before the selection moves it; past the end appends.
    control.selectedSegmentIndex = 1
    control.insertSegment(withTitle: "z", at: 0, animated: false)
    check(control.selectedSegmentIndex == 2 && control.titleForSegment(at: 0) == "z" && control.titleForSegment(at: 2) == "b", "insert at 0")
    control.insertSegment(withTitle: "end", at: 99, animated: false)
    check(control.numberOfSegments == 4 && control.titleForSegment(at: 3) == "end", "insert past the end")
    control.removeSegment(at: 0, animated: false)
    check(control.selectedSegmentIndex == 1 && control.numberOfSegments == 3, "remove before the selection")
    control.removeSegment(at: 99, animated: false)
    check(control.numberOfSegments == 2 && control.titleForSegment(at: 1) == "b", "remove past the end removes the last")

    // Observed: an index past the end is ignored; a negative one is kept.
    control.selectedSegmentIndex = 50
    check(control.selectedSegmentIndex == 1, "past the end ignored")
    control.selectedSegmentIndex = -5
    check(control.selectedSegmentIndex == -5, "negative kept")

    // Observed: widths are kept as given; a title and an image replace each other.
    control.setWidth(-3, forSegmentAt: 0)
    check(control.widthForSegment(at: 0) == -3, "width kept")
    let image = UIImage()
    control.setImage(image, forSegmentAt: 0)
    check(control.titleForSegment(at: 0) == nil && control.imageForSegment(at: 0) === image, "image replaces title")
    control.setTitle("T", forSegmentAt: 0)
    check(control.imageForSegment(at: 0) == nil && control.titleForSegment(at: 0) == "T", "title replaces image")
    control.setWidth(100, forSegmentAt: 0)
    check(control.sizeThatFits(.zero).width == 132, "a fixed width counts as given")
    control.removeAllSegments()
    check(control.numberOfSegments == 0 && control.selectedSegmentIndex == -1, "remove all")

    let attributes: [NSAttributedString.Key: Any] = [.foregroundColor: UIColor.red]
    control.setTitleTextAttributes(attributes, for: .normal)
    check(control.titleTextAttributes(for: .selected)?[.foregroundColor] as? UIColor == .red, "attributes fall back to normal")

    // Observed: actions give segments and indexes; unknown identifiers are NSNotFound.
    var ran: [String] = []
    let one = makeAction("One", image: nil, identifier: UIAction.Identifier("one")) { _ in ran.append("one") }
    let two = makeAction("Two", image: nil, identifier: UIAction.Identifier("two")) { _ in ran.append("two") }
    let actions = UISegmentedControl(frame: CGRect(x: 10, y: 10, width: 200, height: 32), actions: [one, two])
    check(actions.numberOfSegments == 2 && actions.titleForSegment(at: 1) == "Two" && actions.selectedSegmentIndex == -1, "action segments")
    check(actions.segmentIndex(identifiedBy: UIAction.Identifier("two")) == 1, "index of an action")
    check(actions.segmentIndex(identifiedBy: UIAction.Identifier("none")) == NSNotFound, "unknown action")
    check(actions.actionForSegment(at: 0) === one, "action of a segment")

    // Observed: setting the selection sends nothing; a tap selects, sends value changed and runs the action.
    let (window, sink) = hostControl(actions)
    actions.selectedSegmentIndex = 0
    check(sink.count == 0, "programmatic selection sends nothing")
    let finger = Finger(window, 160, 20, at: 1)
    finger.up(at: 2)
    check(actions.selectedSegmentIndex == 1 && sink.count == 1 && ran == ["two"], "a tap selects: \(actions.selectedSegmentIndex) \(sink.count) \(ran)")
    actions.setEnabled(false, forSegmentAt: 0)
    let disabled = Finger(window, 40, 20, at: 3)
    disabled.up(at: 4)
    check(actions.selectedSegmentIndex == 1 && sink.count == 1, "a disabled segment is not selected")
    actions.isMomentary = true
    let momentary = Finger(window, 160, 20, at: 5)
    momentary.up(at: 6)
    check(sink.count == 2 && ran == ["two", "two"], "a momentary tap still sends")
    _ = window
}
