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

    /// A classic-style split view controller; the nib is not read.
    ///
    /// QUIRK: its automatic presentation style reads as custom; observed on Mac Catalyst 27.0, pinned by
    /// runSplitDefaultTests.
    @objc(initWithNibName:bundle:) override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        state.automaticStyle = .custom
    }

    /// A split view controller of a column style. The classic style raises NSInternalInconsistencyException.
    ///
    /// QUIRK: the exception was observed on Mac Catalyst 27.0, pinned by runSplitDefaultTests.
    @objc(initWithStyle:) init(style: UISplitViewController.Style) {
        super.init(nibName: nil, bundle: nil)
        if style == .unspecified {
            NSException(name: .internalInconsistencyException,
                        reason: "The unspecified style is that of a split view controller made with init; initWithStyle: takes a column style",
                        userInfo: nil).raise()
        }
        split.style = style.rawValue
    }

    @nonobjc final let split = SplitRecord()

    /// The style given at creation.
    @objc var style: UISplitViewController.Style { UISplitViewController.Style(rawValue: split.style) ?? .unspecified }

    /// The delegate, which is not retained.
    @objc weak var delegate: (any UISplitViewControllerDelegate)?

    // QUIRK: in the classic style, everything that is about a column other than the primary one raises, read or set;
    // observed on Mac Catalyst 27.0, pinned by runSplitDefaultTests.

    /// Whether a button that shows only the secondary column is offered. Raises an exception in the classic style.
    @objc var showsSecondaryOnlyButton: Bool {
        get { requireColumns(); return split.secondaryOnlyButton }
        set { requireColumns(); split.secondaryOnlyButton = newValue }
    }

    /// The split behavior wanted. Raises an exception in the classic style.
    @objc var preferredSplitBehavior: UISplitViewController.SplitBehavior {
        get { requireColumns(); return UISplitViewController.SplitBehavior(rawValue: split.preferredBehavior) ?? .automatic }
        set {
            requireColumns()
            change {
                split.preferredBehavior = newValue.rawValue
                // An inspector over the secondary column, which shows alone there, stays.
                split.over = split.onScreen && split.prefersOver && !split.covering ? $0 : split.covering ? [] : split.over
            }
        }
    }

    /// The split behavior in use: that columns are over the secondary one while side columns or the inspector are, else that
    /// they are beside it. Raises an exception in the classic style.
    ///
    /// QUIRK: with no side column over the secondary one it is tile, also where overlay or displace is preferred; observed on Mac Catalyst
    /// 27.0, pinned by runSplitOverlayTests and runInspectorRoomTests.
    @objc var splitBehavior: UISplitViewController.SplitBehavior {
        requireColumns()
        if viewIfLoaded?.window == nil, split.preferredBehavior != 0 { return preferredSplitBehavior }
        return !split.over.isEmpty || inspectorCovers ? .overlay : .tile
    }

    /// Puts a controller in a column. In the primary, supplementary and secondary columns a controller
    /// that is not a navigation controller goes in a new one. Raises an exception in the classic style.
    ///
    /// QUIRK: an inspector column that shows stays on screen with a new controller, and one given its first controller is
    /// hidden; observed on Mac Catalyst 27.0, pinned by runInspectorColumnTests.
    @objc(setViewController:forColumn:) func setViewController(_ vc: UIViewController?, for column: UISplitViewController.Column) {
        requireColumns()
        guard let key = SplitColumn(rawValue: column.rawValue) else { return }
        let hidesInspector = key == .inspector && vc == nil && visibleColumns().contains(key)
        if hidesInspector { delegate?.splitViewController?(self, willHide: column) }
        if key == .inspector, vc == nil || split.given[key] == nil { split.hidden.insert(key) }
        // The controller there was leaves the navigation controller made for it, and hears that it does.
        if let old = split.given[key], old !== vc, let made = split.shown[key] as? UINavigationController, made !== old {
            made.setViewControllers([], animated: false)
            made.settleStack()
        }
        split.given[key] = vc
        let before = split.shown[key]
        let hadSheet = key == .inspector && takeDownSheet()
        split.shown[key] = vc
        if split.attached { wrap(key) }
        if split.collapsed, key != .inspector { restack(key, in: before) }
        if hadSheet, vc != nil, let controller = split.shown[key] { presentSheet(controller) } else { atOnce { syncChildren() } }
        if hidesInspector, #available(iOS 26.0, macCatalyst 26.0, *) { delegate?.splitViewController?(self, didHide: column) }
    }

    /// The controller set for a column, as it was given. Raises an exception in the classic style.
    @objc(viewControllerForColumn:) func viewController(for column: UISplitViewController.Column) -> UIViewController? {
        requireColumns()
        return SplitColumn(rawValue: column.rawValue).flatMap { split.given[$0] }
    }

    /// Hides a side column, telling the delegate before and after, or the inspector. Raises an exception in the classic style.
    ///
    /// QUIRK: the delegate does not hear of the inspector column's showing and hiding beside the others, and a side column
    /// that is out of sight for want of room is left to come back when there is; observed on Mac Catalyst 27.0, pinned by
    /// runInspectorColumnTests.
    @objc(hideColumn:) func hide(_ column: UISplitViewController.Column) {
        requireColumns()
        guard let key = SplitColumn(rawValue: column.rawValue), key != .secondary || split.collapsed, !split.hidden.contains(key) else { return }
        guard key != .inspector || split.collapsed else {
            // One that a side column over the secondary one put out of sight is not hidden by this, and comes back.
            guard visibleColumns().contains(.inspector) else { return }
            return change(quietly: true) { _ in
                split.hidden.insert(.inspector)
                split.covering = false
            }
        }
        if key == .inspector { return showInspectorSheet(false) }
        if split.collapsed { return hideStacked(key) }
        guard !isCrowdedOut(key) else { return }
        change(telling: column) { _ in
            split.hidden.insert(key)
            split.over.remove(key)
        }
    }

    /// Shows a column, telling the delegate before and after: a side column beside the secondary one where there is room,
    /// else over it, and the secondary one or the inspector by hiding those over the secondary one. Raises an exception in
    /// the classic style.
    ///
    /// QUIRK: an inspector with no room beside the secondary column is over it too, and there the inspector and the side
    /// columns take each other's place; observed on Mac Catalyst 27.0, pinned by runSplitOverlayTests, runInspectorColumnTests
    /// and runInspectorRoomTests.
    @objc(showColumn:) func show(_ column: UISplitViewController.Column) {
        requireColumns()
        guard let key = SplitColumn(rawValue: column.rawValue) else { return }
        if split.collapsed, key != .inspector { return showStacked(key) }
        if key == .secondary { return hideOverlays() }
        if key == .inspector {
            guard !split.collapsed else { return split.hidden.contains(key) ? showInspectorSheet(true) : () }
            guard split.shown[.inspector] != nil else { return }
            return change(quietly: true) { _ in
                split.hidden.remove(.inspector)
                split.over = []
                split.covering = !room.inspectorFits
            }
        }
        guard split.hidden.contains(key) || isCrowdedOut(key) else { return }
        change(telling: column) { _ in
            split.hidden.remove(key)
            var beside = room.beside
            guard split.onScreen, !beside.contains(key) else { return }
            split.over.insert(key)
            if !room.inspectorFits { split.covering = false }
            // The supplementary column is between the others, and shows with the primary.
            if key == .primary, split.style == 2, split.shown[.supplementary] != nil, !beside.contains(.supplementary) {
                split.hidden.remove(.supplementary)
                beside = room.beside
                if !beside.contains(.supplementary) { split.over.insert(.supplementary) }
            }
        }
    }

    /// Whether a column has a controller and is not hidden. Raises an exception in the classic style.
    @objc(isShowingColumn:) func isShowing(_ column: UISplitViewController.Column) -> Bool {
        requireColumns()
        guard let key = SplitColumn(rawValue: column.rawValue) else { return false }
        if split.collapsed, key != .inspector { return key == stackedColumn }
        return visibleColumns().contains(key)
    }

    /// The list given in the classic style, else the controllers given for the columns, in order.
    @objc var viewControllers: [UIViewController] {
        get {
            if split.style == 0 { return split.classic }
            if split.collapsed { return visibleColumns().filter { $0 != .inspector }.compactMap { split.given[$0] } }
            return (SplitViewColumns.order(tripleColumn: split.style == 2) + [.inspector]).compactMap { split.given[$0] }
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
    ///
    /// QUIRK: columns that an earlier mode had over the secondary one are hidden by the automatic mode, whatever room there
    /// is, also when secondary only came between; observed on Mac Catalyst 27.0, pinned by runInspectorRoomTests.
    @objc var preferredDisplayMode: UISplitViewController.DisplayMode {
        get { UISplitViewController.DisplayMode(rawValue: split.preferredMode) ?? .automatic }
        set {
            change { _ in
                let leaves = newValue == .automatic || newValue == .secondaryOnly
                split.leftOver = leaves && split.onScreen && (split.leftOver || split.prefersOver && !split.over.isEmpty)
                // An inspector those columns put out of sight stays so.
                if split.leftOver, !visibleColumns().contains(.inspector) { split.hidden.insert(.inspector) }
                split.preferredMode = newValue.rawValue
                split.hidden = SplitViewColumns.hiddenColumns(preferredDisplayMode: newValue.rawValue, tripleColumn: split.style == 2)
                    .union(split.hidden.intersection([.inspector])).union(split.leftOver ? [.primary, .supplementary] : [])
                split.over = []
                // What does not fit beside the secondary column goes over it, once that is on screen.
                if split.onScreen, split.style != 0, newValue != .automatic { split.over = split.wantedSides.subtracting(room.beside) }
                if !split.over.isEmpty || newValue == .secondaryOnly { split.covering = false }
            }
        }
    }

    /// The display mode in use: secondary only until the controller is on screen, then what the
    /// visible side columns amount to.
    ///
    /// QUIRK: that there is one beside the secondary column while collapsed; observed on Mac Catalyst 27.0, pinned by
    /// runSplitCollapseTests.
    @objc var displayMode: UISplitViewController.DisplayMode {
        guard viewIfLoaded?.window != nil else { return .secondaryOnly }
        guard !split.collapsed else { return split.style == 0 ? .secondaryOnly : .oneBesideSecondary }
        return modeInUse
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
        let sides = visibleColumns()
        // Over the others, or out of sight, it has all the width it wants.
        if split.onScreen, split.style != 0, split.over.contains(.primary) || !sides.contains(.primary) {
            return min(availableWidth, SplitViewColumns.wantedWidth(.primary, tripleColumn: split.style == 2, available: availableWidth,
                                                                   preferred: preferredPrimaryColumnWidth, fraction: preferredPrimaryColumnWidthFraction,
                                                                   minimum: minimumPrimaryColumnWidth, maximum: maximumPrimaryColumnWidth))
        }
        if split.onScreen, split.style != 0, let width = room.widths[.primary] { return width }
        return SplitViewColumns.width(.primary, tripleColumn: split.style == 2, available: availableWidth, preferred: preferredPrimaryColumnWidth,
                                      fraction: preferredPrimaryColumnWidthFraction, minimum: minimumPrimaryColumnWidth, maximum: maximumPrimaryColumnWidth)
    }

    /// The supplementary column's share of the width wanted, or the automatic value. Raises an exception in the classic style.
    @objc var preferredSupplementaryColumnWidthFraction: CGFloat {
        get { requireColumns(); return split.supplementary.fraction }
        set { requireColumns(); split.supplementary.fraction = newValue }
    }
    /// The supplementary column's width wanted, or the automatic value. Raises an exception in the classic style.
    @objc var preferredSupplementaryColumnWidth: CGFloat {
        get { requireColumns(); return split.supplementary.preferred }
        set { requireColumns(); split.supplementary.preferred = newValue }
    }
    /// The narrowest the supplementary column gets, or the automatic value. Raises an exception in the classic style.
    @objc var minimumSupplementaryColumnWidth: CGFloat {
        get { requireColumns(); return split.supplementary.minimum }
        set { requireColumns(); split.supplementary.minimum = newValue }
    }
    /// The widest the supplementary column gets, or the automatic value. Raises an exception in the classic style.
    @objc var maximumSupplementaryColumnWidth: CGFloat {
        get { requireColumns(); return split.supplementary.maximum }
        set { requireColumns(); split.supplementary.maximum = newValue }
    }

    /// The supplementary column's width, zero for a style without one. Raises an exception in the classic style.
    ///
    /// QUIRK: while the primary column shows beside it, that one's width is counted too; observed on Mac Catalyst 27.0, pinned
    /// by runSplitOverlayTests.
    @objc var supplementaryColumnWidth: CGFloat {
        requireColumns()
        let sides = visibleColumns()
        return supplementaryWidth + (split.onScreen && sides.contains(.primary) && sides.contains(.supplementary) ? primaryColumnWidth : 0)
    }

    /// The secondary column's share of the width wanted, or the automatic value. Raises an exception in the classic style.
    @objc var preferredSecondaryColumnWidthFraction: CGFloat {
        get { requireColumns(); return split.secondary.fraction }
        set { requireColumns(); split.secondary.fraction = newValue }
    }
    /// The secondary column's width wanted, or the automatic value. Raises an exception in the classic style.
    @objc var preferredSecondaryColumnWidth: CGFloat {
        get { requireColumns(); return split.secondary.preferred }
        set { requireColumns(); split.secondary.preferred = newValue; layoutColumns() }
    }
    /// The narrowest the secondary column gets, or the automatic value. Raises an exception in the classic style.
    @objc var minimumSecondaryColumnWidth: CGFloat {
        get { requireColumns(); return split.secondary.minimum }
        set { requireColumns(); split.secondary.minimum = newValue; layoutColumns() }
    }
    /// The inspector column's share of the width wanted, or the automatic value. Raises an exception in the classic style.
    @objc var preferredInspectorColumnWidthFraction: CGFloat {
        get { requireColumns(); return split.inspector.fraction }
        set { requireColumns(); split.inspector.fraction = newValue; layoutColumns() }
    }
    /// The inspector column's width wanted, or the automatic value. Raises an exception in the classic style.
    @objc var preferredInspectorColumnWidth: CGFloat {
        get { requireColumns(); return split.inspector.preferred }
        set { requireColumns(); split.inspector.preferred = newValue; layoutColumns() }
    }
    /// The narrowest the inspector column gets, or the automatic value. Raises an exception in the classic style.
    @objc var minimumInspectorColumnWidth: CGFloat {
        get { requireColumns(); return split.inspector.minimum }
        set { requireColumns(); split.inspector.minimum = newValue; layoutColumns() }
    }
    /// The widest the inspector column gets, or the automatic value. Raises an exception in the classic style.
    @objc var maximumInspectorColumnWidth: CGFloat {
        get { requireColumns(); return split.inspector.maximum }
        set { requireColumns(); split.inspector.maximum = newValue; layoutColumns() }
    }

    /// The side the primary column is on.
    @objc var primaryEdge: UISplitViewController.PrimaryEdge = .leading {
        didSet { if primaryEdge != oldValue { layoutColumns() } }
    }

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

    /// Shows a controller in the secondary column, unless the delegate does it; when collapsed that column comes on top,
    /// or in the classic style the controller is pushed on the primary navigation controller.
    @objc(showDetailViewController:sender:) public override func showDetailViewController(_ vc: UIViewController, sender: Any?) {
        if delegate?.splitViewController?(self, showDetail: vc, sender: sender) == true { return }
        if split.style == 0, split.collapsed, let nav = primaryController as? UINavigationController {
            nav.push(vc, animated: true)
        } else if split.style == 0 {
            viewControllers = Array(split.classic.prefix(1)) + [vc]
        } else {
            setViewController(vc, for: .secondary)
            if split.collapsed { show(.secondary) }
        }
    }

    /// The columns' controllers in order once the view is loaded, then the view.
    @objc public override var preferredFocusEnvironments: [any UIFocusEnvironment] {
        guard isViewLoaded else { return [] }
        return split.displayed as [any UIFocusEnvironment] + super.preferredFocusEnvironments
    }

    /// The size set, or while that is zero the one the columns want together.
    ///
    /// QUIRK: every column with a controller counts, also one that does not show, and what the controllers themselves
    /// prefer does not; observed on Mac Catalyst 27.0, pinned by runSplitDefaultTests.
    @objc public override var preferredContentSize: CGSize {
        get {
            let set = super.preferredContentSize
            return set == .zero ? columnsSize : set
        }
        set { super.preferredContentSize = newValue }
    }

    /// What is drawn behind the primary column.
    ///
    /// QUIRK: with the sidebar look the column beside the primary one goes on under it and has it out of its safe area;
    /// observed on Mac Catalyst 27.0, pinned by runInspectorRoomTests.
    @objc var primaryBackgroundStyle: UISplitViewController.BackgroundStyle = .sidebar {
        didSet { if primaryBackgroundStyle != oldValue { layoutColumns() } }
    }

    /// The controllers whose views are on screen take part in this one's appearance.
    @objc(_compatAppearingChildren) public override func _compatAppearingChildren() -> [UIViewController] {
        split.displayed
    }

    /// As the controller is about to appear, the first column's view is loaded. In the classic style the children join.
    @objc(viewWillAppear:) public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if split.edgeSwipe == nil { split.edgeSwipe = SplitEdgeSwipe(self) }
        if split.style == 0 { split.attached = true }
        guard split.attached else { split.given[.primary]?.loadViewIfNeeded(); return }
        if split.style == 0 || children.count != controllers().count { syncChildren() }
    }

    /// The columns follow the view's size. At the first layout their controllers join.
    @objc(viewDidLayoutSubviews) public override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if split.attached { layoutColumns() } else { attach() }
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

    /// The supplementary column's width, zero for a style without one.
    @nonobjc fileprivate var supplementaryWidth: CGFloat {
        guard split.style == 2 else { return 0 }
        let set = split.supplementary
        if split.onScreen, !split.over.contains(.supplementary), let width = room.widths[.supplementary] { return width }
        // Over the secondary column it leaves that one no room.
        let available = split.over.contains(.supplementary) ? availableWidth + SplitViewColumns.secondaryMinimum : availableWidth
        return SplitViewColumns.width(.supplementary, tripleColumn: true, available: available, preferred: set.preferred, fraction: set.fraction,
                                      minimum: set.minimum, maximum: set.maximum)
    }

    /// The size the columns want together, in the width of the screen for those that want a fraction.
    @nonobjc fileprivate var columnsSize: CGSize {
        let whole = UIScreen.main.bounds.width, supplementary = split.supplementary, inspector = split.inspector
        var sides: [SplitColumn: CGFloat] = [:]
        if split.style == 0 ? !split.classic.isEmpty : split.given[.primary] != nil {
            sides[.primary] = SplitViewColumns.wantedWidth(.primary, tripleColumn: split.style == 2, available: whole,
                                                           preferred: preferredPrimaryColumnWidth, fraction: preferredPrimaryColumnWidthFraction,
                                                           minimum: minimumPrimaryColumnWidth, maximum: maximumPrimaryColumnWidth)
        }
        if split.style == 2, split.given[.supplementary] != nil {
            sides[.supplementary] = SplitViewColumns.wantedWidth(.supplementary, tripleColumn: true, available: whole,
                                                                 preferred: supplementary.preferred, fraction: supplementary.fraction,
                                                                 minimum: supplementary.minimum, maximum: supplementary.maximum)
        }
        if split.given[.inspector] != nil {
            sides[.inspector] = SplitViewColumns.inspectorWidth(available: whole, preferred: inspector.preferred, fraction: inspector.fraction,
                                                                minimum: inspector.minimum, maximum: inspector.maximum)
        }
        return SplitViewColumns.wantedSize(sides: sides, secondary: split.secondary.preferred, secondaryMinimum: split.secondary.minimum)
    }

    /// The width the columns share.
    @nonobjc fileprivate var availableWidth: CGFloat {
        viewIfLoaded?.bounds.width ?? UIScreen.main.bounds.width
    }

    /// The controller in the primary column.
    @nonobjc fileprivate var primaryController: UIViewController? {
        split.style == 0 ? split.classic.first : split.shown[.primary]
    }

    /// Whether a child is a column beside the secondary one.
    @nonobjc func isSide(_ child: UIViewController) -> Bool {
        controllers().contains { $0.key != .secondary && $0.value === child }
    }

    /// The controller shown for each column.
    @nonobjc func controllers() -> [SplitColumn: UIViewController] {
        if split.style == 0 {
            var result: [SplitColumn: UIViewController] = [:]
            result[.primary] = split.classic.first
            if split.classic.count > 1 { result[.secondary] = split.classic.last }
            return result
        }
        return split.shown
    }

    /// The columns with a controller that are not hidden, in order; only one when collapsed.
    @nonobjc func visibleColumns() -> [SplitColumn] {
        let present = controllers()
        let tripleColumn = split.style == 2, room = room
        if split.collapsed {
            let base = split.showsCompact && present[.compact] != nil ? .compact : SplitViewColumns.order(tripleColumn: tripleColumn).first { present[$0] != nil }
            return (base.map { [$0] } ?? []) + (split.sheet == nil ? [] : [.inspector])
        }
        return (SplitViewColumns.order(tripleColumn: tripleColumn) + [.inspector]).filter {
            guard present[$0] != nil else { return false }
            guard $0 != .secondary else { return true }
            guard !split.hidden.contains($0) else { return false }
            return $0 == .inspector ? room.inspectorFits || split.covering : split.over.contains($0) || room.beside.contains($0)
        }
    }

    /// Whether the inspector shows over the secondary column. One that covered it is beside it once there is room.
    @nonobjc fileprivate var inspectorCovers: Bool {
        split.covering && !split.collapsed && !split.hidden.contains(.inspector) && split.shown[.inspector] != nil && !room.inspectorFits
    }

    /// Whether a column that is to show does not for want of room.
    @nonobjc fileprivate func isCrowdedOut(_ column: SplitColumn) -> Bool {
        split.onScreen && !split.collapsed && split.wantedSides.contains(column) && !visibleColumns().contains(column)
    }

    /// The side columns that show.
    @nonobjc fileprivate var sideColumns: Set<SplitColumn> { Set(visibleColumns()).intersection([.primary, .supplementary]) }

    /// What the columns that show amount to.
    @nonobjc var modeInUse: DisplayMode {
        DisplayMode(rawValue: SplitViewColumns.displayMode(visibleSideColumns: sideColumns.count, over: !split.over.isEmpty)) ?? .secondaryOnly
    }

    /// The order the delegate hears of several columns in.
    ///
    /// QUIRK: the supplementary one, the inspector and then the primary one, whichever show and whichever hide; observed on
    /// Mac Catalyst 27.0, pinned by runInspectorRoomTests.
    @nonobjc private static let tellingOrder: [Column] = [.supplementary, Column(rawValue: SplitColumn.inspector.rawValue), .primary].compactMap { $0 }

    /// What a change makes of the columns: the display mode if it is another one, and the columns that show or hide.
    private struct Difference {
        var mode: DisplayMode?
        var columns: [(column: Column, shows: Bool)] = []
    }

    /// What is different from the columns that showed, and the mode they amounted to, before a change.
    @nonobjc private func difference(from old: Set<SplitColumn>, _ mode: DisplayMode) -> Difference {
        let new = Set(visibleColumns()), next = modeInUse
        return Difference(mode: mode == next ? nil : next, columns: Self.tellingOrder.compactMap { column in
            guard let key = SplitColumn(rawValue: column.rawValue), old.contains(key) != new.contains(key) else { return nil }
            return (column, new.contains(key))
        })
    }

    /// Tells the delegate of a change it has not seen yet.
    @nonobjc private func tellBefore(_ difference: Difference) {
        if let mode = difference.mode { delegate?.splitViewController?(self, willChangeTo: mode) }
        for (column, shows) in difference.columns {
            if shows { delegate?.splitViewController?(self, willShow: column) } else { delegate?.splitViewController?(self, willHide: column) }
        }
    }

    /// Tells the delegate of a change that was made.
    @nonobjc private func tellAfter(_ difference: Difference) {
        guard #available(iOS 26.0, macCatalyst 26.0, *) else { return }
        for (column, shows) in difference.columns {
            if shows { delegate?.splitViewController?(self, didShow: column) } else { delegate?.splitViewController?(self, didHide: column) }
        }
    }

    /// Changes which columns show or where they are, and lays them out. On screen the delegate hears of the display mode they
    /// will amount to, and of each column that is about to show or hide, or only of the one the program asked for.
    ///
    /// QUIRK: the system tells of each change of the display mode; observed on Mac Catalyst 27.0, pinned by runSplitOverlayTests.
    /// It does not tell of a column the program shows or hides by itself, which its documentation says it does and this does,
    /// but for the inspector.
    ///
    /// - Parameters:
    ///   - asked: the column the program shows or hides.
    ///   - quietly: whether what happens to the inspector is what the program asked for.
    ///   - make: the change, given the side columns that show now.
    @nonobjc func change(telling asked: Column? = nil, quietly: Bool = false, _ make: (Set<SplitColumn>) -> Void) {
        let old = Set(visibleColumns()), mode = modeInUse, before = split.arrangement
        make(old.intersection([.primary, .supplementary]))
        let after = split.arrangement
        var made = split.onScreen && !split.collapsed && !split.asking ? difference(from: old, mode) : Difference()
        if quietly { made.columns.removeAll { $0.column.rawValue == SplitColumn.inspector.rawValue } }
        if let asked, !made.columns.contains(where: { $0.column == asked }) { made.columns.append((asked, after.hidden.count <= before.hidden.count)) }
        split.arrangement = before
        tellBefore(made)
        split.arrangement = after
        slideColumns()
        tellAfter(made)
    }

    /// Hides the columns that are over the secondary one.
    @nonobjc fileprivate func hideOverlays() {
        guard !split.over.isEmpty || split.covering else { return }
        change { _ in
            split.over = []
            split.covering = false
        }
    }

    /// Has the columns' controllers join, each on a navigation controller.
    ///
    /// QUIRK: until the split view is laid out for the first time they have no parent and no navigation controller, and then
    /// all of them move in and hear that they will appear before any hears more; observed on Mac Catalyst 27.0, pinned by
    /// runSplitStartTests.
    @nonobjc fileprivate func attach() {
        split.attached = true
        for key in joining {
            wrap(key)
            if let made = split.shown[key], made !== split.given[key] { split.given[key]?.loadViewIfNeeded() }
        }
        syncChildren()
    }

    /// The columns in the order their controllers join.
    @nonobjc private var joining: [SplitColumn] {
        split.style == 2 ? [.supplementary, .primary, .secondary, .inspector] : [.primary, .secondary, .supplementary, .inspector]
    }

    /// Puts the controller given for a column on a navigation controller, if it is none.
    @nonobjc fileprivate func wrap(_ key: SplitColumn) {
        guard let given = split.given[key], key != .compact, !(given is UINavigationController), split.shown[key] === given else { return }
        split.shown[key] = UINavigationController(rootViewController: given)
    }

    /// Makes the shown controllers this one's children once it was laid out.
    @nonobjc func syncChildren() {
        guard split.attached else { return }
        // Collapsed, the others are on the navigation controller of the one that shows.
        let showing = split.collapsed && split.style != 0 ? visibleColumns() : nil
        let wanted = controllers().filter { (showing?.contains($0.key) ?? ($0.key != .compact)) && $0.value !== split.sheet }
            .sorted { joining.firstIndex(of: $0.key) ?? .max < joining.firstIndex(of: $1.key) ?? .max }.map(\.value)
        for child in children where !wanted.contains(where: { $0 === child }) {
            child.willMove(toParent: nil)
            child.presentationRecord.containerSendsAppearance = true
            defer { child.presentationRecord.containerSendsAppearance = false }
            if child.isShown, !child.state.stays { child._compatDisappear(animated: false) }
            child.viewIfLoaded?.removeFromSuperview()
            child.removeFromParent()
        }
        for controller in wanted where controller.parent !== self {
            addChild(controller)
            // One that appears with the change hears that it did move once it has.
            if isShown, !controller.isShown { split.arriving.append(controller) } else { controller.didMove(toParent: self) }
        }
        layoutColumns()
        for controller in split.arriving { controller.didMove(toParent: self) }
        split.arriving = []
    }

    /// Has columns that come or go with a change hear of it at once, and not as the run loop goes on.
    ///
    /// QUIRK: another controller for a column takes its place in the call, and a column that leaves or comes back as the
    /// split view collapses or expands does with that; one that is shown or hidden has appeared or disappeared later.
    /// Observed on Mac Catalyst 27.0, pinned by runDeferredChangeTests and runSplitCollapseTests.
    @nonobjc func atOnce(_ change: () -> Void) {
        let outer = split.changesAtOnce
        split.changesAtOnce = true
        change()
        split.changesAtOnce = outer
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
        guard split.attached, !split.asking, let container = viewIfLoaded else { return }
        // A size class a program overrides counts; a window here has the screen's unless one does, whatever its width.
        let sizeClass = container.window == nil ? .unspecified : traitCollection.horizontalSizeClass
        let overridden = sizeClass != .unspecified && sizeClass != UIScreen.main.traitCollection.horizontalSizeClass
        let collapse = overridden ? sizeClass == .compact : BarSizes.isCompactWidth(container.bounds.width)
        if collapse != split.collapsed {
            if !collapse, takeDownSheet() { split.hidden.remove(.inspector) }
            return collapse ? self.collapse() : expand()
        }
        let present = controllers()
        arrange(for: container.bounds.width)
        let widths: [SplitColumn: CGFloat] = [.primary: primaryColumnWidth, .supplementary: supplementaryWidth, .inspector: inspectorWidth]
        let visible = visibleColumns(), bounds = container.bounds
        let over = visible.filter(split.over.contains)
        var frames: [SplitColumn: CGRect], covered: [SplitColumn: (leading: CGFloat, trailing: CGFloat)] = [:]
        if split.style == 0 || split.collapsed {
            frames = SplitViewColumns.frames(visible: visible.filter { $0 != .inspector }, widths: widths, bounds: bounds)
        } else {
            (frames, covered) = SplitViewColumns.frames(beside: Set(visible).intersection([.primary, .supplementary]).subtracting(over),
                                                        inspector: visible.contains(.inspector) && !inspectorCovers, widths: widths,
                                                        floats: primaryBackgroundStyle == .sidebar, bounds: bounds)
            frames.merge(SplitViewColumns.overlaidFrames(over, widths: widths, bounds: bounds)) { $1 }
            if over.count > 1, primaryBackgroundStyle == .sidebar { covered[.supplementary] = (widths[.primary] ?? 0, 0) }
            if visible.contains(.inspector) {
                let width = widths[.inspector] ?? 0
                frames[.inspector] = CGRect(x: bounds.maxX - width, y: bounds.minY, width: width, height: bounds.height)
            }
        }
        // The side columns are at the leading side and the inspector at the other, or the other way round.
        let rightToLeft = container.effectiveUserInterfaceLayoutDirection == .rightToLeft, atRight = (primaryEdge == .trailing) != rightToLeft
        if atRight { frames = frames.mapValues { mirrored($0, in: bounds) } }
        split.edgeSwipe?.setEdge(atRight ? .right : .left)
        var shown: [UIViewController] = []
        for controller in present.values { controller.presentationRecord.containerSendsAppearance = true }
        defer { for controller in present.values { controller.presentationRecord.containerSendsAppearance = false } }
        for column in joining + [.compact] {
            guard let controller = present[column] else { continue }
            if controller === split.sheet { continue }
            guard let frame = frames[column] else {
                // One on another column's navigation controller is that one's to place.
                if controller.parent === self || controller.parent == nil { controller.viewIfLoaded?.removeFromSuperview() }
                continue
            }
            let content = controller.view!
            content.frame = frame
            if content.superview !== container { container.addSubview(content) }
            let (leading, trailing) = covered[column] ?? (0, 0)
            content.setBarInsets(UIEdgeInsets(top: 0, left: atRight ? trailing : leading, bottom: 0, right: atRight ? leading : trailing))
            shown.append(controller)
        }
        // Each column is in front of those that go on under it.
        for column in [SplitColumn.supplementary, .primary, .inspector] where visible.contains(column) && split.style != 0 && !split.collapsed {
            if let view = present[column]?.viewIfLoaded { container.bringSubview(toFront: view) }
        }
        placeShade(under: over.reversed().compactMap { present[$0]?.viewIfLoaded }, in: container)
        let old = split.displayed
        split.displayed = shown
        guard isShown else { return }
        let comes = shown.filter { !$0.isShown }, goes = old.filter { one in one.isShown && !shown.contains { $0 === one } && one.parent === self }
        for controller in goes { controller.beginDisappearance(false) }
        let columns = [SplitColumn.primary, .supplementary, .secondary, .compact, .inspector].compactMap { present[$0] }
        for controller in columns where comes.contains(where: { $0 === controller }) { controller.beginAppearance(false) }
        // Those on navigation controllers made here are shown first.
        let made = comes.compactMap { one in split.given.values.contains { $0 === one } ? nil : one as? UINavigationController }
        let first = columns.filter { one in made.contains { $0 === one && $0.nav.displayed == nil } }
            + columns.filter { one in comes.contains { $0 === one } && !made.contains { $0 === one } }
        for controller in first { (controller as? UINavigationController)?.followStack() }
        if !state.appeared { for controller in first { controller.viewIfLoaded?.layoutIfNeeded() } }
        for controller in comes { controller.announceWhenPlaced() }
        func moved(_ controller: UIViewController) -> Bool {
            guard let index = split.arriving.firstIndex(where: { $0 === controller }) else { return false }
            split.arriving.remove(at: index)
            return true
        }
        guard split.changesAtOnce, state.appeared else {
            for controller in comes where moved(controller) { controller.state.movesAgain = true }
            return ChangeTurn.settle(goes + comes)
        }
        for controller in goes { controller.endDisappearance(false) }
        for controller in comes {
            controller.endAppearance(false)
            if moved(controller) { controller.didMove(toParent: self) }
        }
    }

    /// A frame at the same distance from the other side.
    @nonobjc private func mirrored(_ frame: CGRect, in bounds: CGRect) -> CGRect {
        CGRect(x: bounds.minX + bounds.maxX - frame.maxX, y: frame.minY, width: frame.width, height: frame.height)
    }

    /// Lets the columns have the room there is in a width, telling the delegate before and after when that changes what shows.
    ///
    /// QUIRK: a column that no longer fits is hidden, and one over the secondary column is beside it again when there is room;
    /// observed on Mac Catalyst 27.0, pinned by runSplitOverlayTests, runInspectorColumnTests and runInspectorRoomTests.
    @nonobjc private func arrange(for width: CGFloat) {
        // The delegate, which hears of a change before it is made, may ask for a layout.
        guard !split.arranging else { return }
        split.onScreen = viewIfLoaded?.window != nil
        guard split.style != 0, !split.collapsed else {
            split.width = nil
            if split.collapsed { (split.over, split.covering) = ([], false) }
            return
        }
        func settle() {
            let resized = split.width != nil && split.width != width
            split.width = width
            let room = room
            if !split.prefersOver { split.over.subtract(room.beside) }
            if resized, room.inspectorFits { split.covering = false }
        }
        let before = split.arrangement, old = Set(visibleColumns()), mode = modeInUse
        settle()
        let made = difference(from: old, mode), after = split.arrangement
        guard before.width != nil, split.onScreen, made.mode != nil || !made.columns.isEmpty else { return }
        split.arrangement = before
        split.arranging = true
        tellBefore(made)
        split.arranging = false
        // What the delegate changed meanwhile counts.
        if split.arrangement == before { split.arrangement = after } else { settle() }
        tellAfter(made)
    }

    /// The columns there is room for, and their widths. All have room before the view has a width, and no side column has
    /// while they are to be over the secondary one.
    @nonobjc var room: SplitViewColumns.Room {
        guard split.style != 0, let width = split.width else {
            var room = SplitViewColumns.Room()
            (room.beside, room.inspectorFits) = (split.prefersOver ? [] : [.primary, .supplementary], !split.prefersOver)
            return room
        }
        guard !split.prefersOver else { return SplitViewColumns.Room() }
        let triple = split.style == 2, supplementary = split.supplementary, inspector = split.inspector, sides = split.wantedSides
        var wanted: [SplitColumn: SplitViewColumns.Want] = [:]
        func want(_ column: SplitColumn, _ size: CGFloat, _ minimum: CGFloat) {
            wanted[column] = .init(width: size, minimum: minimum, automatic: SplitViewColumns.automaticMinimum(column, tripleColumn: triple))
        }
        if sides.contains(.primary), !triple || sides.contains(.supplementary) || split.shown[.supplementary] == nil {
            want(.primary, SplitViewColumns.wantedWidth(.primary, tripleColumn: triple, available: width, preferred: preferredPrimaryColumnWidth,
                                                        fraction: preferredPrimaryColumnWidthFraction, minimum: minimumPrimaryColumnWidth,
                                                        maximum: maximumPrimaryColumnWidth), minimumPrimaryColumnWidth)
        }
        if sides.contains(.supplementary) {
            want(.supplementary, SplitViewColumns.wantedWidth(.supplementary, tripleColumn: triple, available: width, preferred: supplementary.preferred,
                                                              fraction: supplementary.fraction, minimum: supplementary.minimum,
                                                              maximum: supplementary.maximum), supplementary.minimum)
        }
        if split.shown[.inspector] != nil, !split.hidden.contains(.inspector) {
            want(.inspector, SplitViewColumns.inspectorWidth(available: width, preferred: inspector.preferred, fraction: inspector.fraction,
                                                             minimum: inspector.minimum, maximum: inspector.maximum), inspector.minimum)
        }
        let secondary = split.secondary
        let least = secondary.minimum >= 0 ? secondary.minimum : secondary.preferred >= 0 ? min(secondary.preferred, SplitViewColumns.secondaryMinimum)
            : SplitViewColumns.secondaryMinimum
        return SplitViewColumns.room(for: wanted, secondaryLeast: least, available: width)
    }

    /// The inspector's width: what there is room for, or all it wants over the secondary column.
    @nonobjc fileprivate var inspectorWidth: CGFloat {
        let set = split.inspector
        return room.widths[.inspector] ?? SplitViewColumns.inspectorWidth(available: availableWidth, preferred: set.preferred, fraction: set.fraction,
                                                                         minimum: set.minimum, maximum: set.maximum)
    }

    /// Puts the columns over the secondary one in front, and under them what hides them at a touch beside them.
    @nonobjc private func placeShade(under views: [UIView], in container: UIView) {
        guard !views.isEmpty else {
            split.shade?.removeFromSuperview()
            split.shade = nil
            return
        }
        let shade = split.shade ?? SplitShade { [weak self] in self?.hideOverlays() }
        split.shade = shade
        shade.frame = container.bounds
        container.addSubview(shade)
        for view in views { container.bringSubview(toFront: view) }
    }

    // MARK: The inspector

    /// Shows or hides the inspector as a sheet over a collapsed split view.
    @nonobjc fileprivate func showInspectorSheet(_ shows: Bool) {
        guard let controller = split.shown[.inspector], #available(iOS 26.0, macCatalyst 26.0, *) else { return }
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
    @discardableResult @nonobjc func takeDownSheet() -> Bool {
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
        (self as? UINavigationController)?.push(secondaryViewController, animated: false)
    }

    /// The secondary controller given up when a split view expands: a navigation controller pops
    /// its top one; other controllers give up none.
    @objc(separateSecondaryViewControllerForSplitViewController:)
    func separateSecondaryViewController(for splitViewController: UISplitViewController) -> UIViewController? {
        guard let nav = self as? UINavigationController, nav.viewControllers.count > 1 else { return nil }
        return nav.popViewController(animated: false)
    }
}

/// What is between a split view's secondary column and those over it: a touch there takes them away.
final class SplitShade: UIView, MadeBySuperview {
    private let touched: () -> Void

    init(_ touched: @escaping () -> Void) {
        self.touched = touched
        super.init(frame: .zero)
        backgroundColor = UIColor(white: 0, alpha: 0.1)
    }

    required init?(coder: NSCoder) { nil }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { touched() }
}

/// A swipe from the edge the side columns are at, which shows the nearest side column that does not show, for as long as
/// `presentsWithGesture` lets it. A navigation controller in the secondary column that can go back has the edge to itself.
final class SplitEdgeSwipe: NSObject, UIGestureRecognizerDelegate {
    private weak var owner: UISplitViewController?
    @MainActor private let swipe = LeadingEdgePanGestureRecognizer(target: nil, action: nil)

    @MainActor init(_ owner: UISplitViewController) {
        self.owner = owner
        super.init()
        swipe.addTarget(self, action: #selector(swiped(_:)))
        swipe.delegate = self
        owner.view.addGestureRecognizer(swipe)
    }

    /// The edge the side columns are at, which the swipe starts from.
    @MainActor func setEdge(_ edge: UIRectEdge) { if swipe.edges != edge { swipe.edges = edge } }

    /// The column a swipe shows.
    @MainActor private var next: SplitColumn? {
        guard let owner, owner.presentsWithGesture, owner.split.style != 0, !owner.split.collapsed else { return nil }
        if let stack = owner.split.shown[.secondary] as? UINavigationController, stack.viewControllers.count > 1 { return nil }
        return [SplitColumn.supplementary, .primary].first { column in
            owner.split.shown[column] != nil && !owner.visibleColumns().contains(column)
        }
    }

    @MainActor func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool { next != nil }

    /// A navigation controller's own swipe back, which has nothing to go back to here, does not stop this one.
    @MainActor func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        otherGestureRecognizer is LeadingEdgePanGestureRecognizer
    }

    @MainActor @objc func swiped(_ gesture: UIPanGestureRecognizer) {
        guard gesture.state == .began, let owner, let column = next.flatMap({ UISplitViewController.Column(rawValue: $0.rawValue) }) else { return }
        owner.show(column)
    }
}

/// The widths a program asks for a column, each the automatic value until it is set.
struct ColumnWidths {
    var preferred = SplitViewColumns.automaticDimension
    var fraction = SplitViewColumns.automaticDimension
    var minimum = SplitViewColumns.automaticDimension
    var maximum = SplitViewColumns.automaticDimension
}

/// A split view controller's values, in an object of their own.
final class SplitRecord {
    var style = 0
    var classic: [UIViewController] = []
    var given: [SplitColumn: UIViewController] = [:]
    var shown: [SplitColumn: UIViewController] = [:]
    var hidden: Set<SplitColumn> = [.inspector]
    /// The side columns that are over the secondary one.
    var over: Set<SplitColumn> = []
    /// The width the columns were last laid out in, nil before that and where the width makes no difference.
    var width: CGFloat?
    /// Whether that was in a window.
    var onScreen = false
    /// What a touch beside the columns over the secondary one goes to.
    var shade: SplitShade?
    /// Brings a column that does not show in from the edge it is at.
    var edgeSwipe: SplitEdgeSwipe?

    /// Whether the inspector is over the secondary column, beside which it has no room.
    var covering = false
    /// Whether the side columns were over the secondary one until a display mode took them away.
    var leftOver = false

    /// Everything that says which columns show and where.
    struct Arrangement: Equatable {
        var hidden: Set<SplitColumn>, over: Set<SplitColumn>, covering: Bool, mode: Int, behavior: Int, width: CGFloat?
    }

    var arrangement: Arrangement {
        get { Arrangement(hidden: hidden, over: over, covering: covering, mode: preferredMode, behavior: preferredBehavior, width: width) }
        set {
            (hidden, over, covering) = (newValue.hidden, newValue.over, newValue.covering)
            (preferredMode, preferredBehavior, width) = (newValue.mode, newValue.behavior, newValue.width)
        }
    }

    /// The side columns that have a controller and that the program did not hide.
    var wantedSides: Set<SplitColumn> { Set([SplitColumn.primary, .supplementary].filter { shown[$0] != nil && !hidden.contains($0) }) }

    /// Whether side columns are to be over the secondary one even where there is room beside it: for the display modes that
    /// say so, and for the overlay behavior unless a display mode says otherwise.
    var prefersOver: Bool {
        style != 0 && ([3, 5].contains(preferredMode) || preferredBehavior == 2 && ![2, 4, 6].contains(preferredMode))
    }

    /// Whether the delegate is being told of a change that the width or the inspector makes.
    var arranging = false
    /// Whether the delegate is being asked as the columns go on one navigation controller, or come back from it.
    var asking = false
    /// The inspector's controller while a collapsed split view presents it.
    var sheet: UIViewController?
    var secondaryOnlyButton = false
    var supplementary = ColumnWidths()
    var secondary = ColumnWidths()
    var inspector = ColumnWidths()
    var preferredMode = 0
    var preferredBehavior = 0
    var buttonVisibility = 0
    var collapsed = false
    /// Whether the compact column is the one that shows while collapsed.
    var showsCompact = true
    /// The secondary controller a split view in the classic style had before it collapsed.
    var separated: UIViewController?
    var attached = false
    /// Whether the columns of the change that goes on come and go at once.
    var changesAtOnce = false
    /// The children that have not heard yet that they did move here.
    var arriving: [UIViewController] = []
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
        if split.style == 0 { state.automaticStyle = .custom }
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
        if let value = width(Key.supplementaryFraction) { split.supplementary.fraction = value }
        if let value = width(Key.supplementaryWidth) { split.supplementary.preferred = value }
        if let value = width(Key.supplementaryMaximum) { split.supplementary.maximum = value }
        if let value = width(Key.supplementaryMinimum) { split.supplementary.minimum = value }
        if coder.containsValue(forKey: Key.edge) { primaryEdge = PrimaryEdge(rawValue: coder.decodeInteger(forKey: Key.edge)) ?? .leading }
        if coder.containsValue(forKey: Key.gesture) { presentsWithGesture = coder.decodeBool(forKey: Key.gesture) }
        if coder.containsValue(forKey: Key.secondaryOnlyButton) { split.secondaryOnlyButton = coder.decodeBool(forKey: Key.secondaryOnlyButton) }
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
        write(split.supplementary.fraction, Key.supplementaryFraction)
        write(split.supplementary.preferred, Key.supplementaryWidth)
        write(split.supplementary.maximum, Key.supplementaryMaximum)
        write(split.supplementary.minimum, Key.supplementaryMinimum)
        coder.encode(primaryEdge.rawValue, forKey: Key.edge)
        coder.encode(presentsWithGesture, forKey: Key.gesture)
        coder.encode(split.secondaryOnlyButton, forKey: Key.secondaryOnlyButton)
        coder.encode(false, forKey: Key.extraWide)
        coder.encode(split.style, forKey: Key.style)
        coder.encode(primaryBackgroundStyle.rawValue, forKey: Key.background)
    }
}
