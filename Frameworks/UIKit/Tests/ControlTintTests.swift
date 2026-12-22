import Foundation
import UIKit

// How the controls follow the tint, and how their intrinsic sizes follow their
// content. Expectations marked "observed" were read from the system's UIKit on
// Mac Catalyst 27.0 through the same calls, and these tests pass there too.

/// Counts the calls a control gets when its tint or its intrinsic size changes.
final class SizeAndTintLog {
    var tint: [String: Int] = [:]
    var size: [String: Int] = [:]
}

nonisolated(unsafe) let sizeAndTintLog = SizeAndTintLog()

final class LoggedButton: UIButton {
    override func tintColorDidChange() { super.tintColorDidChange(); sizeAndTintLog.tint["button", default: 0] += 1 }
}
final class LoggedSwitch: UISwitch {
    override func tintColorDidChange() { super.tintColorDidChange(); sizeAndTintLog.tint["switch", default: 0] += 1 }
}
final class LoggedSlider: UISlider {
    override func tintColorDidChange() { super.tintColorDidChange(); sizeAndTintLog.tint["slider", default: 0] += 1 }
}
final class LoggedStepper: UIStepper {
    override func tintColorDidChange() { super.tintColorDidChange(); sizeAndTintLog.tint["stepper", default: 0] += 1 }
}
final class LoggedSegmentedControl: UISegmentedControl {
    override func tintColorDidChange() { super.tintColorDidChange(); sizeAndTintLog.tint["segmented", default: 0] += 1 }
    override func invalidateIntrinsicContentSize() { super.invalidateIntrinsicContentSize(); sizeAndTintLog.size["segmented", default: 0] += 1 }
}
final class LoggedDatePicker: UIDatePicker {
    override func tintColorDidChange() { super.tintColorDidChange(); sizeAndTintLog.tint["date", default: 0] += 1 }
    override func invalidateIntrinsicContentSize() { super.invalidateIntrinsicContentSize(); sizeAndTintLog.size["date", default: 0] += 1 }
}
final class LoggedPickerView: UIPickerView {
    override func tintColorDidChange() { super.tintColorDidChange(); sizeAndTintLog.tint["picker", default: 0] += 1 }
}
final class LoggedPageControl: UIPageControl {
    override func tintColorDidChange() { super.tintColorDidChange(); sizeAndTintLog.tint["page", default: 0] += 1 }
    override func invalidateIntrinsicContentSize() { super.invalidateIntrinsicContentSize(); sizeAndTintLog.size["page", default: 0] += 1 }
}
final class LoggedRefreshControl: UIRefreshControl {
    override func tintColorDidChange() { super.tintColorDidChange(); sizeAndTintLog.tint["refresh", default: 0] += 1 }
}
final class LoggedTextField: UITextField {
    override func tintColorDidChange() { super.tintColorDidChange(); sizeAndTintLog.tint["field", default: 0] += 1 }
    override func invalidateIntrinsicContentSize() { super.invalidateIntrinsicContentSize(); sizeAndTintLog.size["field", default: 0] += 1 }
}
final class LoggedProgressView: UIProgressView {
    override func tintColorDidChange() { super.tintColorDidChange(); sizeAndTintLog.tint["progress", default: 0] += 1 }
}

/// A color's red, green, blue and opacity.
func colorComponents(_ color: UIColor?) -> [CGFloat] {
    var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
    guard color?.getRed(&r, green: &g, blue: &b, alpha: &a) == true else { return [] }
    return [r, g, b, a]
}

/// Whether two lists of components are within a small distance of each other.
func componentsMatch(_ lhs: [CGFloat], _ rhs: [CGFloat], within limit: CGFloat = 0.002) -> Bool {
    lhs.count == rhs.count && zip(lhs, rhs).allSatisfy { abs($0 - $1) <= limit }
}

func runControlTintTests() {
    testTintReachesControls()
    testSystemButtonTitleFollowsTint()
    testConfigurationFollowsTint()
    testIntrinsicSizeFollowsContent()
}

func testTintReachesControls() {
    // A scroll view, so the refresh control has the scroll view it looks for when it is added.
    let root = UIScrollView(frame: CGRect(x: 0, y: 0, width: 400, height: 400))
    let controls: [UIView] = [LoggedButton(frame: .zero), LoggedSwitch(), LoggedSlider(), LoggedStepper(),
                              LoggedSegmentedControl(items: ["A", "B"]), LoggedDatePicker(), LoggedPickerView(),
                              LoggedPageControl(), LoggedRefreshControl(), LoggedTextField(frame: .zero), LoggedProgressView()]
    for control in controls { root.addSubview(control) }
    sizeAndTintLog.tint = [:]
    root.tintColor = .red
    // Observed: each control hears of the new tint once.
    let names = ["button", "switch", "slider", "stepper", "segmented", "date", "picker", "page", "refresh", "field", "progress"]
    check(names.allSatisfy { sizeAndTintLog.tint[$0] == 1 }, "a superview's tint reaches each control: \(sizeAndTintLog.tint)")
    // Observed: the controls take the tint from above, except the switch and the refresh control, whose tint reads nil until set.
    for control in controls where !(control is UISwitch) && !(control is UIRefreshControl) {
        check(control.tintColor == .red, "\(type(of: control)) inherits the tint")
    }
    sizeAndTintLog.tint = [:]
    root.tintAdjustmentMode = .dimmed
    check(names.allSatisfy { sizeAndTintLog.tint[$0] == 1 }, "dimming reaches each control: \(sizeAndTintLog.tint)")
    root.tintAdjustmentMode = .automatic

    // Observed: a slider's and a progress view's own colors stay unset; the tint fills in when they are drawn.
    let slider = controls[2] as! UISlider, progress = controls[10] as! UIProgressView
    check(slider.minimumTrackTintColor == nil && progress.progressTintColor == nil, "track colors stay unset")
}

func testSystemButtonTitleFollowsTint() {
    let root = UIView()
    root.tintColor = .red
    let button = UIButton(type: .system)
    root.addSubview(button)
    // Observed: a system button's title color is its tint in each enabled state, and follows the tint as it changes.
    check(button.titleColor(for: .normal) == .red && button.titleColor(for: .highlighted) == .red
          && button.titleColor(for: .selected) == .red && button.currentTitleColor == .red, "the title takes the tint")
    root.tintColor = .blue
    check(button.titleColor(for: .normal) == .blue, "and follows it")
    // Observed: disabled, the title is the tint's gray at 0.45 opacity: 0.509 for red.
    root.tintColor = .red
    let disabled = colorComponents(button.titleColor(for: .disabled))
    check(componentsMatch(disabled, [0.509, 0.509, 0.509, 0.45], within: 0.02), "disabled is a faded gray: \(disabled)")
    button.isEnabled = false
    check(componentsMatch(colorComponents(button.currentTitleColor), disabled), "the current color while disabled")
    button.isEnabled = true
    // Observed: a color that was set stays, and a custom button's title stays white.
    button.setTitleColor(.green, for: .normal)
    check(button.titleColor(for: .normal) == .green, "a set color wins over the tint")
    let custom = UIButton(type: .custom)
    root.addSubview(custom)
    check(custom.titleColor(for: .normal) == .white, "a custom button ignores the tint")
}

func testConfigurationFollowsTint() {
    let root = UIView()
    root.tintColor = .red
    let button = UIButton(__configuration: __UIButtonConfiguration.filled(), primaryAction: nil)
    root.addSubview(button)
    // Observed: a filled configuration's background is the tint, and a tinted one's the tint at 0.18 opacity.
    let filled = button.__configuration!.updatedConfiguration(for: button).background.backgroundColor
    check(componentsMatch(colorComponents(filled), [1, 0, 0, 1]), "filled takes the tint: \(colorComponents(filled))")
    let tinted = __UIButtonConfiguration.tinted().updatedConfiguration(for: button).background.backgroundColor
    check(componentsMatch(colorComponents(tinted), [1, 0, 0, 0.18]), "tinted takes the faded tint: \(colorComponents(tinted))")
    root.tintColor = .blue
    check(componentsMatch(colorComponents(button.__configuration!.updatedConfiguration(for: button).background.backgroundColor), [0, 0, 1, 1]), "and follows it")
}

func testIntrinsicSizeFollowsContent() {
    // Observed: a button's intrinsic size follows its title and attributed title.
    let button = UIButton(type: .system)
    button.setTitle("Hi", for: .normal)
    let short = button.intrinsicContentSize
    button.setTitle("A much longer title", for: .normal)
    let long = button.intrinsicContentSize
    check(long.width > short.width, "a longer title widens the button: \(short) \(long)")
    button.setAttributedTitle(NSAttributedString(string: "An even longer attributed title"), for: .normal)
    check(button.intrinsicContentSize.width > long.width, "an attributed title widens it")

    // Observed: a segmented control invalidates its intrinsic size once for each change to its segments.
    let segments = LoggedSegmentedControl(items: ["A", "B"])
    var changes: [(String, () -> Void)] = [
        ("insert", { segments.insertSegment(withTitle: "C", at: 2, animated: false) }),
        ("remove", { segments.removeSegment(at: 0, animated: false) }),
        ("title", { segments.setTitle("Longer", forSegmentAt: 0) }),
        ("image", { segments.setImage(UIImage(), forSegmentAt: 1) }),
        ("width", { segments.setWidth(80, forSegmentAt: 0) }),
    ]
    for (name, change) in changes {
        sizeAndTintLog.size = [:]
        change()
        check(sizeAndTintLog.size["segmented"] == 1, "a segmented control's \(name) invalidates its size: \(sizeAndTintLog.size)")
    }

    // Observed: a text field invalidates its intrinsic size once for its font, placeholder, text and border.
    let field = LoggedTextField(frame: .zero)
    changes = [
        ("font", { field.font = .systemFont(ofSize: 30) }),
        ("placeholder", { field.placeholder = "A placeholder" }),
        ("attributed placeholder", { field.attributedPlaceholder = NSAttributedString(string: "p") }),
        ("text", { field.text = "Some text" }),
        ("border", { field.borderStyle = .roundedRect }),
    ]
    for (name, change) in changes {
        sizeAndTintLog.size = [:]
        change()
        check(sizeAndTintLog.size["field"] == 1, "a text field's \(name) invalidates its size: \(sizeAndTintLog.size)")
    }

    // Observed: a date picker invalidates its intrinsic size for its mode and its limits.
    let picker = LoggedDatePicker()
    changes = [
        ("mode", { picker.datePickerMode = .date }),
        ("minimum date", { picker.minimumDate = Date(timeIntervalSince1970: 0) }),
        ("maximum date", { picker.maximumDate = Date(timeIntervalSince1970: 1_000_000_000) }),
    ]
    for (name, change) in changes {
        sizeAndTintLog.size = [:]
        change()
        check((sizeAndTintLog.size["date"] ?? 0) >= 1, "a date picker's \(name) invalidates its size: \(sizeAndTintLog.size)")
    }

    // Observed: a page control invalidates its intrinsic size when the number of pages changes, not the current page.
    let pages = LoggedPageControl()
    sizeAndTintLog.size = [:]
    pages.numberOfPages = 5
    check(sizeAndTintLog.size["page"] == 1, "the page count invalidates the size")
    sizeAndTintLog.size = [:]
    pages.currentPage = 2
    check(sizeAndTintLog.size["page"] == nil, "the current page does not")
}
