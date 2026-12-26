import Foundation
import CoreGraphics
import UIKitPrivate

@objc @implementation
extension UISplitViewController {
    /// A split view controller read from an archive or a storyboard: its style, columns and widths, on
    /// top of a controller's own values; its children are its controllers.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        decodeSplit(from: coder)
    }

    /// Writes the style, the display mode wanted, the widths and the flags after a controller's own values.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeSplit(to: coder)
    }

    /// A classic-style split view controller.
    @objc override init() { super.init(nibName: nil, bundle: nil) }

    /// A classic-style split view controller; the nib is not read.
    @objc(initWithNibName:bundle:) override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
    }

    /// A split view controller of a style.
    @objc(initWithStyle:) init(style: UISplitViewController.Style) {
        super.init(nibName: nil, bundle: nil)
        split.style = style.rawValue
    }

    @nonobjc private let split = SplitRecord()

    /// The style given at creation.
    @objc var style: UISplitViewController.Style { UISplitViewController.Style(rawValue: split.style) ?? .unspecified }

    /// The delegate, which is not retained.
    @objc weak var delegate: (any UISplitViewControllerDelegate)?

    /// Whether a button that shows only the secondary column is offered.
    @objc var showsSecondaryOnlyButton = false

    /// The split behavior wanted. Raises an exception in the classic style.
    @objc var preferredSplitBehavior: UISplitViewController.SplitBehavior {
        get { requireColumns(); return UISplitViewController.SplitBehavior(rawValue: split.preferredBehavior) ?? .automatic }
        set { requireColumns(); split.preferredBehavior = newValue.rawValue }
    }

    /// The split behavior in use: tiled when automatic. Raises an exception in the classic style.
    @objc var splitBehavior: UISplitViewController.SplitBehavior {
        requireColumns()
        return split.preferredBehavior == 0 ? .tile : UISplitViewController.SplitBehavior(rawValue: split.preferredBehavior) ?? .tile
    }

    /// Puts a controller in a column. In the primary, supplementary and secondary columns a controller
    /// that is not a navigation controller goes in a new one. Does nothing in the classic style.
    ///
    /// QUIRK: an inspector column that shows stays on screen with a new controller, and one given its first controller is
    /// hidden; observed on Mac Catalyst 27.0, pinned by runInspectorColumnTests.
    @objc(setViewController:forColumn:) func setViewController(_ vc: UIViewController?, for column: UISplitViewController.Column) {
        guard split.style != 0, let key = SplitColumn(rawValue: column.rawValue) else { return }
        let hidesInspector = key == .inspector && vc == nil && visibleColumns().contains(key)
        if hidesInspector { delegate?.splitViewController?(self, willHide: column) }
        if key == .inspector, vc == nil || split.given[key] == nil { split.hidden.insert(key) }
        split.given[key] = vc
        let hadSheet = key == .inspector && takeDownSheet()
        if let vc, key != .compact, !(vc is UINavigationController) {
            split.shown[key] = UINavigationController(rootViewController: vc)
        } else {
            split.shown[key] = vc
        }
        if hadSheet, vc != nil, let controller = split.shown[key] { presentSheet(controller) } else { syncChildren() }
        if hidesInspector, #available(iOS 26.0, macCatalyst 26.0, *) { delegate?.splitViewController?(self, didHide: column) }
    }

    /// The controller set for a column, as it was given.
    @objc(viewControllerForColumn:) func viewController(for column: UISplitViewController.Column) -> UIViewController? {
        if split.style == 0 {
            switch column {
            case .primary: return split.classic.first
            case .secondary: return split.classic.count > 1 ? split.classic.last : nil
            default: return nil
            }
        }
        return SplitColumn(rawValue: column.rawValue).flatMap { split.given[$0] }
    }

    /// Hides a side column, telling the delegate before and after, or the inspector.
    ///
    /// QUIRK: the delegate does not hear of the inspector column's showing and hiding beside the others; observed on
    /// Mac Catalyst 27.0, pinned by runInspectorColumnTests.
    @objc(hideColumn:) func hide(_ column: UISplitViewController.Column) {
        guard let key = SplitColumn(rawValue: column.rawValue), key != .secondary, !split.hidden.contains(key) else { return }
        if key == .inspector { return showInspector(false) }
        delegate?.splitViewController?(self, willHide: column)
        split.hidden.insert(key)
        slideColumns()
        if #available(iOS 26.0, macCatalyst 26.0, *) { delegate?.splitViewController?(self, didHide: column) }
    }

    /// Shows a column, telling the delegate before and after.
    @objc(showColumn:) func show(_ column: UISplitViewController.Column) {
        guard let key = SplitColumn(rawValue: column.rawValue), split.hidden.contains(key) else { return }
        if key == .inspector { return showInspector(true) }
        delegate?.splitViewController?(self, willShow: column)
        split.hidden.remove(key)
        slideColumns()
        if #available(iOS 26.0, macCatalyst 26.0, *) { delegate?.splitViewController?(self, didShow: column) }
    }

    /// Whether a column has a controller and is not hidden.
    @objc(isShowingColumn:) func isShowing(_ column: UISplitViewController.Column) -> Bool {
        guard let key = SplitColumn(rawValue: column.rawValue) else { return false }
        return visibleColumns().contains(key)
    }

    /// The children: the list given in the classic style, else the columns' controllers in order.
    @objc var viewControllers: [UIViewController] {
        get {
            if split.style == 0 { return split.classic }
            return (SplitViewColumns.order(tripleColumn: split.style == 2) + [.inspector]).compactMap { split.shown[$0] }
        }
        set {
            var wanted: [UIViewController] = []
            for controller in newValue where !wanted.contains(where: { $0 === controller }) { wanted.append(controller) }
            if split.style == 0 {
                split.classic = wanted
            } else {
                let columns = SplitViewColumns.order(tripleColumn: split.style == 2)
                for (column, controller) in zip(columns, wanted) {
                    split.given[column] = controller
                    split.shown[column] = controller
                }
            }
            syncChildren()
        }
    }

    /// Whether a gesture shows and hides the primary column.
    @objc var presentsWithGesture = true

    /// Whether only one column shows, as it does in a compact width.
    @objc(collapsed) var isCollapsed: Bool {
        @objc(isCollapsed) get { split.collapsed }
    }

    /// The display mode wanted. Setting it asks the delegate before a change.
    @objc var preferredDisplayMode: UISplitViewController.DisplayMode {
        get { UISplitViewController.DisplayMode(rawValue: split.preferredMode) ?? .automatic }
        set {
            split.preferredMode = newValue.rawValue
            split.hidden = SplitViewColumns.hiddenColumns(preferredDisplayMode: newValue.rawValue, tripleColumn: split.style == 2)
                .union(split.hidden.intersection([.inspector]))
            slideColumns()
        }
    }

    /// The display mode in use: secondary only until the controller is on screen, then what the
    /// visible side columns amount to.
    @objc var displayMode: UISplitViewController.DisplayMode {
        guard viewIfLoaded?.window != nil, !split.collapsed else { return .secondaryOnly }
        let sides = visibleColumns().filter { $0 == .primary || $0 == .supplementary }.count
        return UISplitViewController.DisplayMode(rawValue: SplitViewColumns.displayMode(visibleSideColumns: sides)) ?? .secondaryOnly
    }

    /// A new item each time, with no target or action, that switches the display mode.
    @objc var displayModeButtonItem: UIBarButtonItem {
        UIBarButtonItem()
    }

    /// When the display mode button shows. Raises an exception in the classic style.
    @objc var displayModeButtonVisibility: UISplitViewController.DisplayModeButtonVisibility {
        get { requireColumns(); return UISplitViewController.DisplayModeButtonVisibility(rawValue: split.buttonVisibility) ?? .automatic }
        set { requireColumns(); split.buttonVisibility = newValue.rawValue }
    }

    /// The primary column's share of the width wanted, or the automatic value.
    @objc var preferredPrimaryColumnWidthFraction = SplitViewColumns.automaticDimension
    /// The primary column's width wanted, or the automatic value.
    @objc var preferredPrimaryColumnWidth = SplitViewColumns.automaticDimension
    /// The narrowest the primary column gets, or the automatic value.
    @objc var minimumPrimaryColumnWidth = SplitViewColumns.automaticDimension
    /// The widest the primary column gets, or the automatic value.
    @objc var maximumPrimaryColumnWidth = SplitViewColumns.automaticDimension

    /// The primary column's width for the controller's width, or the screen's before it has a view.
    @objc var primaryColumnWidth: CGFloat {
        SplitViewColumns.width(available: availableWidth, preferred: preferredPrimaryColumnWidth,
                               fraction: preferredPrimaryColumnWidthFraction,
                               minimum: minimumPrimaryColumnWidth, maximum: maximumPrimaryColumnWidth)
    }

    /// The supplementary column's share of the width wanted, or the automatic value.
    @objc var preferredSupplementaryColumnWidthFraction = SplitViewColumns.automaticDimension
    /// The supplementary column's width wanted, or the automatic value.
    @objc var preferredSupplementaryColumnWidth = SplitViewColumns.automaticDimension
    /// The narrowest the supplementary column gets, or the automatic value.
    @objc var minimumSupplementaryColumnWidth = SplitViewColumns.automaticDimension
    /// The widest the supplementary column gets, or the automatic value.
    @objc var maximumSupplementaryColumnWidth = SplitViewColumns.automaticDimension

    /// The supplementary column's width, zero for a style without one.
    @objc var supplementaryColumnWidth: CGFloat {
        guard split.style == 2 else { return 0 }
        return SplitViewColumns.width(available: availableWidth, preferred: preferredSupplementaryColumnWidth,
                                      fraction: preferredSupplementaryColumnWidthFraction,
                                      minimum: minimumSupplementaryColumnWidth, maximum: maximumSupplementaryColumnWidth)
    }

    /// The secondary column's share of the width wanted, or the automatic value.
    @objc var preferredSecondaryColumnWidthFraction = SplitViewColumns.automaticDimension
    /// The secondary column's width wanted, or the automatic value.
    @objc var preferredSecondaryColumnWidth = SplitViewColumns.automaticDimension
    /// The narrowest the secondary column gets, or the automatic value.
    @objc var minimumSecondaryColumnWidth = SplitViewColumns.automaticDimension {
        didSet { layoutColumns() }
    }
    /// The inspector column's share of the width wanted, or the automatic value.
    @objc var preferredInspectorColumnWidthFraction = SplitViewColumns.automaticDimension {
        didSet { layoutColumns() }
    }
    /// The inspector column's width wanted, or the automatic value.
    @objc var preferredInspectorColumnWidth = SplitViewColumns.automaticDimension {
        didSet { layoutColumns() }
    }
    /// The narrowest the inspector column gets, or the automatic value.
    @objc var minimumInspectorColumnWidth = SplitViewColumns.automaticDimension {
        didSet { layoutColumns() }
    }
    /// The widest the inspector column gets, or the automatic value.
    @objc var maximumInspectorColumnWidth = SplitViewColumns.automaticDimension {
        didSet { layoutColumns() }
    }

    /// The side the primary column is on.
    @objc var primaryEdge: UISplitViewController.PrimaryEdge = .leading

    /// Shows a controller in the primary column, unless the delegate does it: pushed when the
    /// primary controller is a navigation controller, else in its place.
    @objc(showViewController:sender:) public override func show(_ vc: UIViewController, sender: Any?) {
        if delegate?.splitViewController?(self, show: vc, sender: sender) == true { return }
        if let nav = primaryController as? UINavigationController {
            nav.pushViewController(vc, animated: true)
        } else if split.style == 0 {
            viewControllers = [vc] + split.classic.dropFirst()
        } else {
            setViewController(vc, for: .primary)
        }
    }

    /// Shows a controller in the secondary column, unless the delegate does it; when collapsed it is
    /// pushed on the primary navigation controller.
    @objc(showDetailViewController:sender:) public override func showDetailViewController(_ vc: UIViewController, sender: Any?) {
        if delegate?.splitViewController?(self, showDetail: vc, sender: sender) == true { return }
        if split.collapsed, let nav = primaryController as? UINavigationController {
            nav.pushViewController(vc, animated: true)
        } else if split.style == 0 {
            viewControllers = Array(split.classic.prefix(1)) + [vc]
        } else {
            setViewController(vc, for: .secondary)
        }
    }

    /// What is drawn behind the primary column.
    @objc var primaryBackgroundStyle: UISplitViewController.BackgroundStyle = .sidebar

    /// The controllers whose views are on screen take part in this one's appearance.
    @objc(_compatAppearingChildren) public override func _compatAppearingChildren() -> [UIViewController] {
        split.displayed
    }

    /// As the controller is about to appear, the children join and the columns are laid out.
    @objc(viewWillAppear:) public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        split.attached = true
        syncChildren()
    }

    /// The columns follow the view's size.
    @objc(viewDidLayoutSubviews) public override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        layoutColumns()
    }
}

extension UISplitViewController {
    /// Raises the exception the column-only properties raise in the classic style.
    @nonobjc fileprivate func requireColumns() {
        guard split.style == 0 else { return }
        NSException(name: .invalidArgumentException,
                    reason: "This API requires initializing the UISplitViewController with -initWithStyle:",
                    userInfo: nil).raise()
    }

    /// The width the columns share.
    @nonobjc fileprivate var availableWidth: CGFloat {
        viewIfLoaded?.bounds.width ?? UIScreen.main.bounds.width
    }

    /// The controller in the primary column.
    @nonobjc fileprivate var primaryController: UIViewController? {
        split.style == 0 ? split.classic.first : split.shown[.primary]
    }

    /// The controller shown for each column.
    @nonobjc fileprivate func controllers() -> [SplitColumn: UIViewController] {
        if split.style == 0 {
            var result: [SplitColumn: UIViewController] = [:]
            result[.primary] = split.classic.first
            if split.classic.count > 1 { result[.secondary] = split.classic.last }
            return result
        }
        return split.shown
    }

    /// The columns with a controller that are not hidden, in order; only one when collapsed.
    @nonobjc fileprivate func visibleColumns() -> [SplitColumn] {
        let present = controllers()
        let tripleColumn = split.style == 2
        if split.collapsed {
            if present[.compact] != nil { return [.compact] + (split.sheet == nil ? [] : [.inspector]) }
            return (present[.primary] != nil ? [.primary] : []) + (split.sheet == nil ? [] : [.inspector])
        }
        return (SplitViewColumns.order(tripleColumn: tripleColumn) + [.inspector]).filter {
            present[$0] != nil && ($0 == .secondary || !split.hidden.contains($0))
                && !(split.makesRoom && ($0 == .primary || $0 == .supplementary))
        }
    }

    /// Makes the shown controllers this one's children once it is on screen; before that they wait,
    /// as they do on the system.
    @nonobjc fileprivate func syncChildren() {
        guard split.attached else { return }
        let wanted = controllers().values.filter { $0 !== split.sheet }
        for child in children where !wanted.contains(where: { $0 === child }) {
            child.willMove(toParent: nil)
            child.viewIfLoaded?.removeFromSuperview()
            child.removeFromParent()
        }
        for controller in wanted where controller.parent !== self {
            addChild(controller)
            controller.didMove(toParent: self)
        }
        layoutColumns()
    }

    /// Lays the columns out after one was shown or hidden: side columns slide over their edge, and the others take the
    /// room or give it.
    @nonobjc fileprivate func slideColumns() {
        guard split.attached, isViewAppeared, !split.collapsed, UIView.areAnimationsEnabled, let container = viewIfLoaded else { return layoutColumns() }
        let old = split.displayed.compactMap(\.viewIfLoaded), new = visibleColumns()
        let shown = split.shown.filter { new.contains($0.key) }.compactMap(\.value.viewIfLoaded)
        for view in old where !shown.contains(where: { $0 === view }) { view.slideOutPicture(by: columnExit(view.frame, in: container)) }
        UIView.animate(withDuration: UIView.slideDuration, delay: 0, options: .allowUserInteraction, animations: { self.layoutColumns() }, completion: nil)
        for controller in split.displayed {
            guard let view = controller.viewIfLoaded, !old.contains(where: { $0 === view }) else { continue }
            view.layer.removeAllAnimations()
            view.slideIn(from: columnExit(view.frame, in: container))
        }
    }

    /// How far a column at a side moves to be out of sight.
    @nonobjc private func columnExit(_ frame: CGRect, in container: UIView) -> CGPoint {
        CGPoint(x: frame.midX < container.bounds.midX ? -frame.maxX : container.bounds.maxX - frame.minX, y: 0)
    }

    /// Places the visible columns' views side by side, collapsing below a regular width.
    @nonobjc fileprivate func layoutColumns() {
        guard split.attached, let container = viewIfLoaded else { return }
        let collapse = BarSizes.isCompactWidth(container.bounds.width)
        if collapse != split.collapsed {
            split.collapsed = collapse
            if !collapse, takeDownSheet() { split.hidden.remove(.inspector); return syncChildren() }
            if collapse { delegate?.splitViewControllerDidCollapse?(self) } else { delegate?.splitViewControllerDidExpand?(self) }
        }
        let present = controllers()
        var widths: [SplitColumn: CGFloat] = [:]
        widths[.primary] = primaryColumnWidth
        widths[.supplementary] = supplementaryColumnWidth
        let inspector = placeInspector(&widths, in: container.bounds)
        let visible = visibleColumns().filter { $0 != .inspector }
        let ordered = primaryEdge == .trailing ? Array(visible.reversed()) : visible
        var frames = SplitViewColumns.frames(visible: ordered, widths: widths, bounds: container.bounds)
        // The secondary column keeps its frame; the inspector over its trailing side is out of its safe area.
        frames[.inspector] = inspector?.frame
        var shown: [UIViewController] = []
        for (column, controller) in present {
            if controller === split.sheet { continue }
            guard let frame = frames[column] else {
                controller.viewIfLoaded?.removeFromSuperview()
                continue
            }
            let content = controller.view!
            content.frame = frame
            if content.superview !== container { container.addSubview(content) }
            if column == .secondary { content.setBarInsets(UIEdgeInsets(top: 0, left: 0, bottom: 0, right: inspector?.inset ?? 0)) }
            shown.append(controller)
        }
        if inspector != nil, let view = present[.inspector]?.viewIfLoaded { container.bringSubview(toFront: view) }
        let old = split.displayed
        split.displayed = shown
        guard isViewAppeared else { return }
        for controller in shown where !controller.isViewAppeared && !old.contains(where: { $0 === controller }) { controller._compatAppear(animated: false) }
        for controller in old where controller.isViewAppeared && !shown.contains(where: { $0 === controller }) && controller.parent === self {
            controller._compatDisappear(animated: false)
        }
    }

    // MARK: The inspector

    /// Where the inspector column goes when it shows, and what it takes from the secondary column's safe area. The
    /// side columns become narrower for it, or are hidden while it needs their room.
    @nonobjc private func placeInspector(_ widths: inout [SplitColumn: CGFloat], in bounds: CGRect) -> (frame: CGRect, inset: CGFloat)? {
        guard !split.collapsed, split.shown[.inspector] != nil, !split.hidden.contains(.inspector) else {
            makeRoom(false)
            return nil
        }
        let sides = [SplitColumn.primary, .supplementary].filter { split.shown[$0] != nil && !split.hidden.contains($0) }
        let least = [.primary: minimumPrimaryColumnWidth, .supplementary: minimumSupplementaryColumnWidth] as [SplitColumn: CGFloat]
        func minimum(_ column: SplitColumn) -> CGFloat { min(least[column]! >= 0 ? least[column]! : SplitViewColumns.defaultMinimum, widths[column] ?? 0) }
        // The widths a program sets are there from iOS 26 on.
        var preferred = SplitViewColumns.automaticDimension, fraction = preferred, narrowest = preferred, widest = preferred, secondary = preferred
        if #available(iOS 26.0, macCatalyst 26.0, *) {
            (preferred, fraction) = (preferredInspectorColumnWidth, preferredInspectorColumnWidthFraction)
            (narrowest, widest, secondary) = (minimumInspectorColumnWidth, maximumInspectorColumnWidth, minimumSecondaryColumnWidth)
        }
        let wanted = SplitViewColumns.inspectorWidth(available: bounds.width, preferred: preferred, fraction: fraction, minimum: narrowest, maximum: widest)
        let placed = SplitViewColumns.placeInspector(available: bounds.width, sides: sides.reduce(0) { $0 + (widths[$1] ?? 0) },
                                                     minimumSides: sides.reduce(0) { $0 + minimum($1) }, wanted: wanted,
                                                     minimum: narrowest, secondaryMinimum: secondary)
        if let room = placed.sides {
            var over = sides.reduce(0) { $0 + (widths[$1] ?? 0) } - room
            for column in sides where over > 0 {
                let given = min(over, (widths[column] ?? 0) - minimum(column))
                widths[column]? -= given
                over -= given
            }
        }
        makeRoom(placed.sides == nil && !sides.isEmpty)
        return (CGRect(x: bounds.maxX - placed.width, y: bounds.minY, width: placed.width, height: bounds.height), placed.overlays ? 0 : placed.width)
    }

    /// Hides the side columns while the inspector needs their room, and shows them again after, telling the delegate.
    @nonobjc private func makeRoom(_ hides: Bool) {
        guard split.makesRoom != hides else { return }
        let sides = [SplitColumn.primary, .supplementary].filter { split.shown[$0] != nil && !split.hidden.contains($0) }
        let columns = sides.compactMap { Column(rawValue: $0.rawValue) }
        let mode = hides ? 1 : SplitViewColumns.displayMode(visibleSideColumns: sides.count)
        delegate?.splitViewController?(self, willChangeTo: DisplayMode(rawValue: mode) ?? .secondaryOnly)
        for column in columns { hides ? delegate?.splitViewController?(self, willHide: column) : delegate?.splitViewController?(self, willShow: column) }
        split.makesRoom = hides
        guard #available(iOS 26.0, macCatalyst 26.0, *) else { return }
        for column in columns { hides ? delegate?.splitViewController?(self, didHide: column) : delegate?.splitViewController?(self, didShow: column) }
    }

    /// Shows or hides the inspector: a column beside the others, or a sheet over a collapsed split view.
    @nonobjc fileprivate func showInspector(_ shows: Bool) {
        guard let controller = split.shown[.inspector] else { return }
        guard split.collapsed, #available(iOS 26.0, macCatalyst 26.0, *) else {
            if shows { split.hidden.remove(.inspector) } else { split.hidden.insert(.inspector) }
            return layoutColumns()
        }
        if shows {
            guard presentedViewController == nil else { return }
            delegate?.splitViewController?(self, willShow: .inspector)
            presentSheet(controller)
            delegate?.splitViewController?(self, didShow: .inspector)
        } else {
            delegate?.splitViewController?(self, willHide: .inspector)
            split.hidden.insert(.inspector)
            takeDownSheet()
            syncChildren()
            delegate?.splitViewController?(self, didHide: .inspector)
        }
    }

    /// Presents the inspector over the collapsed split view, which takes the column as hidden once the sheet is gone,
    /// whoever dismisses it.
    @nonobjc private func presentSheet(_ controller: UIViewController) {
        split.sheet = controller
        split.hidden.remove(.inspector)
        syncChildren()
        controller.modalPresentationStyle = .pageSheet
        controller.presentationRecord.dismissal = { [weak self, weak controller] ended in
            guard let self, let controller, self.split.sheet === controller, #available(iOS 26.0, macCatalyst 26.0, *) else { return }
            guard ended else { self.delegate?.splitViewController?(self, willHide: .inspector); return }
            controller.presentationRecord.dismissal = nil
            self.split.sheet = nil
            self.split.hidden.insert(.inspector)
            self.syncChildren()
            self.delegate?.splitViewController?(self, didHide: .inspector)
        }
        present(controller, animated: true, completion: nil)
    }

    /// Dismisses the inspector's sheet, if it is up; returns whether it was.
    @discardableResult @nonobjc fileprivate func takeDownSheet() -> Bool {
        guard let sheet = split.sheet else { return false }
        split.sheet = nil
        sheet.presentationRecord.dismissal = nil
        if sheet.presentingViewController != nil { sheet.dismiss(animated: true, completion: nil) }
        return true
    }
}

@objc(UISplitViewController) @implementation
extension UIViewController {
    /// The nearest split view controller above this one, if any.
    @objc var splitViewController: UISplitViewController? {
        var current = parent
        while let controller = current {
            if let found = controller as? UISplitViewController { return found }
            current = controller.parent
        }
        return nil
    }

    /// Merges a secondary controller into this one when a split view collapses: a navigation
    /// controller pushes it; other controllers do nothing.
    @objc(collapseSecondaryViewController:forSplitViewController:)
    func collapseSecondaryViewController(_ secondaryViewController: UIViewController, for splitViewController: UISplitViewController) {
        (self as? UINavigationController)?.pushViewController(secondaryViewController, animated: false)
    }

    /// The secondary controller given up when a split view expands: a navigation controller pops
    /// its top one; other controllers give up none.
    @objc(separateSecondaryViewControllerForSplitViewController:)
    func separateSecondaryViewController(for splitViewController: UISplitViewController) -> UIViewController? {
        guard let nav = self as? UINavigationController, nav.viewControllers.count > 1 else { return nil }
        return nav.popViewController(animated: false)
    }
}

/// A split view controller's values, in an object of their own.
final class SplitRecord {
    var style = 0
    var classic: [UIViewController] = []
    var given: [SplitColumn: UIViewController] = [:]
    var shown: [SplitColumn: UIViewController] = [:]
    var hidden: Set<SplitColumn> = [.inspector]
    /// Whether the side columns are hidden because the inspector needs their room.
    var makesRoom = false
    /// The inspector's controller while a collapsed split view presents it.
    var sheet: UIViewController?
    var preferredMode = 0
    var preferredBehavior = 0
    var buttonVisibility = 0
    var collapsed = false
    var attached = false
    var displayed: [UIViewController] = []
}

// A split view controller in an archive. The keys, and which values are written and read, were recorded
// from the system's UIKit on Mac Catalyst 27.0 by archiving and decoding split view controllers and by
// reading storyboards compiled by ibtool; Tests/ContainerArchivingTests.swift pins them.
private enum SplitArchiveKey {
    static let displayMode = "UISplitViewControllerPreferredDisplayMode"
    static let behavior = "UISplitViewControllerPreferredSplitBehavior"
    static let primaryFraction = "UISplitViewControllerPreferredPrimaryColumnWidthFraction"
    static let primaryWidth = "UISplitViewControllerPreferredPrimaryColumnWidth"
    static let primaryMaximum = "UISplitViewControllerMaximumPrimaryColumnWidth"
    static let primaryMinimum = "UISplitViewControllerMinimumPrimaryColumnWidth"
    static let supplementaryFraction = "UISplitViewControllerPreferredSupplementaryColumnWidthFraction"
    static let supplementaryWidth = "UISplitViewControllerPreferredSupplementaryColumnWidth"
    static let supplementaryMaximum = "UISplitViewControllerMaximumSupplementaryColumnWidth"
    static let supplementaryMinimum = "UISplitViewControllerMinimumSupplementaryColumnWidth"
    static let edge = "UISplitViewControllerPrimaryEdge"
    static let gesture = "UISplitViewControllerPresentsWithGesture"
    static let secondaryOnlyButton = "UISplitViewControllerShowsSecondaryOnlyButton"
    static let extraWide = "UISplitViewControllerUsesExtraWidePrimaryColumn"
    static let style = "UISplitViewControllerStyle"
    static let background = "UISplitViewControllerPrimaryBackgroundStyle"
}

extension UISplitViewController {
    /// Reads the style first, then the controllers from the children, the widths and the flags.
    @nonobjc fileprivate func decodeSplit(from coder: NSCoder) {
        typealias Key = SplitArchiveKey
        func width(_ key: String) -> CGFloat? { coder.containsValue(forKey: key) ? CGFloat(coder.decodeDouble(forKey: key)) : nil }
        split.style = coder.decodeInteger(forKey: Key.style)
        let listed = children
        if !listed.isEmpty {
            for child in listed { child.state.parent = self }
            viewControllers = listed
        }
        if coder.containsValue(forKey: Key.displayMode) { preferredDisplayMode = DisplayMode(rawValue: coder.decodeInteger(forKey: Key.displayMode)) ?? .automatic }
        if coder.containsValue(forKey: Key.behavior) { split.preferredBehavior = coder.decodeInteger(forKey: Key.behavior) }
        if let value = width(Key.primaryFraction) { preferredPrimaryColumnWidthFraction = value }
        if let value = width(Key.primaryWidth) { preferredPrimaryColumnWidth = value }
        if let value = width(Key.primaryMaximum) { maximumPrimaryColumnWidth = value }
        if let value = width(Key.primaryMinimum) { minimumPrimaryColumnWidth = value }
        if let value = width(Key.supplementaryFraction) { preferredSupplementaryColumnWidthFraction = value }
        if let value = width(Key.supplementaryWidth) { preferredSupplementaryColumnWidth = value }
        if let value = width(Key.supplementaryMaximum) { maximumSupplementaryColumnWidth = value }
        if let value = width(Key.supplementaryMinimum) { minimumSupplementaryColumnWidth = value }
        if coder.containsValue(forKey: Key.edge) { primaryEdge = PrimaryEdge(rawValue: coder.decodeInteger(forKey: Key.edge)) ?? .leading }
        if coder.containsValue(forKey: Key.gesture) { presentsWithGesture = coder.decodeBool(forKey: Key.gesture) }
        if coder.containsValue(forKey: Key.secondaryOnlyButton) { showsSecondaryOnlyButton = coder.decodeBool(forKey: Key.secondaryOnlyButton) }
        if coder.containsValue(forKey: Key.background) {
            primaryBackgroundStyle = BackgroundStyle(rawValue: coder.decodeInteger(forKey: Key.background)) ?? .sidebar
        }
    }

    /// Writes the values that differ from their defaults, then the edge, the flags and the style, which
    /// are always written.
    @nonobjc fileprivate func encodeSplit(to coder: NSCoder) {
        typealias Key = SplitArchiveKey
        func write(_ value: CGFloat, _ key: String) {
            if value != SplitViewColumns.automaticDimension { coder.encode(Double(value), forKey: key) }
        }
        if split.preferredMode != 0 { coder.encode(split.preferredMode, forKey: Key.displayMode) }
        if split.style != 0, split.preferredBehavior != 0 { coder.encode(split.preferredBehavior, forKey: Key.behavior) }
        write(preferredPrimaryColumnWidthFraction, Key.primaryFraction)
        write(preferredPrimaryColumnWidth, Key.primaryWidth)
        write(maximumPrimaryColumnWidth, Key.primaryMaximum)
        write(minimumPrimaryColumnWidth, Key.primaryMinimum)
        write(preferredSupplementaryColumnWidthFraction, Key.supplementaryFraction)
        write(preferredSupplementaryColumnWidth, Key.supplementaryWidth)
        write(maximumSupplementaryColumnWidth, Key.supplementaryMaximum)
        write(minimumSupplementaryColumnWidth, Key.supplementaryMinimum)
        coder.encode(primaryEdge.rawValue, forKey: Key.edge)
        coder.encode(presentsWithGesture, forKey: Key.gesture)
        coder.encode(showsSecondaryOnlyButton, forKey: Key.secondaryOnlyButton)
        coder.encode(false, forKey: Key.extraWide)
        coder.encode(split.style, forKey: Key.style)
        coder.encode(primaryBackgroundStyle.rawValue, forKey: Key.background)
    }
}
