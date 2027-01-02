import Foundation
import UIKit

// The size of a sheet and what it is centred over, a popover drawn by a class of the program's, and a sheet that grows as
// its content is scrolled. "(system)" marks the frames a window 1330 by 900 has on Mac Catalyst 27.0.

@MainActor private func place(_ view: UIView) -> CGRect { view.convert(view.bounds, to: nil) }

/// A popover's background that writes down what it is told.
private final class Frame: UIPopoverBackgroundView {
    static var made = 0
    private var direction = UIPopoverArrowDirection.unknown, offset: CGFloat = 0
    override init(frame: CGRect) { super.init(frame: frame); Self.made += 1 }
    required init?(coder: NSCoder) { nil }
    override class func arrowHeight() -> CGFloat { 20 }
    override class func arrowBase() -> CGFloat { 30 }
    override class func contentViewInsets() -> UIEdgeInsets { UIEdgeInsets(top: 5, left: 6, bottom: 7, right: 8) }
    override class var wantsDefaultContentAppearance: Bool { false }
    override var arrowDirection: UIPopoverArrowDirection { get { direction } set { direction = newValue } }
    override var arrowOffset: CGFloat { get { offset } set { offset = newValue } }
}

/// A window with the room at the top that the system's has.
private final class TitledWindow: UIWindow {
    override var safeAreaInsets: UIEdgeInsets { UIEdgeInsets(top: 41, left: 0, bottom: 0, right: 0) }
}

@MainActor func runSheetSizingTests() {
    let window = TitledWindow(frame: CGRect(x: 0, y: 0, width: 1330, height: 900)), root = UIViewController()
    window.rootViewController = root
    window.makeKeyAndVisible()
    finishChanges()
    window.layoutIfNeeded()
    defer { window.isHidden = true }
    func show(_ style: UIModalPresentationStyle, _ set: (UIViewController, UISheetPresentationController) -> Void = { _, _ in }) -> UIViewController {
        let shown = UIViewController()
        shown.modalPresentationStyle = style
        set(shown, shown.sheetPresentationController!)
        root.present(shown, animated: false)
        finishChanges()
        window.layoutIfNeeded()
        return shown
    }
    func close() { root.dismiss(animated: false); finishChanges() }
    let page = CGRect(x: 185, y: 41, width: 960, height: 818), form = CGRect(x: 355, y: 100, width: 620, height: 700)

    // Page sizing.
    let automatic = UIViewController(), popover = UIViewController()
    popover.modalPresentationStyle = .popover
    check(automatic.sheetPresentationController?.prefersPageSizing == false
          && popover.popoverPresentationController?.adaptiveSheetPresentationController.prefersPageSizing == false, "only a page sheet has page sizing (system)")
    var shown = show(.pageSheet), sheet = shown.sheetPresentationController!
    check(sheet.prefersPageSizing && place(shown.view) == page, "a page sheet has the size of a page (system): \(place(shown.view))")
    sheet.prefersPageSizing = false
    window.layoutIfNeeded()
    check(place(shown.view) == form, "and without page sizing that of a form (system): \(place(shown.view))")
    close()
    shown = show(.formSheet)
    sheet = shown.sheetPresentationController!
    check(!sheet.prefersPageSizing && place(shown.view) == form, "a form sheet has no page sizing (system): \(place(shown.view))")
    sheet.prefersPageSizing = true
    window.layoutIfNeeded()
    check(place(shown.view) == page, "but may ask for it (system): \(place(shown.view))")
    close()
    for (style, width) in [(UIModalPresentationStyle.pageSheet, CGFloat(960)), (.formSheet, 620)] {
        shown = show(style) { $1.detents = [.medium(), .large()] }
        check(place(shown.view) == CGRect(x: (1330 - width) / 2, y: 419, width: width, height: 481), "a medium sheet (system): \(place(shown.view))")
        close()
    }

    // Over a source.
    func source(_ x: CGFloat, _ y: CGFloat) -> UIView {
        let view = UIView(frame: CGRect(x: x - 50, y: y - 25, width: 100, height: 50))
        root.view.addSubview(view)
        return view
    }
    let near = source(100, 125), far = source(1050, 625)
    let places: [(UIModalPresentationStyle, UIView, CGRect)] = [
        (.pageSheet, near, CGRect(x: 25, y: 41, width: 960, height: 818)), (.pageSheet, far, CGRect(x: 345, y: 41, width: 960, height: 818)),
        (.formSheet, near, CGRect(x: 25, y: 51, width: 620, height: 700)), (.formSheet, far, CGRect(x: 685, y: 159, width: 620, height: 700)),
    ]
    for (style, view, frame) in places {
        shown = show(style) { $1.sourceView = view }
        check(place(shown.view) == frame, "a sheet is centred over its source as far as it may (system): \(place(shown.view)) \(frame)")
        close()
    }
    shown = show(.formSheet) {
        $1.sourceView = far
        $1.detents = [.medium(), .large()]
    }
    check(place(shown.view) == CGRect(x: 685, y: 419, width: 620, height: 481), "one at the bottom only across (system): \(place(shown.view))")
    shown.sheetPresentationController?.sourceView = nil
    window.layoutIfNeeded()
    check(place(shown.view).minX == 355, "without a source it is in the middle")
    close()
    shown = show(.formSheet) { $1.sourceView = UIView() }
    check(place(shown.view) == form, "a source in no window is none")
    close()
}

@MainActor func runPopoverBackgroundTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 1000, height: 800)), root = UIViewController()
    window.rootViewController = root
    window.makeKeyAndVisible()
    finishChanges()
    window.layoutIfNeeded()
    defer { window.isHidden = true }
    let shown = UIViewController()
    shown.modalPresentationStyle = .popover
    shown.preferredContentSize = CGSize(width: 200, height: 100)
    let popover = shown.popoverPresentationController!
    popover.popoverBackgroundViewClass = Frame.self
    popover.sourceView = root.view
    popover.sourceRect = CGRect(x: 30, y: 300, width: 40, height: 20)
    popover.permittedArrowDirections = .up
    Frame.made = 0
    root.present(shown, animated: false)
    finishChanges()
    window.layoutIfNeeded()
    func background(_ view: UIView) -> Frame? { view as? Frame ?? view.subviews.lazy.compactMap(background).first }
    guard let drawn = background(popover.containerView!) else { return check(false, "a view of the class is there") }
    check(Frame.made == 1 && drawn.arrowDirection == .up, "one view draws the popover, and knows its arrow: \(Frame.made)")
    // 200 by 100 of content with the insets and the arrow.
    let frame = place(drawn)
    check(frame.size == CGSize(width: 214, height: 132) && frame.minY == 320, "it has the insets and the arrow around the content: \(frame)")
    check(place(shown.view) == CGRect(x: frame.minX + 6, y: 320 + 20 + 5, width: 200, height: 100), "which is inside them: \(place(shown.view))")
    check(frame.midX + drawn.arrowOffset == 50, "the arrow is over the source: \(drawn.arrowOffset)")
    check(popover.frameOfPresentedViewInContainerView == frame, "the presentation says where")
    check(shown.view.superview?.layer.cornerRadius == 0, "no corners are made for a class that wants none")
    popover.sourceRect.origin.x = 480
    window.layoutIfNeeded()
    check(Frame.made == 1 && drawn.arrowOffset == 0 && place(drawn).midX == 500, "the same view follows: \(place(drawn))")
    popover.popoverBackgroundViewClass = nil
    window.layoutIfNeeded()
    check(drawn.superview == nil && place(shown.view).size == CGSize(width: 200, height: 100), "without the class the popover is the usual one")
    root.dismiss(animated: false)
    finishChanges()
}

@MainActor func runSheetScrollingTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 800, height: 900)), root = UIViewController()
    window.rootViewController = root
    window.makeKeyAndVisible()
    finishChanges()
    window.layoutIfNeeded()
    defer { window.isHidden = true }
    let animates = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer { UIView.setAnimationsEnabled(animates) }
    let shown = UIViewController(), scroll = UIScrollView(), sheet = shown.sheetPresentationController!
    scroll.contentInsetAdjustmentBehavior = .never
    scroll.contentSize = CGSize(width: 100, height: 3000)
    scroll.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    scroll.frame = shown.view.bounds
    shown.view.addSubview(scroll)
    sheet.detents = [.medium(), .large()]
    root.present(shown, animated: false)
    finishChanges()
    window.layoutIfNeeded()
    let medium = place(shown.view).height
    var clock: TimeInterval = 50_000
    func drag(_ distance: CGFloat) {
        clock += 10
        let finger = Finger(window, 400, 650, at: clock)
        for step in 1...10 { finger.move(400, 650 + distance * CGFloat(step) / 10, at: clock + Double(step) * 0.2) }
        finger.move(400, 650 + distance, at: clock + 3)
        finger.up(at: clock + 3.1)
        window.layoutIfNeeded()
    }
    sheet.prefersScrollingExpandsWhenScrolledToEdge = false
    drag(-300)
    check(place(shown.view).height == medium && scroll.contentOffset.y > 200, "without scrolling expanding it the content scrolls: \(scroll.contentOffset.y)")
    scroll.contentOffset = .zero
    sheet.prefersScrollingExpandsWhenScrolledToEdge = true
    drag(-300)
    let large = place(shown.view).height
    check(large > medium && scroll.contentOffset == .zero && sheet.selectedDetentIdentifier == .large, "with it the sheet grows first: \(large) \(scroll.contentOffset)")
    drag(-300)
    check(place(shown.view).height == large && scroll.contentOffset.y > 200, "then the content scrolls: \(scroll.contentOffset.y)")
    drag(100)
    check(place(shown.view).height == large, "back to its top first")
    scroll.contentOffset = .zero
    drag(250)
    check(place(shown.view).height == medium && scroll.contentOffset == .zero, "from where the finger takes the sheet down: \(place(shown.view).height)")

    // A row that scrolls across, and one that scrolls up and down, in what scrolls.
    for across in [true, false] {
        let row = UIScrollView(frame: CGRect(x: 0, y: 0, width: scroll.bounds.width, height: 2000)), name = across ? "a row in it" : "a list in it"
        row.contentInsetAdjustmentBehavior = .never
        row.contentSize = across ? CGSize(width: 5000, height: 2000) : CGSize(width: 100, height: 5000)
        scroll.addSubview(row)
        scroll.contentOffset = .zero
        drag(-300)
        check(place(shown.view).height == large && scroll.contentOffset == .zero && row.contentOffset == .zero, "\(name) lets the sheet grow: \(place(shown.view).height) \(scroll.contentOffset) \(row.contentOffset)")
        drag(-300)
        check(place(shown.view).height == large && scroll.contentOffset.y + row.contentOffset.y > 200, "then something scrolls")
        scroll.contentOffset.y = 400
        row.contentOffset = .zero
        drag(100)
        check(place(shown.view).height == large && (scroll.contentOffset.y < 400) == across, "with what is around \(name) not at its top the sheet stays: \(scroll.contentOffset.y)")
        scroll.contentOffset = .zero
        if !across {
            row.contentOffset.y = 400
            drag(100)
            check(place(shown.view).height == large && row.contentOffset.y < 400, "nor does it go down with the list not at its top: \(row.contentOffset.y)")
            row.contentOffset = .zero
        }
        drag(250)
        check(place(shown.view).height == medium && scroll.contentOffset == .zero, "from their tops it goes down")
        row.removeFromSuperview()
    }
    root.dismiss(animated: false)
    finishChanges()
}
