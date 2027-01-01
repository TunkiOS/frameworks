import Foundation
import UIKit

// The baselines of views with text, alignment rectangles and margins, as constraints and stacks use them. The values were
// recorded on Mac Catalyst 27.0, in an application with a window.

@MainActor
func runBaselineTests() {
    testTextBaselines()
    testNamedBaselines()
    testStackBaselines()
    testAlignmentRectangles()
    testEffectiveMargins()
}

private func helvetica(_ size: CGFloat) -> UIFont { UIFont(name: "Helvetica", size: size)! }

@MainActor
private func label(_ size: CGFloat, _ text: String? = "a") -> UILabel {
    let label = UILabel()
    label.font = helvetica(size)
    label.numberOfLines = 0
    label.text = text
    return label
}

/// How far the first baseline is below a view's top and the last above its bottom, as constraints find them.
@MainActor
private func baselines(_ view: UIView, height: CGFloat? = nil, width: CGFloat? = nil) -> [CGFloat] {
    let host = UIView(frame: CGRect(x: 0, y: 0, width: 800, height: 600)), first = UIView(), last = UIView()
    for each in [view, first, last] {
        each.translatesAutoresizingMaskIntoConstraints = false
        host.addSubview(each)
        each.leftAnchor.constraint(equalTo: host.leftAnchor, constant: 50).isActive = true
    }
    for mark in [first, last] {
        mark.widthAnchor.constraint(equalToConstant: 5).isActive = true
        mark.heightAnchor.constraint(equalToConstant: 5).isActive = true
    }
    view.topAnchor.constraint(equalTo: host.topAnchor, constant: 100).isActive = true
    first.topAnchor.constraint(equalTo: view.firstBaselineAnchor).isActive = true
    last.topAnchor.constraint(equalTo: view.lastBaselineAnchor).isActive = true
    if let height { view.heightAnchor.constraint(equalToConstant: height).isActive = true }
    if let width { view.widthAnchor.constraint(equalToConstant: width).isActive = true }
    host.layoutIfNeeded()
    let found = [first.frame.minY - view.frame.minY, view.frame.maxY - last.frame.minY]
    view.removeFromSuperview()
    return found
}

@MainActor
private func testTextBaselines() {
    func expect(_ view: UIView, _ value: [CGFloat], height: CGFloat? = nil, width: CGFloat? = nil, _ what: String) {
        let found = baselines(view, height: height, width: width)
        check(found == value, "\(what)'s baselines: \(found)")
    }
    expect(label(20), [19, 5], "a label")
    expect(label(20), [19, 5], height: 80, "a tall label")
    expect(label(20, "Hello\nWorld"), [19, 5], "a label of two lines")
    expect(label(20, "Hello World of wraps"), [19, 5], width: 70, "a label that wraps")
    expect(label(20, nil), [19, 5], height: 80, "an empty label")
    for (size, natural, tall) in [(12, [13, 2.5], [55, 45]), (17, [19, 2.5], [58, 42]), (20, [22, 3.5], [59, 41]), (33, [37, 4.5], [66, 34])] as [(CGFloat, [CGFloat], [CGFloat])] {
        func field() -> UITextField {
            let field = UITextField()
            field.font = helvetica(size)
            field.text = "Hx"
            return field
        }
        expect(field(), natural, width: 80, "a field of \(size) points")
        // The height is there before the baseline is asked for: the system keeps the one it had until it lays out again.
        let given = field()
        given.frame.size = CGSize(width: 80, height: 100)
        expect(given, tall, height: 100, width: 80, "a tall field of \(size) points")
    }
    // An empty field, with a placeholder or without, has its baseline 16 points down a line of its font's height.
    for (size, natural, tall) in [(10, 22, 41), (17, 19, 38), (20, 18, 36), (40, 20, 26)] as [(CGFloat, CGFloat, CGFloat)] {
        for placeholder in [nil, "Hint"] as [String?] {
            func field() -> UITextField {
                let field = UITextField()
                field.font = helvetica(size)
                field.placeholder = placeholder
                return field
            }
            check(baselines(field(), width: 150).first == natural, "an empty field of \(size) points: \(baselines(field(), width: 150))")
            check(baselines(field(), height: 60, width: 150) == [tall, 60 - tall], "a tall one: \(baselines(field(), height: 60, width: 150))")
        }
    }
    // A label that shrinks its font to fit keeps the baselines of the font it was given.
    for (size, top, bottom, high) in [(17, 16, 4, 20), (20, 19, 5, 24), (40, 39, 9, 48)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
        for adjustment in [.alignBaselines, .alignCenters, .none] as [UIBaselineAdjustment] {
            let shrunk = label(size, "Hello World")
            shrunk.numberOfLines = 1
            shrunk.adjustsFontSizeToFitWidth = true
            shrunk.minimumScaleFactor = 0.1
            shrunk.baselineAdjustment = adjustment
            expect(shrunk, [top, bottom], width: 50, "a label of \(size) points that shrinks")
            check(shrunk.bounds.height == high, "its height: \(shrunk.bounds)")
            expect(shrunk, [top, bottom], height: 100, width: 50, "a tall one")
        }
    }
    let rounded = UITextField()
    rounded.font = helvetica(20)
    rounded.text = "Hello"
    rounded.borderStyle = .roundedRect
    expect(rounded, [26, 8], width: 100, "a rounded field")
    func text(scrolls: Bool = false) -> UITextView {
        let text = UITextView()
        text.font = helvetica(20)
        text.text = "Hello\nWorld"
        text.isScrollEnabled = scrolls
        return text
    }
    expect(text(), [27, 13], width: 100, "a text view")
    expect(text(), [27, 13], height: 80, width: 100, "a tall text view")
    expect(text(scrolls: true), [0, 0], height: 60, width: 100, "a text view that scrolls")

    func button() -> UIButton {
        let button = UIButton(type: .custom)
        button.titleLabel?.font = helvetica(20)
        button.setTitle("Hello", for: .normal)
        return button
    }
    expect(button(), [25, 11], "a button")
    expect(button(), [47, 33], height: 80, "a tall button")
    for (alignment, value) in [(.top, [19, 61]), (.bottom, [75, 5]), (.fill, [19, 5])] as [(UIControl.ContentVerticalAlignment, [CGFloat])] {
        let placed = button()
        placed.contentVerticalAlignment = alignment
        expect(placed, value, height: 80, "a button with alignment \(alignment.rawValue)")
    }
    let inset = button()
    inset.setValue(NSValue(uiEdgeInsets: UIEdgeInsets(top: 10, left: 0, bottom: 4, right: 0)), forKey: "contentEdgeInsets")
    expect(inset, [29, 9], "a button with insets")
    var plain = UIButton.Configuration.filled()
    var title = AttributedString("Hello")
    title.font = helvetica(20)
    plain.attributedTitle = title
    expect(UIButton(configuration: plain), [26, 12], "a button with a configuration")
    expect(UIButton(configuration: plain), [47, 33], height: 80, "a tall one")

    expect(UISegmentedControl(items: ["A", "B"]), [21, 11], "segments")
    expect(UIView(), [0, 0], height: 33, "a view without text")
    expect(UISwitch(), [0, 0], "a switch")
    let picture = UIGraphicsImageRenderer(size: CGSize(width: 30, height: 20)).image { _ in }.withAlignmentRectInsets(UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4))
    expect(UIImageView(image: picture), [1, 3], "an image without a baseline")
    let lined = picture.withBaselineOffset(fromBottom: 5), image = UIImageView(image: lined)
    expect(image, [15, 5], "an image with one")
    expect(image, [78, 26], height: 100, "a stretched one")
    image.contentMode = .center
    expect(image, [57, 47], height: 100, "a centered one")

    // The layout most programs have: a caption on the line of a field.
    let host = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 100)), big = label(30, "Big"), small = label(12, "small")
    big.frame = CGRect(x: 0, y: 20, width: 100, height: 60)
    small.translatesAutoresizingMaskIntoConstraints = false
    host.addSubview(big)
    host.addSubview(small)
    small.firstBaselineAnchor.constraint(equalTo: big.firstBaselineAnchor).isActive = true
    small.leftAnchor.constraint(equalTo: big.rightAnchor).isActive = true
    host.layoutIfNeeded()
    check(small.frame.minY == 38, "a small label on the line of a big one: \(small.frame)")
    big.font = helvetica(20)
    host.setNeedsLayout()
    host.layoutIfNeeded()
    check(small.frame.minY == 28, "and after the big one's font changed: \(small.frame)")
}

@MainActor
private func testNamedBaselines() {
    final class Pair: UIView {
        let one = label(20, "One"), two = label(30, "Two")
        init() {
            super.init(frame: .zero)
            for each in [one, two] {
                each.translatesAutoresizingMaskIntoConstraints = false
                addSubview(each)
                each.leftAnchor.constraint(equalTo: leftAnchor).isActive = true
            }
            one.topAnchor.constraint(equalTo: topAnchor, constant: 10).isActive = true
            two.topAnchor.constraint(equalTo: one.bottomAnchor).isActive = true
            two.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -7).isActive = true
        }
        required init?(coder: NSCoder) { nil }
        override var forFirstBaselineLayout: UIView { one }
        override var forLastBaselineLayout: UIView { two }
    }
    let found = baselines(Pair())
    check(found == [29, 14], "the views a program's view names for its baselines: \(found)")
}

@MainActor
private func testStackBaselines() {
    /// The stack's height and the tops of its labels.
    func arranged(_ sizes: [CGFloat], _ set: (UIStackView) -> Void) -> [CGFloat] {
        let host = UIView(frame: CGRect(x: 0, y: 0, width: 800, height: 600)), stack = UIStackView(arrangedSubviews: sizes.map { label($0) })
        set(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        host.addSubview(stack)
        stack.topAnchor.constraint(equalTo: host.topAnchor).isActive = true
        stack.leftAnchor.constraint(equalTo: host.leftAnchor).isActive = true
        host.layoutIfNeeded()
        return [stack.frame.height] + stack.arrangedSubviews.map(\.frame.minY)
    }
    let first = arranged([20, 30, 12]) { $0.alignment = .firstBaseline }, last = arranged([20, 30, 12]) { $0.alignment = .lastBaseline }
    check(first == [26, 0, -10, 8], "first baselines in a stack: \(first)")
    check(last == [34, 10, 0, 18], "last baselines: \(last)")
    let tall = arranged([20, 30, 12]) { $0.alignment = .firstBaseline; $0.heightAnchor.constraint(equalToConstant: 60).isActive = true }
    check(tall == [60, 34, 24, 42], "first baselines in a taller stack: \(tall)")
    let spaced = arranged([20, 30, 12]) { $0.axis = .vertical; $0.spacing = 40; $0.isBaselineRelativeArrangement = true }
    check(spaced == [102, 0, 30, 88], "a space between baselines: \(spaced)")

    /// The places in the stack of the views it names, or nil for itself.
    func named(_ stack: UIStackView) -> [Int?] {
        [stack.forFirstBaselineLayout, stack.forLastBaselineLayout].map { view in stack.arrangedSubviews.firstIndex { $0 === view } }
    }
    let expected: [(UIStackView.Alignment, [Int?], [Int?])] = [(.fill, [0, 3], [0, 3]), (.top, [0, nil], [0, 1]), (.firstBaseline, [0, nil], [0, 1]),
                                                               (.center, [nil, nil], [1, 1]), (.bottom, [nil, 3], [1, 3]), (.lastBaseline, [nil, 3], [1, 3])]
    for (alignment, before, after) in expected {
        let stack = UIStackView(arrangedSubviews: [20, 30, 30, 12].map { label($0) })
        stack.alignment = alignment
        check(named(stack) == before, "alignment \(alignment.rawValue) before layout: \(named(stack))")
        _ = baselines(stack)
        check(named(stack) == after, "and after it: \(named(stack))")
        stack.axis = .vertical
        check(named(stack) == [0, 3], "down the stack: \(named(stack))")
    }
    let hiding = UIStackView(arrangedSubviews: [label(50), label(30)])
    hiding.arrangedSubviews[0].isHidden = true
    check(named(hiding) == [1, 1] && named(UIStackView()) == [nil, nil], "a hidden view is passed over")
    func bounds(_ alignment: UIStackView.Alignment) -> [CGFloat] {
        let stack = UIStackView(arrangedSubviews: [20, 30, 12].map { label($0) })
        stack.alignment = alignment
        return baselines(stack)
    }
    check(bounds(.fill) == [19, 3] && bounds(.top) == [19, 7] && bounds(.center) == [29, 7] && bounds(.bottom) == [29, 3],
          "a stack's baselines: \(bounds(.fill)) \(bounds(.top)) \(bounds(.center)) \(bounds(.bottom))")
}

private final class Inset: UIView {
    override var alignmentRectInsets: UIEdgeInsets { UIEdgeInsets(top: 3, left: 4, bottom: 5, right: 6) }
    override var intrinsicContentSize: CGSize { CGSize(width: 50, height: 40) }
}

@MainActor
private func testAlignmentRectangles() {
    let host = UIView(frame: CGRect(x: 0, y: 0, width: 800, height: 600)), view = Inset(), beside = UIView(), inside = UIView(), margins = UIView()
    for (each, parent) in [(view, host), (beside, host), (inside, view), (margins, view)] {
        each.translatesAutoresizingMaskIntoConstraints = false
        parent.addSubview(each)
    }
    NSLayoutConstraint.activate([
        view.topAnchor.constraint(equalTo: host.topAnchor, constant: 100), view.leftAnchor.constraint(equalTo: host.leftAnchor, constant: 100),
        beside.topAnchor.constraint(equalTo: view.bottomAnchor), beside.leftAnchor.constraint(equalTo: view.rightAnchor),
        beside.widthAnchor.constraint(equalTo: view.widthAnchor), beside.heightAnchor.constraint(equalTo: view.heightAnchor),
        inside.topAnchor.constraint(equalTo: view.topAnchor), inside.leftAnchor.constraint(equalTo: view.leftAnchor),
        inside.rightAnchor.constraint(equalTo: view.rightAnchor), inside.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        margins.topAnchor.constraint(equalTo: view.layoutMarginsGuide.topAnchor), margins.leftAnchor.constraint(equalTo: view.layoutMarginsGuide.leftAnchor),
        margins.rightAnchor.constraint(equalTo: view.layoutMarginsGuide.rightAnchor), margins.bottomAnchor.constraint(equalTo: view.layoutMarginsGuide.bottomAnchor),
    ])
    host.layoutIfNeeded()
    check(view.frame == CGRect(x: 96, y: 97, width: 60, height: 48), "a view's alignment rectangle is where its constraints say: \(view.frame)")
    check(beside.frame == CGRect(x: 150, y: 140, width: 50, height: 40), "others meet that rectangle: \(beside.frame)")
    check(inside.frame == CGRect(x: 4, y: 3, width: 50, height: 40), "and so do views in it: \(inside.frame)")
    check(margins.frame == CGRect(x: 12, y: 11, width: 34, height: 24) && view.layoutMarginsGuide.layoutFrame == margins.frame, "its margins are inside that: \(margins.frame)")
    check(view.systemLayoutSizeFitting(.zero) == CGSize(width: 60, height: 48), "it fits with its insets: \(view.systemLayoutSizeFitting(.zero))")

    let fixed = Inset(frame: CGRect(x: 10, y: 20, width: 100, height: 50)), over = UIView()
    over.translatesAutoresizingMaskIntoConstraints = false
    host.addSubview(fixed)
    host.addSubview(over)
    NSLayoutConstraint.activate([over.topAnchor.constraint(equalTo: fixed.topAnchor), over.leftAnchor.constraint(equalTo: fixed.leftAnchor),
                                 over.rightAnchor.constraint(equalTo: fixed.rightAnchor), over.bottomAnchor.constraint(equalTo: fixed.bottomAnchor)])
    host.layoutIfNeeded()
    check(over.frame == CGRect(x: 14, y: 23, width: 90, height: 42) && fixed.frame == CGRect(x: 10, y: 20, width: 100, height: 50), "also of a view with a frame: \(over.frame)")

    // What has such insets: a control of each kind, and an image view.
    for (control, size) in [(UISwitch(), CGSize(width: 63, height: 28)), (UISegmentedControl(items: ["A", "B"]), CGSize(width: 64, height: 32))] as [(UIView, CGSize)] {
        control.translatesAutoresizingMaskIntoConstraints = false
        host.addSubview(control)
        control.topAnchor.constraint(equalTo: host.topAnchor).isActive = true
        control.leftAnchor.constraint(equalTo: host.leftAnchor).isActive = true
        host.layoutIfNeeded()
        check(control.frame.height == size.height && (control is UISegmentedControl || control.frame.width == size.width), "\(type(of: control)) laid out: \(control.frame)")
    }
    let insets = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    let picture = UIImageView(image: UIGraphicsImageRenderer(size: CGSize(width: 30, height: 20)).image { _ in }.withAlignmentRectInsets(insets))
    check(picture.alignmentRectInsets == insets && picture.intrinsicContentSize == CGSize(width: 24, height: 16) && picture.sizeThatFits(.zero) == CGSize(width: 30, height: 20),
          "an image view has its image's: \(picture.alignmentRectInsets) \(picture.intrinsicContentSize)")
    check(picture.alignmentRect(forFrame: CGRect(x: 0, y: 0, width: 60, height: 40)) == CGRect(x: 2, y: 1, width: 54, height: 36), "whatever its size")
    check(UIImageView().alignmentRectInsets == .zero && UIImageView().intrinsicContentSize == CGSize(width: -1, height: -1), "and none without an image")
}

@MainActor
private func testEffectiveMargins() {
    let outer = UIView(frame: CGRect(x: 300, y: 300, width: 200, height: 200)), inner = UIView(frame: CGRect(x: 10, y: 10, width: 190, height: 190))
    outer.layoutMargins = UIEdgeInsets(top: 20, left: 30, bottom: 40, right: 50)
    inner.layoutMargins = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    outer.addSubview(inner)
    check(inner.layoutMargins == UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4), "a view's margins are its own")
    inner.preservesSuperviewLayoutMargins = true
    check(inner.layoutMargins == UIEdgeInsets(top: 10, left: 20, bottom: 40, right: 50), "no smaller than those it preserves: \(inner.layoutMargins)")
    check(inner.directionalLayoutMargins == NSDirectionalEdgeInsets(top: 10, leading: 20, bottom: 40, trailing: 50), "in both forms")
    check(readBack(inner).map { $0.layoutMargins == UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4) } == true, "an archive has its own")
    inner.preservesSuperviewLayoutMargins = false
    check(inner.layoutMargins == UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4), "which it has again without the others")
    inner.preservesSuperviewLayoutMargins = true
    inner.layoutMargins = inner.layoutMargins
    inner.preservesSuperviewLayoutMargins = false
    check(inner.layoutMargins == UIEdgeInsets(top: 10, left: 20, bottom: 40, right: 50), "margins set to themselves stay: \(inner.layoutMargins)")

    let controller = UIViewController()
    controller.viewRespectsSystemMinimumLayoutMargins = false
    controller.additionalSafeAreaInsets = UIEdgeInsets(top: 11, left: 12, bottom: 13, right: 14)
    controller.view.layoutMargins = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    window.rootViewController = controller
    window.isHidden = false
    window.layoutIfNeeded()
    check(controller.view.layoutMargins == UIEdgeInsets(top: 12, left: 14, bottom: 16, right: 18), "the safe area is added: \(controller.view.layoutMargins)")
    controller.view.insetsLayoutMarginsFromSafeArea = false
    check(controller.view.layoutMargins == UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4), "unless the view says not")
    window.isHidden = true
}

/// A label's text, font and number of lines are what constraints size it by, from the next layout on.
func runLabelResizeTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300)), label = UILabel()
    label.font = UIFont(name: "Helvetica", size: 20)
    label.text = "Ax"
    label.translatesAutoresizingMaskIntoConstraints = false
    window.addSubview(label)
    label.topAnchor.constraint(equalTo: window.topAnchor).isActive = true
    label.leftAnchor.constraint(equalTo: window.leftAnchor).isActive = true
    func expect(_ width: CGFloat?, _ height: CGFloat, _ what: String) {
        window.layoutIfNeeded()
        check(label.bounds.height == height && width.map { label.bounds.width == $0 } ?? true, "\(what): \(label.bounds)")
    }
    expect(23.5, 24, "a label")
    label.font = UIFont(name: "Helvetica", size: 40)
    expect(47, 48, "in a larger font")
    label.text = "Ax\nAx"
    label.numberOfLines = 2
    expect(47, 96, "of two lines")
    label.text = ""
    expect(0, 0, "without text")
    label.attributedText = NSAttributedString(string: "Ax", attributes: [.font: UIFont(name: "Helvetica", size: 20)!])
    expect(23.5, 24, "with attributed text")
}

/// A tree that was laid out is not laid out again while nothing changes, whatever a view gives its label at each layout.
func runSettledLayoutTests() {
    final class Counter: UIView {
        var layouts = 0
        override func layoutSubviews() { super.layoutSubviews(); layouts += 1 }
    }
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    func expect(_ what: String, _ button: UIButton, _ change: () -> Void = {}) {
        let counter = Counter(frame: window.bounds)
        window.addSubview(counter)
        button.frame = CGRect(x: 0, y: 0, width: 200, height: 60)
        counter.addSubview(button)
        for state in ["at first", "once it is disabled"] {
            window.layoutIfNeeded()
            let before = counter.layouts
            for _ in 0..<5 { window.layoutIfNeeded() }
            check(before > 0 && counter.layouts == before, "\(what), \(state): \(counter.layouts - before) layouts more")
            button.isEnabled = false
        }
        counter.removeFromSuperview()
    }
    let plain = UIButton(type: .custom)
    plain.setTitle("Hey", for: .normal)
    _ = plain.titleLabel
    expect("a button with a title", plain)
    let attributed = UIButton(type: .system)
    attributed.setAttributedTitle(NSAttributedString(string: "Hey", attributes: [.font: UIFont(name: "Helvetica", size: 20)!]), for: .normal)
    attributed.titleLabel?.numberOfLines = 2
    expect("one with an attributed title", attributed)
    for type in [.system, .close, .infoLight] as [UIButton.ButtonType] {
        let pictured = UIButton(type: type)
        pictured.setTitle("Hey", for: .normal)
        _ = (pictured.titleLabel, pictured.imageView)
        expect("one of kind \(type.rawValue) with an image view", pictured)
    }
    var configuration = UIButton.Configuration.filled()
    configuration.title = "Hey"
    configuration.subtitle = "You"
    configuration.image = UIGraphicsImageRenderer(size: CGSize(width: 12, height: 10)).image { $0.fill(CGRect(x: 0, y: 0, width: 12, height: 10)) }
    let configured = UIButton(configuration: configuration)
    _ = (configured.titleLabel, configured.subtitleLabel, configured.imageView)
    expect("one with a configuration", configured)
}
