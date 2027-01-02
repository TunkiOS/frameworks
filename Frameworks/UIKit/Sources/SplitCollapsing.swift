import Foundation
import UIKitPrivate

// How a split view shows one column at a time in a compact width, and goes back to several. The columns are on the
// navigation controller of the first, each as the navigation controller it has, up to the one the delegate chooses, or
// the compact column shows in place of all of them.
//
// QUIRK: observed on Mac Catalyst 27.0 by overriding the size class, pinned by runSplitCollapseTests. There a split view that
// is to show its first column alone stops the program, as one in the classic style does; those follow the documentation.
extension UISplitViewController {
    /// The columns in order, without the inspector and the compact one.
    @nonobjc private var order: [SplitColumn] { SplitViewColumns.order(tripleColumn: split.style == 2) }

    /// The navigation controller that has the columns while collapsed, and the column it is that of.
    @nonobjc private var stack: (column: SplitColumn, nav: UINavigationController)? {
        guard split.style != 0, split.collapsed, let base = visibleColumns().first, base != .compact, base != .inspector,
              let nav = split.shown[base] as? UINavigationController else { return nil }
        return (base, nav)
    }

    /// The column that shows while collapsed.
    @nonobjc var stackedColumn: SplitColumn? {
        guard let stack else { return split.collapsed ? visibleColumns().first { $0 != .inspector } : nil }
        let controllers = stack.nav.viewControllers
        return order.last { column in split.shown[column].map { shown in controllers.contains { $0 === shown } } == true } ?? stack.column
    }

    /// Calls the delegate in the middle of the change: what it sets meanwhile counts, and is laid out with the change.
    ///
    /// QUIRK: the delegate is asked once, whatever it sets or lays out; observed on Mac Catalyst 27.0, pinned by
    /// runSplitCollapseTests.
    @nonobjc private func ask<Answer>(_ calls: () -> Answer) -> Answer {
        let outer = split.asking
        split.asking = true
        defer { split.asking = outer }
        return calls()
    }

    /// Goes to one column, asking the delegate which.
    @nonobjc func collapse() {
        guard split.style != 0 else { return collapseClassic() }
        let tells = split.onScreen, old = Set(visibleColumns())
        let proposed: Column = controllers()[.compact] != nil ? .compact : .secondary
        let chosen = ask {
            if tells, modeInUse != .oneBesideSecondary { delegate?.splitViewController?(self, willChangeTo: .oneBesideSecondary) }
            return delegate?.splitViewController?(self, topColumnForCollapsingToProposedTopColumn: proposed) ?? proposed
        }
        // The delegate may have given a column another controller, which is the one that goes on the stack.
        let present = controllers()
        let top = SplitColumn(rawValue: chosen.rawValue).flatMap { $0 == .inspector || $0 == .compact && present[$0] == nil ? nil : $0 } ?? .secondary
        let leaving: [(Column, Bool)] = [Column.supplementary, .secondary, .primary].filter { SplitColumn(rawValue: $0.rawValue).map(old.contains) == true }.map { ($0, false) }
        let arriving = Column(rawValue: top.rawValue).map { [($0, true)] } ?? []
        ask { tell(tells ? leaving + arriving : [], before: true) }
        split.collapsed = true
        split.showsCompact = top == .compact
        keepShown(present[top]) {
            atOnce { syncChildren() }
            pile(upTo: top, animated: false)
            stack?.nav.settleStack()
        }
        tell(tells ? leaving + arriving : [], before: false)
        delegate?.splitViewControllerDidCollapse?(self)
    }

    /// Goes back to several columns, in the display mode the delegate chooses.
    ///
    /// QUIRK: the delegate is asked before any column appears; observed on Mac Catalyst 27.0, pinned by
    /// runContainerProgramTests.
    @nonobjc func expand() {
        guard split.style != 0 else { return expandClassic() }
        let tells = split.onScreen, top = stackedColumn
        var others = order.compactMap { split.shown[$0] }
        let staying = top.flatMap { split.shown[$0] }, nav = stack?.nav
        split.collapsed = false
        let proposed = modeInUse
        let chosen = ask {
            if tells, proposed != .oneBesideSecondary { delegate?.splitViewController?(self, willChangeTo: proposed) }
            return delegate?.splitViewController?(self, displayModeForExpandingToProposedDisplayMode: proposed) ?? proposed
        }
        others += order.compactMap { split.shown[$0] }
        keepShown(staying) {
            guard let nav else { return }
            nav.setViewControllers(nav.viewControllers.filter { one in !others.contains { $0 === one } }, animated: false)
            nav.settleStack()
        }
        let now = Set(visibleColumns())
        var changes: [(Column, Bool)] = top == .compact ? [(.compact, false)] : []
        changes += [Column.supplementary, .primary, .secondary].filter { column in SplitColumn(rawValue: column.rawValue).map { $0 != top && now.contains($0) } == true }.map { ($0, true) }
        ask { tell(tells ? changes : [], before: true) }
        keepShown(staying) { atOnce { syncChildren() } }
        tell(tells ? changes : [], before: false)
        if chosen != proposed, chosen != .automatic {
            change { _ in
                split.hidden = SplitViewColumns.hiddenColumns(preferredDisplayMode: chosen.rawValue, tripleColumn: split.style == 2)
                    .union(split.hidden.intersection([.inspector]))
                split.over = []
                if split.onScreen { split.over = split.wantedSides.subtracting(room.beside) }
            }
        }
        delegate?.splitViewControllerDidExpand?(self)
    }

    /// Makes a change in which one column's controller stays in sight, in another container.
    ///
    /// QUIRK: it hears nothing of it in its appearance callbacks; observed on Mac Catalyst 27.0, pinned by
    /// runSplitCollapseTests.
    @nonobjc private func keepShown(_ controller: UIViewController?, _ change: () -> Void) {
        controller?.state.stays = true
        change()
        controller?.state.stays = false
    }

    /// Tells the delegate of columns that show or hide.
    @nonobjc private func tell(_ changes: [(column: Column, shows: Bool)], before: Bool) {
        guard #available(iOS 26.0, macCatalyst 26.0, *) else { return }
        for (column, shows) in changes {
            switch (before, shows) {
            case (true, true): delegate?.splitViewController?(self, willShow: column)
            case (true, false): delegate?.splitViewController?(self, willHide: column)
            case (false, true): delegate?.splitViewController?(self, didShow: column)
            case (false, false): delegate?.splitViewController?(self, didHide: column)
            }
        }
    }

    /// Puts the columns up to one on the navigation controller that has them, and takes off those above it.
    @nonobjc private func pile(upTo top: SplitColumn, animated: Bool) {
        guard let stack, let end = order.firstIndex(of: top) else { return }
        let wanted = order[...end].compactMap { split.shown[$0] }, last = wanted.last ?? stack.nav
        if last === stack.nav { _ = stack.nav.popToRootViewController(animated: animated); return }
        if stack.nav.viewControllers.contains(where: { $0 === last }) { _ = stack.nav.popToViewController(last, animated: animated); return }
        let missing = wanted.filter { one in one !== stack.nav && !stack.nav.viewControllers.contains { $0 === one } }
        stack.nav.setViewControllers(stack.nav.viewControllers + missing, animated: animated)
    }

    /// Shows a column while collapsed, by pushing it or going back to it.
    @nonobjc func showStacked(_ key: SplitColumn) {
        guard let old = stackedColumn, old != key, split.shown[key] != nil, stack != nil,
              let from = Column(rawValue: old.rawValue), let to = Column(rawValue: key.rawValue) else { return }
        tell([(from, false), (to, true)], before: true)
        pile(upTo: key, animated: true)
        tell([(from, false), (to, true)], before: false)
    }

    /// Goes back from a column while collapsed.
    @nonobjc func hideStacked(_ key: SplitColumn) {
        guard let stack, key == stackedColumn, key != stack.column, let index = order.firstIndex(of: key),
              let below = order[..<index].last(where: { split.shown[$0] != nil }) else { return }
        showStacked(below)
    }

    /// Has another controller take the place of a column's on the navigation controller, or the others go over to another
    /// first column's.
    @nonobjc func restack(_ key: SplitColumn, in old: UIViewController?) {
        guard split.style != 0, let old, old !== split.shown[key] else { return }
        if let nav = stack?.nav, nav.viewControllers.contains(where: { $0 === old }) {
            nav.setViewControllers(nav.viewControllers.compactMap { $0 === old ? split.shown[key] : $0 }, animated: false)
            return nav.settleStack()
        }
        guard let base = old as? UINavigationController, stack?.column == key else { return }
        let others = order.compactMap { split.shown[$0] }, moving = base.viewControllers.filter { one in others.contains { $0 === one } }
        base.setViewControllers(base.viewControllers.filter { one in !moving.contains { $0 === one } }, animated: false)
        base.settleStack()
        for controller in moving { stack?.nav.push(controller, animated: false) }
    }

    // MARK: The classic style

    /// Has the primary controller take the secondary one, unless the delegate does.
    @nonobjc private func collapseClassic() {
        let primary = ask { delegate?.primaryViewController?(forCollapsing: self) } ?? split.classic.first
        if let primary, split.classic.count > 1, let secondary = split.classic.last {
            split.classic = [primary]
            split.collapsed = true
            syncChildren()
            if delegate?.splitViewController?(self, collapseSecondary: secondary, onto: primary) != true {
                primary.collapseSecondaryViewController(secondary, for: self)
            }
            split.separated = secondary
        }
        split.collapsed = true
        delegate?.splitViewControllerDidCollapse?(self)
        syncChildren()
    }

    /// Takes the secondary controller from the delegate or from the primary one, or else the one there was.
    @nonobjc private func expandClassic() {
        split.collapsed = false
        if let primary = delegate?.primaryViewController?(forExpanding: self) ?? split.classic.first {
            let secondary = delegate?.splitViewController?(self, separateSecondaryFrom: primary) ?? primary.separateSecondaryViewController(for: self) ?? split.separated
            split.classic = [primary] + (secondary.map { [$0] } ?? [])
        }
        split.separated = nil
        delegate?.splitViewControllerDidExpand?(self)
        syncChildren()
    }
}
