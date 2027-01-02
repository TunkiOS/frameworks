import Foundation
import UIKit

// The side columns of a split view beside the secondary one, over it, or gone for want of room. "(system)" as in a window on
// Mac Catalyst 27.0 with a regular width.

private final class SplitLog: NSObject, UISplitViewControllerDelegate {
    var log: [String] = []
    func splitViewController(_ svc: UISplitViewController, willChangeTo displayMode: UISplitViewController.DisplayMode) { log.append("mode \(displayMode.rawValue)") }
    func splitViewController(_ svc: UISplitViewController, willShow column: UISplitViewController.Column) { log.append("show \(column.rawValue)") }
    func splitViewController(_ svc: UISplitViewController, willHide column: UISplitViewController.Column) { log.append("hide \(column.rawValue)") }
    func splitViewController(_ svc: UISplitViewController, didShow column: UISplitViewController.Column) { dids.append("show \(column.rawValue)") }
    func splitViewController(_ svc: UISplitViewController, didHide column: UISplitViewController.Column) { dids.append("hide \(column.rawValue)") }
    var dids: [String] = []
    func take() -> [String] { defer { log = [] }; return log }
}

@MainActor func runSplitOverlayTests() {
    guard #available(iOS 26.0, macCatalyst 26.0, *) else { return }
    let animates = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer { UIView.setAnimationsEnabled(animates) }
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 1000, height: 700)), log = SplitLog()
    window.makeKeyAndVisible()
    finishChanges()
    defer { window.isHidden = true }
    var columns: [UIViewController] = []
    func make(_ width: CGFloat, triple: Bool = false, _ set: (UISplitViewController) -> Void = { _ in }) -> UISplitViewController {
        let split = UISplitViewController(style: triple ? .tripleColumn : .doubleColumn)
        columns = (0..<3).map { _ in UIViewController() }
        split.setViewController(columns[0], for: .primary)
        if triple { split.setViewController(columns[1], for: .supplementary) }
        split.setViewController(columns[2], for: .secondary)
        set(split)
        split.delegate = log
        window.frame.size.width = width
        window.rootViewController = split
        finishChanges()
        window.layoutIfNeeded()
        log.log = []
        return split
    }
    /// The frame of a column across, nil for one that does not show.
    func across(_ column: Int) -> [CGFloat]? {
        guard let view = columns[column].navigationController?.viewIfLoaded, view.window != nil else { return nil }
        return [view.frame.minX, view.frame.width]
    }
    func resize(_ width: CGFloat) { window.frame.size.width = width; window.layoutIfNeeded() }

    // Room beside the secondary column.
    for (width, mode, primary) in [(759, 1, 416), (760, 2, 312), (800, 2, 352), (1000, 2, 416)] as [(CGFloat, Int, CGFloat)] {
        let split = make(width)
        check(split.displayMode.rawValue == mode && split.primaryColumnWidth == primary, "two columns in \(width) points (system): \(split.displayMode.rawValue) \(split.primaryColumnWidth)")
        check(split.isShowing(.primary) == (mode == 2) && across(0) == (mode == 2 ? [0, primary] : nil), "the primary one's place: \(String(describing: across(0)))")
    }
    for (width, mode, primary) in [(788, 1, 286), (789, 2, 286), (976, 2, 286), (977, 4, 188), (1000, 4, 211), (1330, 4, 286)] as [(CGFloat, Int, CGFloat)] {
        let split = make(width, triple: true)
        check(split.displayMode.rawValue == mode && split.primaryColumnWidth == primary, "three columns in \(width) points (system): \(split.displayMode.rawValue) \(split.primaryColumnWidth)")
        check(split.supplementaryColumnWidth == (mode == 4 ? primary + 340 : 340), "QUIRK: the supplementary one's width counts the primary one's (system): \(split.supplementaryColumnWidth)")
        check(across(1) == (mode == 1 ? nil : [0, mode == 4 ? primary + 340 : 340]) && (across(0) != nil) == (mode == 4), "the supplementary one goes before the primary, and on under it (system): \(String(describing: across(1)))")
        check(mode != 4 || across(2)![0] == primary + 341, "a point from the secondary one (system): \(String(describing: across(2)))")
    }

    // Over it.
    var split = make(720)
    split.show(.primary)
    check(split.displayMode == .oneOverSecondary && split.splitBehavior == .overlay && split.isShowing(.primary) && split.isShowing(.secondary), "one shown without room is over the secondary (system)")
    check(across(0) == [0, 416] && across(2) == [0, 720], "which keeps its width (system): \(String(describing: across(0))) \(String(describing: across(2)))")
    check(columns[2].view.safeAreaInsets.left == 0, "and its safe area (system)")
    check(log.take().first == "mode 3", "the delegate hears of the mode (system)")
    let views = split.view.subviews, over = columns[0].navigationController!.view!, under = columns[2].navigationController!.view!
    check(views.firstIndex(of: over)! > views.firstIndex(of: under)!, "it is in front (system)")
    Finger(window, 600, 300, at: 60_000).up(at: 60_000.05)
    check(split.displayMode == .secondaryOnly && !split.isShowing(.primary) && across(0) == nil && log.take() == ["mode 1", "hide 0"], "a touch beside it takes it away")
    check(split.splitBehavior == .tile, "QUIRK: the behavior is tile again (system)")
    split.show(.primary)
    log.log = []
    split.show(.secondary)
    check(split.displayMode == .secondaryOnly && log.take() == ["mode 1", "hide 0"], "and so does showing the secondary column (system)")
    split.show(.primary)
    log.log = []
    resize(1000)
    check(split.displayMode == .oneBesideSecondary && across(0) == [0, 416] && across(2) == [0, 1000] && columns[2].view.safeAreaInsets.left == 416 && log.take() == ["mode 2"],
          "a wider one has it beside, over the secondary one's side that is out of its safe area (system): \(String(describing: across(2)))")
    resize(720)
    check(split.displayMode == .secondaryOnly && log.take() == ["mode 1", "hide 0"], "and a narrower one not at all (system)")
    resize(1000)
    check(log.take() == ["mode 2", "show 0"], "until there is room again")
    log.dids = []
    resize(720)
    resize(1000)
    check(log.dids == ["hide 0", "show 0"], "the delegate hears after it too (system): \(log.dids)")
    resize(720)
    _ = log.take()
    split.hide(.primary)
    check(log.take().isEmpty, "hiding one that is out of sight does nothing (system)")
    resize(1000)
    check(split.displayMode == .oneBesideSecondary, "and it comes back with the room (system)")
    split.hide(.primary)
    resize(720)
    resize(1000)
    check(split.displayMode == .secondaryOnly, "one the program hid stays hidden (system)")

    // The display modes, set on screen.
    let results: [(CGFloat, Bool, [Int: Int])] = [
        (720, false, [1: 1, 2: 3, 3: 3, 4: 3, 5: 3, 6: 3]), (1000, false, [1: 1, 2: 2, 3: 3, 4: 2, 5: 3, 6: 2]),
        (720, true, [1: 1, 2: 3, 3: 3, 4: 5, 5: 5, 6: 5]), (1330, true, [1: 1, 2: 2, 3: 3, 4: 4, 5: 5, 6: 4]),
    ]
    for (width, triple, modes) in results {
        for (wanted, result) in modes.sorted(by: { $0.key < $1.key }) {
            split = make(width, triple: triple)
            split.preferredDisplayMode = .secondaryOnly
            log.log = []
            split.preferredDisplayMode = .init(rawValue: wanted)!
            window.layoutIfNeeded()
            check(split.displayMode.rawValue == result && log.take().first == (result == 1 ? nil : "mode \(result)"),
                  "mode \(wanted) in \(width) points, three columns \(triple) (system): \(split.displayMode.rawValue) \(result)")
        }
    }
    // Before that one over the secondary waits to be shown.
    split = make(1000) { $0.preferredDisplayMode = .oneOverSecondary }
    check(split.displayMode == .secondaryOnly, "a mode that is over the secondary column starts without (system)")
    split.show(.primary)
    check(split.displayMode == .oneOverSecondary && across(2) == [0, 1000], "and shows over it (system)")

    // The overlay behavior.
    split = make(1000) { $0.preferredSplitBehavior = .overlay }
    check(split.displayMode == .secondaryOnly && split.preferredSplitBehavior == .overlay, "overlay starts with the secondary column alone (system): \(split.displayMode.rawValue) \(split.preferredSplitBehavior.rawValue)")
    split.show(.primary)
    check(split.displayMode == .oneOverSecondary && across(0) == [0, 416], "over which the other comes (system)")
    split.preferredSplitBehavior = .tile
    window.layoutIfNeeded()
    check(split.displayMode == .oneBesideSecondary && across(2) == [0, 1000] && columns[2].view.safeAreaInsets.left == 416, "tile puts it beside (system)")
    split.preferredSplitBehavior = .overlay
    window.layoutIfNeeded()
    check(split.displayMode == .oneOverSecondary && across(2) == [0, 1000], "and overlay over it again (system)")
    split = make(1000) { $0.preferredSplitBehavior = .overlay; $0.preferredDisplayMode = .oneBesideSecondary }
    check(split.displayMode == .oneBesideSecondary, "a mode that is beside counts more (system)")

    // Three columns.
    split = make(850, triple: true)
    split.show(.primary)
    check(split.displayMode == .twoOverSecondary && across(0) == [0, 286] && across(1) == [0, 340] && across(2) == [341, 509], "the primary over the supplementary (system): \(String(describing: across(2)))")
    split.hide(.primary)
    check(split.displayMode == .oneBesideSecondary, "and away")
    split = make(720, triple: true)
    split.show(.primary)
    finishChanges()
    check(split.displayMode == .twoOverSecondary && across(0) == [0, 286] && across(1) == [0, 626] && columns[1].view.safeAreaInsets.left == 286 && across(2) == [0, 720], "both over the secondary (system): \(String(describing: across(1)))")
    split.hide(.primary)
    check(split.displayMode == .oneOverSecondary && across(1) == [0, 340], "the supplementary stays (system): \(split.displayMode.rawValue) \(String(describing: across(1)))")

    // The other side.
    split = make(720) { $0.primaryEdge = .trailing }
    split.show(.primary)
    check(across(0) == [304, 416], "at the trailing edge (system): \(String(describing: across(0)))")
    split = make(720) { $0.view.semanticContentAttribute = .forceRightToLeft }
    split.show(.primary)
    check(across(0) == [304, 416], "in a right-to-left one too (system): \(String(describing: across(0)))")
    split = make(1000) { $0.view.semanticContentAttribute = .forceRightToLeft }
    check(across(0) == [584, 416] && across(2) == [0, 1000] && columns[2].view.safeAreaInsets.right == 416, "also beside (system): \(String(describing: across(0)))")

    // A swipe from the edge.
    split = make(720)
    func swipe(_ start: CGFloat, _ time: TimeInterval) {
        let finger = Finger(window, start, 300, at: time)
        for step in 1...5 { finger.move(start + CGFloat(step) * 30, 300, at: time + Double(step) * 0.02) }
        finger.up(at: time + 0.2)
    }
    swipe(200, 60_100)
    check(split.displayMode == .secondaryOnly, "a swipe elsewhere shows nothing")
    swipe(2, 60_200)
    check(split.displayMode == .oneOverSecondary, "one from the edge shows the primary column")
    split.show(.secondary)
    split.presentsWithGesture = false
    swipe(2, 60_300)
    check(split.displayMode == .secondaryOnly, "unless gestures are not wanted")

    // From the other edge, once the columns are there.
    split.presentsWithGesture = true
    func swipeBack(_ start: CGFloat, _ time: TimeInterval) {
        let finger = Finger(window, start, 300, at: time)
        for step in 1...5 { finger.move(start - CGFloat(step) * 30, 300, at: time + Double(step) * 0.02) }
        finger.up(at: time + 0.2)
    }
    split.show(.primary)
    split.primaryEdge = .trailing
    check(across(0) == [304, 416], "a column on screen goes to the trailing edge at once (system): \(String(describing: across(0)))")
    split.show(.secondary)
    swipe(2, 60_400)
    check(split.displayMode == .secondaryOnly, "a swipe from the leading edge shows nothing then")
    swipeBack(718, 60_500)
    check(split.displayMode == .oneOverSecondary && across(0) == [304, 416], "and one from the trailing edge does")
    split.show(.secondary)
    split.view.semanticContentAttribute = .forceRightToLeft
    window.layoutIfNeeded()
    swipeBack(718, 60_600)
    check(split.displayMode == .secondaryOnly, "right to left the trailing edge is at the left")
    swipe(2, 60_700)
    check(split.displayMode == .oneOverSecondary && across(0) == [0, 416], "where the swipe starts: \(String(describing: across(0)))")
}
