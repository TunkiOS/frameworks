import UIKitPrivate
import Foundation
import CoreGraphics

// Moving a table's rows by their reorder controls. The questions asked and the call made at the end are the
// documented ones: the delegate can send the row elsewhere, and the data source moves it once it is let go.

/// A row being dragged by its reorder control.
final class TableMovement {
    let cell: UITableViewCell
    let original: RowPath
    /// The place the drag last proposed, and the one the delegate made of it.
    var proposed: RowPath
    var target: RowPath
    /// How far the row is from its place.
    var distance: CGFloat = 0
    /// Whether the data source is being told of the move, and changed the table meanwhile.
    var finishing = false
    var interrupted = false

    init(cell: UITableViewCell, at path: RowPath) {
        self.cell = cell
        original = path
        proposed = path
        target = path
    }
}

/// Moves a table's row with a drag of its reorder control.
final class TableReorderHandler: NSObject, HeldByTouch {
    private weak var cell: UITableViewCell?
    private let scroller = EdgeScroller()
    /// How far the table scrolled under the row since it was lifted.
    private var scrolled: CGFloat = 0
    let recognizer = UIPanGestureRecognizer()

    init(cell: UITableViewCell) {
        self.cell = cell
        super.init()
        recognizer.addTarget(self, action: #selector(pan(_:)))
    }

    @objc private func pan(_ recognizer: UIPanGestureRecognizer) {
        guard let cell, let table = cell.cell.placement?.table else { return }
        switch recognizer.state {
        case .began:
            guard table.beginMoving(cell) else { return }
            // The drag that moves the row does not scroll the table.
            table.panGestureRecognizer.isEnabled = false
            table.panGestureRecognizer.isEnabled = true
            scrolled = 0
            DragClock.hold(self)
            table.move(cell, by: recognizer.translation(in: table).y)
        case .changed: table.move(cell, by: recognizer.translation(in: table).y + scrolled)
        case .ended:
            DragClock.release(self)
            table.endMoving(cell)
        case .cancelled, .failed:
            DragClock.release(self)
            table.cancelMoving(cell)
        default: break
        }
    }

    /// Scrolls the table while the row is held at its top or bottom; the row stays under the finger.
    func advance(to time: TimeInterval) {
        guard let cell, let table = cell.cell.placement?.table, table.table.movement?.cell === cell else { return DragClock.release(self) }
        let moved = scroller.advance(to: time, table, at: recognizer.location(in: table)).dy
        guard moved != 0 else { return }
        scrolled += moved
        table.move(cell, by: recognizer.translation(in: table).y + scrolled)
    }
}

extension UITableView {
    /// Lifts a visible row, unless another is being moved.
    @nonobjc func beginMoving(_ cell: UITableViewCell) -> Bool {
        guard table.movement == nil, let path = table.visibleCells.first(where: { $0.value === cell })?.key else { return false }
        table.movement = TableMovement(cell: cell, at: path)
        return true
    }

    /// Takes the lifted row some way from its place; the rows it passes make room for it.
    @nonobjc func move(_ cell: UITableViewCell, by distance: CGFloat) {
        guard let movement = table.movement, movement.cell === cell else { return }
        let layout = tableLayout, middle = layout.rect(forRow: movement.original).midY
        movement.distance = min(max(middle + distance, 0), layout.contentHeight) - middle
        let proposed = layout.moveTarget(of: movement.original, toward: middle + movement.distance)
        if proposed != movement.proposed {
            movement.proposed = proposed
            let given = tableDelegate?.tableView?(self, targetIndexPathForMoveFromRowAt: IndexPath(movement.original), toProposedIndexPath: IndexPath(proposed))
            movement.target = given.map(RowPath.init) ?? proposed
        }
        setNeedsLayout()
    }

    /// Lets the row go: the data source moves it, and the table then shows it in its new place.
    @nonobjc func endMoving(_ cell: UITableViewCell) {
        guard let movement = table.movement, movement.cell === cell else { return }
        let from = movement.original, to = movement.target
        setNeedsLayout()
        guard from != to else {
            table.movement = nil
            return
        }
        var counts = tableLayout.sections.map(\.rowHeights.count)
        movement.finishing = true
        dataSource?.tableView?(self, moveRowAt: IndexPath(from), to: IndexPath(to))
        // A program that reloads the table there has it show the new order already.
        guard table.movement === movement else { return }
        table.movement = nil
        if counts.indices.contains(to.section) {
            counts[from.section] -= 1
            counts[to.section] += 1
        }
        if movement.interrupted || currentCounts() != counts {
            reloadData()
        } else {
            moveRow(at: IndexPath(from), to: IndexPath(to))
        }
    }

    /// Puts the row back.
    @nonobjc func cancelMoving(_ cell: UITableViewCell) {
        guard table.movement?.cell === cell else { return }
        table.movement = nil
        setNeedsLayout()
    }

    /// Ends a drag whose rows other changes move.
    @nonobjc func interruptMovement() {
        guard let movement = table.movement else { return }
        if movement.finishing { movement.interrupted = true } else { table.movement = nil }
    }

    /// Places the dragged row where the drag has it, and what it passed out of its way.
    @nonobjc func layOutMovement() {
        guard let movement = table.movement else { return }
        let layout = tableLayout
        func offset(_ path: RowPath) -> CGFloat { layout.moveOffset(of: path, moving: movement.original, to: movement.target) }
        for (path, cell) in table.visibleCells {
            cell.frame.origin.y = layout.rect(forRow: path).minY + (path == movement.original ? movement.distance : offset(path))
        }
        for (section, header) in table.visibleHeaders where header.frame.minY == layout.rect(forHeaderIn: section).minY {
            header.frame.origin.y += offset(RowPath(section: section, row: -1))
        }
        for (section, footer) in table.visibleFooters { footer.frame.origin.y += offset(RowPath(section: section, row: .max)) }
        bringSubview(toFront: movement.cell)
    }
}
