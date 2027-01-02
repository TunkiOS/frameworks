import Foundation
import UIKit

// How a split view's columns and its inspector share its width, and take each other's place over the secondary column. The
// values are those of the system's UIKit in a window on Mac Catalyst 27.0 with a regular width.

@available(iOS 26.0, macCatalyst 26.0, *)
private final class RoomLog: NSObject, UISplitViewControllerDelegate {
    var log: [String] = []
    func splitViewController(_ svc: UISplitViewController, willChangeTo displayMode: UISplitViewController.DisplayMode) { log.append("mode \(displayMode.rawValue)") }
    func splitViewController(_ svc: UISplitViewController, willShow column: UISplitViewController.Column) { log.append("willShow \(column.rawValue)") }
    func splitViewController(_ svc: UISplitViewController, didShow column: UISplitViewController.Column) { log.append("didShow \(column.rawValue)") }
    func splitViewController(_ svc: UISplitViewController, willHide column: UISplitViewController.Column) { log.append("willHide \(column.rawValue)") }
    func splitViewController(_ svc: UISplitViewController, didHide column: UISplitViewController.Column) { log.append("didHide \(column.rawValue)") }
    func take() -> [String] { defer { log = [] }; return log }
}

@MainActor func runInspectorRoomTests() {
    guard #available(iOS 26.0, macCatalyst 26.0, *) else { return }
    let animates = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer { UIView.setAnimationsEnabled(animates) }
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 1000, height: 700)), log = RoomLog()
    window.makeKeyAndVisible()
    finishChanges()
    defer { window.isHidden = true }
    var pages: [UISplitViewController.Column: UIViewController] = [:]
    func make(_ width: CGFloat, triple: Bool = false, _ set: (UISplitViewController) -> Void = { _ in }) -> UISplitViewController {
        let split = UISplitViewController(style: triple ? .tripleColumn : .doubleColumn)
        pages = [.primary: UIViewController(), .secondary: UIViewController(), .inspector: UIViewController()]
        if triple { pages[.supplementary] = UIViewController() }
        for (column, page) in pages { split.setViewController(page, for: column) }
        set(split)
        split.delegate = log
        window.frame.size.width = width
        window.rootViewController = split
        finishChanges()
        window.layoutIfNeeded()
        log.log = []
        return split
    }
    func resize(_ width: CGFloat) { window.frame.size.width = width; window.layoutIfNeeded() }
    /// The left edge and the width of the primary, the supplementary, the secondary and the inspector column that show.
    func places() -> [[CGFloat]?] {
        [UISplitViewController.Column.primary, .supplementary, .secondary, .inspector].map { column in
            guard let view = pages[column]?.navigationController?.viewIfLoaded ?? pages[column]?.viewIfLoaded, view.window != nil else { return nil }
            return [view.frame.minX, view.frame.width]
        }
    }
    func insets() -> [CGFloat] { let insets = pages[.secondary]!.view.safeAreaInsets; return [insets.left, insets.right] }

    // The inspector takes its room from itself first, then from the primary column, and hides that when it gets too narrow.
    for (width, mode, primary, inspector) in [(800, 1, nil, 352), (1071, 1, nil, 364), (1072, 2, 312, 312), (1120, 2, 360, 312), (1180, 2, 416, 316), (1240, 2, 416, 364)]
        as [(CGFloat, Int, CGFloat?, CGFloat)] {
        let split = make(width)
        split.show(.inspector)
        check(split.displayMode.rawValue == mode && places() == [primary.map { [0, $0] }, nil, [0, width], [width - inspector, inspector]],
              "two columns and an inspector in \(width) points: \(split.displayMode.rawValue) \(places())")
        check(insets() == [primary ?? 0, inspector], "both are out of the secondary one's safe area: \(insets())")
        check(mode == 2 || log.take() == ["mode 1", "willHide 0", "didHide 0"], "the delegate hears of the primary one")
    }
    for (width, mode, primary, supplementary, inspector) in [(1100, 1, nil, nil, 364), (1101, 2, nil, 340, 312), (1288, 2, nil, 340, 364), (1289, 4, 188, 340, 312), (1400, 4, 286, 340, 325)]
        as [(CGFloat, Int, CGFloat?, CGFloat?, CGFloat)] {
        let split = make(width, triple: true)
        split.show(.inspector)
        let side = (primary ?? 0) + (supplementary.map { $0 + 1 } ?? 0)
        check(split.displayMode.rawValue == mode && places() == [primary.map { [0, $0] }, supplementary.map { [0, (primary ?? 0) + $0] }, [side, width - side], [width - inspector, inspector]],
              "three columns and an inspector in \(width) points: \(split.displayMode.rawValue) \(places())")
        log.log = []
    }
    var split = make(1000) { $0.minimumPrimaryColumnWidth = 200 }
    split.show(.inspector)
    check(split.primaryColumnWidth == 240, "with a minimum of its own the primary one stays: \(split.primaryColumnWidth)")
    split = make(700) { $0.minimumSecondaryColumnWidth = 300 }
    check(split.displayMode == .oneBesideSecondary && split.primaryColumnWidth == 400, "a secondary one that may be narrow leaves it room")
    split = make(1000) { $0.minimumSecondaryColumnWidth = 300; $0.primaryBackgroundStyle = .none }
    check(places() == [[0, 416], nil, [417, 583], nil] && insets() == [0, 0], "QUIRK: without the sidebar look the columns are a point apart: \(places())")

    // With no room beside the secondary column the inspector is over it, and so are the side columns, one or the other.
    split = make(720)
    split.show(.inspector)
    check(split.displayMode == .secondaryOnly && split.splitBehavior == .overlay && places() == [nil, nil, [0, 720], [356, 364]] && insets() == [0, 0] && log.take().isEmpty,
          "an inspector over the secondary column: \(places())")
    split.show(.primary)
    check(split.displayMode == .oneOverSecondary && places() == [[0, 416], nil, [0, 720], nil] && !split.isShowing(.inspector), "the primary one takes its place: \(places())")
    check(log.take().filter { $0.hasSuffix("4") || $0.hasPrefix("mode") } == ["mode 3", "willHide 4", "didHide 4"], "which the delegate hears")
    split.hide(.primary)
    check(places() == [nil, nil, [0, 720], nil] && split.splitBehavior == .tile, "QUIRK: it does not come back by itself")
    _ = log.take()
    resize(1400)
    check(split.isShowing(.inspector) && !split.isShowing(.primary) && log.take() == ["willShow 4", "didShow 4"], "until there is room")
    resize(720)
    check(!split.isShowing(.inspector) && log.take() == ["willHide 4", "didHide 4"], "and goes without")
    split.show(.inspector)
    split.show(.secondary)
    check(!split.isShowing(.inspector) && log.take() == ["willHide 4", "didHide 4"], "asking for the secondary one takes it away too")
    split.show(.inspector)
    resize(1400)
    check(split.splitBehavior == .tile && insets() == [0, 364], "one that was over it is beside it with room: \(insets())")

    // The overlay behavior.
    for width in [800, 1400] as [CGFloat] {
        split = make(width) { $0.preferredSplitBehavior = .overlay }
        split.show(.inspector)
        check(split.splitBehavior == .overlay && places() == [nil, nil, [0, width], [width - 364, 364]] && insets() == [0, 0], "overlay in \(width) points: \(places())")
        split.show(.primary)
        check(split.displayMode == .oneOverSecondary && places() == [[0, 416], nil, [0, width], nil], "one at a time: \(places())")
        split.show(.inspector)
        check(split.displayMode == .secondaryOnly && places()[3] != nil && places()[0] == nil, "the other way round")
        split.show(.primary)
        _ = log.take()
        split.preferredSplitBehavior = .tile
        check(places()[3] != nil && log.take().contains("willShow 4"), "beside it both show, or the inspector alone: \(places())")
    }
    check(split.displayMode == .oneBesideSecondary && insets() == [416, 364], "with room for both")
    split.preferredSplitBehavior = .overlay
    check(split.displayMode == .oneOverSecondary && !split.isShowing(.inspector), "and overlay is as it was")
    split = make(1400, triple: true) { $0.preferredSplitBehavior = .overlay }
    split.show(.inspector)
    split.show(.primary)
    finishChanges()
    check(split.displayMode == .twoOverSecondary && places() == [[0, 286], [0, 626], [0, 1400], nil] && pages[.supplementary]!.view.safeAreaInsets.left == 286, "two over it: \(places()) \(pages[.supplementary]!.view.safeAreaInsets)")
    check(log.take().filter { !$0.hasSuffix("0") } == ["mode 5", "willShow 1", "willHide 4", "didShow 1", "didHide 4"], "QUIRK: the supplementary one is told of first")
    split.show(.inspector)
    check(log.take() == ["mode 1", "willHide 1", "willHide 0", "didHide 1", "didHide 0"], "and the primary one last")
    split = make(1000) { $0.preferredSplitBehavior = .displace }
    check(split.preferredSplitBehavior == .displace && split.splitBehavior == .tile, "QUIRK: displace reads as tile")

    // Leaving a mode that is over the secondary column.
    split = make(1400)
    split.show(.inspector)
    split.preferredDisplayMode = .oneOverSecondary
    check(split.displayMode == .oneOverSecondary && !split.isShowing(.inspector), "a mode over the secondary one hides the inspector")
    split.preferredDisplayMode = .oneBesideSecondary
    check(split.displayMode == .oneBesideSecondary && split.isShowing(.inspector), "one beside it shows both")
    split.preferredDisplayMode = .oneOverSecondary
    split.preferredDisplayMode = .automatic
    check(split.displayMode == .secondaryOnly, "QUIRK: the automatic mode hides what was over it")
    split = make(1400)
    split.preferredDisplayMode = .secondaryOnly
    split.preferredDisplayMode = .automatic
    check(split.displayMode == .oneBesideSecondary, "and shows what was not")

    // The other edge.
    for (width, primary, inspector) in [(1000, nil, 364), (1200, 416, 336)] as [(CGFloat, CGFloat?, CGFloat)] {
        split = make(width)
        split.show(.inspector)
        split.primaryEdge = .trailing
        check(places() == [primary.map { [width - $0, $0] }, nil, [0, width], [0, inspector]] && insets() == [inspector, primary ?? 0], "the inspector goes to the edge the primary one left: \(places())")
        split.primaryEdge = .leading
        check(places()[3] == [width - inspector, inspector], "and back")
    }
    split = make(1000)
    split.view.semanticContentAttribute = .forceRightToLeft
    split.show(.inspector)
    check(places()[3] == [0, 364], "right to left it is at the left: \(places())")

    // A size class of the program's own tells whether the columns are collapsed, whatever the width.
    let other: UIUserInterfaceSizeClass = UIScreen.main.traitCollection.horizontalSizeClass == .compact ? .regular : .compact
    window.traitOverrides.horizontalSizeClass = other
    split = make(other == .compact ? 1000 : 650)
    check(split.isCollapsed == (other == .compact), "the size class tells: \(split.isCollapsed)")
    window.traitOverrides.remove(UITraitHorizontalSizeClass.self)
    window.layoutIfNeeded()
}
