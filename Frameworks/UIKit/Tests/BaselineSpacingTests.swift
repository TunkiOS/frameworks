import Foundation
import UIKit

// The system's space between baselines, as constraints and stacks use it. The values are those the system's constraints
// had on Mac Catalyst 27.0, in an application with a window on a screen of two pixels to a point.

@MainActor
func runBaselineSpacingTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 800, height: 900))
    func helvetica(_ size: CGFloat) -> UIFont { UIFont(name: "Helvetica", size: size)! }
    func label(_ size: CGFloat) -> UILabel {
        let label = UILabel()
        label.font = helvetica(size)
        label.text = "Ax"
        return label
    }
    func button(_ size: CGFloat) -> UIButton {
        let button = UIButton(type: .custom)
        button.titleLabel?.font = helvetica(size)
        button.setTitle("x", for: .normal)
        return button
    }
    func configured(_ size: CGFloat) -> UIButton {
        var plain = UIButton.Configuration.plain(), title = AttributedString("Ax")
        title.font = helvetica(size)
        plain.attributedTitle = title
        return UIButton(configuration: plain)
    }
    func text(_ size: CGFloat, scrolls: Bool) -> UITextView {
        let text = UITextView()
        text.font = helvetica(size)
        text.text = "a"
        text.isScrollEnabled = scrolls
        return text
    }
    func space(_ above: UIView, _ below: UIView, _ multiplier: CGFloat = 1) -> CGFloat {
        for view in [above, below] {
            view.translatesAutoresizingMaskIntoConstraints = false
            window.addSubview(view)
        }
        let constraint = below.firstBaselineAnchor.constraint(equalToSystemSpacingBelow: above.lastBaselineAnchor, multiplier: multiplier)
        constraint.isActive = true
        window.layoutIfNeeded()
        let found = constraint.constant
        above.removeFromSuperview()
        below.removeFromSuperview()
        return found
    }
    func expect(_ above: UIView, _ below: UIView, _ value: CGFloat, _ what: String, times multiplier: CGFloat = 1) {
        let found = space(above, below, multiplier)
        check(found == value, "the space \(what): \(found), not \(value)")
    }
    for (above, below, value) in [(10, 10, 10), (10, 20, 18), (10, 40, 33.5), (20, 10, 12.5), (20, 20, 20), (20, 40, 35.5), (40, 10, 17), (40, 20, 25), (40, 40, 40)] as [(CGFloat, CGFloat, CGFloat)] {
        expect(label(above), label(below), value, "between labels of \(above) and \(below) points")
    }
    for (times, value) in [(0, 0), (0.3, 11), (0.5, 18), (1.5, 53.5), (2, 71), (-1, 0)] as [(CGFloat, CGFloat)] { expect(label(20), label(40), value, "\(times) times over", times: times) }
    expect(UIView(), label(20), 22, "under a view without text")
    expect(label(20), UIView(), 8, "over one")
    expect(label(40), UIView(), 15.5, "over one, of a big label")
    expect(UIView(), UIView(), 8, "between two without")
    expect(UIImageView(), label(20), 22, "under an image view")

    // The other views with text, and those that name a view with text.
    expect(text(40, scrolls: false), label(20), 25, "under a text view")
    expect(text(40, scrolls: true), label(20), 22, "under one that scrolls")
    expect(label(20), text(40, scrolls: true), 35.5, "over one")
    let field = UITextField()
    field.font = helvetica(40)
    expect(field, label(20), 25, "under a field")
    expect(button(40), label(20), 22, "between a button and a label")
    expect(label(20), button(40), 35.5, "between a label and a button")
    expect(button(40), button(40), 40, "between buttons")
    expect(button(40), UIView(), 15.5, "between a button and a view without text")
    expect(UISegmentedControl(items: ["A"]), label(20), 22, "under segments")
    expect(UIStackView(arrangedSubviews: [label(40)]), label(20), 22, "under a stack of labels")
    expect(label(20), UIStackView(arrangedSubviews: [label(40)]), 35.5, "over one")
    expect(label(20), configured(20), 34, "over a button with a configuration")
    expect(label(20), configured(40), 54, "over a big one")
    expect(configured(40), label(20), 22, "under one")
    expect(configured(20), configured(20), 46, "between two")

    // One baseline is enough, and the relation does not matter.
    let above = label(20), below = label(20)
    for view in [above, below] {
        view.translatesAutoresizingMaskIntoConstraints = false
        window.addSubview(view)
        view.leftAnchor.constraint(equalTo: window.leftAnchor).isActive = true
    }
    check(below.topAnchor.constraint(equalToSystemSpacingBelow: above.lastBaselineAnchor, multiplier: 1).constant == 20, "from a baseline to an edge")
    check(below.firstBaselineAnchor.constraint(greaterThanOrEqualToSystemSpacingBelow: above.bottomAnchor, multiplier: 1).constant == 20, "from an edge to a baseline")
    check(below.topAnchor.constraint(lessThanOrEqualToSystemSpacingBelow: above.bottomAnchor, multiplier: 1).constant == 8, "between edges")
    check(below.topAnchor.constraint(equalToSystemSpacingBelow: above.bottomAnchor, multiplier: 0.3).constant == 2.5
          && below.leadingAnchor.constraint(equalToSystemSpacingAfter: above.trailingAnchor, multiplier: -2).constant == 0, "a part of it, and a negative number of it")
    check(window.bottomAnchor.constraint(equalToSystemSpacingBelow: above.lastBaselineAnchor, multiplier: 1).constant == 8
          && above.firstBaselineAnchor.constraint(equalToSystemSpacingBelow: window.layoutMarginsGuide.topAnchor, multiplier: 1).constant == 22, "to the view the label is in, and to a guide")

    // The space follows the fonts, until the program gives the constant.
    let constraint = below.firstBaselineAnchor.constraint(equalToSystemSpacingBelow: above.lastBaselineAnchor, multiplier: 1)
    above.topAnchor.constraint(equalTo: window.topAnchor, constant: 50).isActive = true
    constraint.isActive = true
    window.layoutIfNeeded()
    check(below.frame.minY - above.frame.maxY == -4, "the labels are laid out by it: \(above.frame) \(below.frame)")
    below.font = helvetica(40)
    window.layoutIfNeeded()
    // The constraint asks for 65.5 points, where the label stands on a screen of two pixels to a point; on the Mac the
    // system moves every view to a whole point, 66.
    check(constraint.constant == 35.5 && below.frame == CGRect(x: 0, y: 65.5, width: 47, height: 48), "a new font: \(constraint.constant) \(above.frame) \(below.frame)")
    constraint.constant = 5
    above.font = helvetica(40)
    check(constraint.constant == 5, "a constant of the program's stays: \(constraint.constant)")
    above.removeFromSuperview()
    below.removeFromSuperview()

    // A stack that measures from baselines uses the same space.
    func tops(_ views: [UIView], _ set: (UIStackView) -> Void = { _ in }) -> [CGFloat] {
        let stack = UIStackView(arrangedSubviews: views)
        stack.axis = .vertical
        stack.isBaselineRelativeArrangement = true
        stack.spacing = UIStackView.spacingUseSystem
        set(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        window.addSubview(stack)
        stack.topAnchor.constraint(equalTo: window.topAnchor).isActive = true
        window.layoutIfNeeded()
        defer { stack.removeFromSuperview() }
        return views.map(\.frame.minY)
    }
    let box = UIView(), hidden = label(40), first = label(20)
    box.heightAnchor.constraint(equalToConstant: 30).isActive = true
    hidden.isHidden = true
    check(tops([label(20), label(40)]) == [0, 15.5], "a stack of two sizes, moved to 16 on the Mac")
    check(tops([label(20), box, label(20)]) == [0, 27, 60], "one with a view without text")
    let passed = tops([label(20), hidden, label(20)])
    check([passed[0], passed[2]] == [0, 20], "one with a hidden label: \(passed)")
    check(tops([first, label(20), label(20)]) { $0.spacing = 3; $0.setCustomSpacing(UIStackView.spacingUseSystem, after: first) } == [0, 20, 23], "after one view alone")
    check(tops([label(20), label(20)]) { $0.isBaselineRelativeArrangement = false } == [0, 32], "a stack that measures from edges")
}
