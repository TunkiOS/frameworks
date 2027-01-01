import UIKitPrivate
import Foundation
import CoreGraphics

// Swipe actions on the rows of tables and of collection view lists: a drag across a row slides its content aside
// and uncovers the buttons for that side. The delegate methods called are the documented ones.

/// A list whose rows can be swiped.
protocol SwipeActionsHost: UIScrollView {
    /// The row under a point and its cell, when the row can be swiped.
    func swipeRow(at point: CGPoint) -> (path: IndexPath, cell: UIView)?
    /// The actions for an edge of a row, or nil for none.
    func swipeActions(for path: IndexPath, edge: SwipeActionsLayout.Edge) -> UISwipeActionsConfiguration?
    /// The row starts to slide, or has gone back.
    func swipeWillBegin(at path: IndexPath)
    func swipeDidEnd(at path: IndexPath)
}

/// A row slid aside over its actions. It moves the cell's bounds, which cells lay their parts out without.
final class SwipedRow {
    let cell: UIView
    let path: IndexPath
    /// The side of the row the buttons are at: trailing is the right one, whichever way the row runs.
    let edge: SwipeActionsLayout.Edge
    /// Whether the buttons are those the delegate gives for the end of the row, the left side of one that runs from right to left.
    let isTrailing: Bool
    let actions: [UIContextualAction]
    let layout: SwipeActionsLayout
    let strip = UIView(frame: .zero)
    let buttons: [SwipeActionButton]
    /// How much is uncovered, and how much was as the drag began.
    private(set) var uncovered: CGFloat = 0
    var start: CGFloat = 0

    init(cell: UIView, path: IndexPath, edge: SwipeActionsLayout.Edge, configuration: UISwipeActionsConfiguration,
         perform: @escaping (SwipedRow, UIContextualAction) -> Void) {
        self.cell = cell
        self.path = path
        self.edge = edge
        isTrailing = (edge == .trailing) != cell.runsRightToLeft
        actions = configuration.actions
        buttons = actions.map(SwipeActionButton.init)
        layout = SwipeActionsLayout(edge: edge, contentWidths: buttons.map(\.contentWidth), rowWidth: cell.bounds.width,
                                    allowsFullSwipe: configuration.performsFirstActionWithFullSwipe)
        strip.clipsToBounds = true
        for button in buttons {
            strip.addSubview(button)
            button.chosen = { [weak self] action in if let self { perform(self, action) } }
        }
        cell.addSubview(strip)
        uncover(0)
    }

    /// Slides the content aside by a distance and lays out the buttons under it.
    func uncover(_ distance: CGFloat) {
        uncovered = distance
        var bounds = cell.bounds
        bounds.origin.x = edge == .trailing ? distance : -distance
        cell.bounds = bounds
        strip.frame = CGRect(x: edge == .trailing ? bounds.width : -distance, y: 0, width: distance, height: bounds.height)
        for (button, frame) in zip(buttons, layout.buttonFrames(uncovered: distance, height: bounds.height)) { button.frame = frame }
        cell.bringSubview(toFront: strip)
    }

    /// Puts the content back and takes the buttons away.
    func close(animated: Bool) {
        guard animated, cell.window != nil else {
            uncover(0)
            strip.removeFromSuperview()
            return
        }
        let strip = strip
        UIView.animate(withDuration: 0.25, animations: { self.uncover(0) }, completion: { _ in strip.removeFromSuperview() })
    }
}

/// The button of an action: its image over its title, in white over the action's color.
final class SwipeActionButton: UIControl {
    let contextualAction: UIContextualAction
    let imageView = UIImageView(frame: .zero)
    let titleLabel = UILabel(frame: .zero)
    var chosen: ((UIContextualAction) -> Void)?

    init(_ action: UIContextualAction) {
        contextualAction = action
        super.init(frame: .zero)
        clipsToBounds = true
        backgroundColor = action.backgroundColor
        titleLabel.text = action.title
        titleLabel.font = .systemFont(ofSize: 15)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        imageView.image = action.image?.withRenderingMode(.alwaysTemplate)
        imageView.tintColor = .white
        accessibilityLabel = action.title
        if action.image != nil { addSubview(imageView) }
        if action.title?.isEmpty == false { addSubview(titleLabel) }
        addTarget(self, action: #selector(tapped), for: .touchUpInside)
    }

    required init?(coder: NSCoder) { nil }

    var contentWidth: CGFloat {
        max(titleLabel.superview == nil ? 0 : titleLabel.sizeThatFits(CGSize(width: 0, height: 0)).width, contextualAction.image?.size.width ?? 0)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let image = imageView.superview == nil ? .zero : imageView.image?.size ?? .zero
        let text = titleLabel.superview == nil ? .zero : titleLabel.sizeThatFits(.zero)
        let spacing: CGFloat = image.height > 0 && text.height > 0 ? 4 : 0
        let top = (bounds.height - image.height - spacing - text.height) / 2
        imageView.frame = CGRect(x: (bounds.width - image.width) / 2, y: top, width: image.width, height: image.height)
        titleLabel.frame = CGRect(x: (bounds.width - text.width) / 2, y: top + image.height + spacing, width: text.width, height: text.height)
    }

    @objc private func tapped() { chosen?(contextualAction) }
}

/// Follows drags across the rows of a list, and keeps the row that is open.
final class SwipeActionsController: NSObject, UIGestureRecognizerDelegate {
    weak var host: (any SwipeActionsHost)?
    let recognizer = UIPanGestureRecognizer()
    private(set) var row: SwipedRow?
    /// The row whose actions a drag that is about to begin uncovers.
    private var next: SwipedRow?

    init(host: any SwipeActionsHost) {
        self.host = host
        super.init()
        recognizer.addTarget(self, action: #selector(pan(_:)))
        recognizer.delegate = self
        host.addGestureRecognizer(recognizer)
        // A drag scrolls once it turns out not to swipe a row.
        host.panGestureRecognizer.require(toFail: recognizer)
    }

    /// The drag swipes when it goes more across than along the list and the row has actions on that side.
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard let host else { return false }
        let translation = recognizer.translation(in: host), here = recognizer.location(in: host)
        guard abs(translation.x) > abs(translation.y) else { return false }
        let origin = CGPoint(x: here.x - translation.x, y: here.y - translation.y)
        guard let (path, cell) = host.swipeRow(at: origin) else { return false }
        if let row, row.cell === cell {
            next = row
            return true
        }
        let rightToLeft = host.effectiveUserInterfaceLayoutDirection == .rightToLeft
        // The edges are the row's left and right; leading and trailing change sides with the layout direction.
        // A collection view that counts from its right edge turns distances around, and its cells turn them back.
        let edge: SwipeActionsLayout.Edge = recognizer.translation(in: cell).x < 0 ? .trailing : .leading
        let asked: SwipeActionsLayout.Edge = rightToLeft ? (edge == .trailing ? .leading : .trailing) : edge
        guard let configuration = host.swipeActions(for: path, edge: asked), !configuration.actions.isEmpty else { return false }
        next = make(cell, path, edge, configuration)
        return true
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        host != nil && recognizer.numberOfTouches == 0
    }

    @objc private func pan(_ recognizer: UIPanGestureRecognizer) {
        switch recognizer.state {
        case .began:
            guard let next else { return }
            self.next = nil
            begin(next)
            fallthrough
        case .changed:
            guard let row else { return }
            row.uncover(row.layout.uncovered(from: row.start, translation: recognizer.translation(in: row.cell).x))
        case .ended:
            guard let row else { return }
            switch row.layout.outcome(uncovered: row.uncovered, velocity: recognizer.velocity(in: row.cell).x) {
            case .close: close(animated: true)
            case .open: settle(row, at: row.layout.openWidth)
            case .performFirst:
                settle(row, at: row.layout.rowWidth)
                perform(row, row.actions[0])
            }
        case .cancelled, .failed: close(animated: true)
        default: break
        }
    }

    private func make(_ cell: UIView, _ path: IndexPath, _ edge: SwipeActionsLayout.Edge, _ configuration: UISwipeActionsConfiguration) -> SwipedRow {
        SwipedRow(cell: cell, path: path, edge: edge, configuration: configuration) { [weak self] row, action in self?.perform(row, action) }
    }

    private func begin(_ swiped: SwipedRow) {
        if row !== swiped {
            close(animated: true)
            host?.swipeWillBegin(at: swiped.path)
            row = swiped
            (swiped.cell as? UITableViewCell)?.show(swiped)
        }
        swiped.start = swiped.uncovered
    }

    private func settle(_ row: SwipedRow, at distance: CGFloat) {
        UIView.animate(withDuration: 0.25) { row.uncover(distance) }
    }

    /// Opens a row at its trailing edge, as tapping its delete control does.
    func open(_ cell: UIView, at path: IndexPath) {
        guard row?.cell !== cell, let configuration = host?.swipeActions(for: path, edge: .trailing), !configuration.actions.isEmpty else { return }
        let swiped = make(cell, path, cell.runsRightToLeft ? .leading : .trailing, configuration)
        begin(swiped)
        settle(swiped, at: swiped.layout.openWidth)
    }

    /// Carries out an action; its completion handler closes the row.
    private func perform(_ row: SwipedRow, _ action: UIContextualAction) {
        action.handler(action, row.cell) { [weak self, weak row] _ in
            guard let self, let row, self.row === row else { return }
            self.close(animated: true)
        }
    }

    /// Puts the open row back.
    func close(animated: Bool) {
        guard let closing = row else { return }
        row = nil
        closing.close(animated: animated)
        (closing.cell as? UITableViewCell)?.show(nil)
        host?.swipeDidEnd(at: closing.path)
    }

    /// Puts the open row back at once when its cell leaves the list.
    func retire(_ cell: UIView) {
        if row?.cell === cell { close(animated: false) }
    }
}

extension UITableViewCell {
    /// Keeps the open row the cell is, telling the cell that its delete confirmation shows or hides.
    @nonobjc func show(_ row: SwipedRow?) {
        let confirms = row?.isTrailing == true
        guard confirms != showingDeleteConfirmation else {
            cell.swipe = row
            return
        }
        var state: UITableViewCell.StateMask = cell.editing ? .showingEditControl : []
        if confirms { state.insert(.showingDeleteConfirmation) }
        willTransition(to: state)
        cell.swipe = row
        didTransition(to: state)
    }
}

// MARK: Tables

extension UITableView: SwipeActionsHost {
    func swipeRow(at point: CGPoint) -> (path: IndexPath, cell: UIView)? {
        guard !table.editing, let row = tableLayout.row(at: point), let cell = table.visibleCells[row] else { return nil }
        let path = IndexPath(row)
        guard dataSource?.tableView?(self, canEditRowAt: path) ?? true else { return nil }
        return (path, cell)
    }

    /// The delegate's actions for the edge. At the trailing one, a delegate that gives none leaves the older row
    /// actions, or a delete button when the data source commits edits and the row's editing style is delete.
    func swipeActions(for path: IndexPath, edge: SwipeActionsLayout.Edge) -> UISwipeActionsConfiguration? {
        let delegate = tableDelegate
        if edge == .leading {
            return delegate?.tableView?(self, leadingSwipeActionsConfigurationForRowAt: path)
        }
        if let given = delegate?.tableView?(self, trailingSwipeActionsConfigurationForRowAt: path) { return given }
        if let older = delegate?.tableView?(self, editActionsForRowAt: path) {
            return UISwipeActionsConfiguration(actions: older.map { action in
                let made = UIContextualAction(style: action.style == .normal ? .normal : .destructive, title: action.title) { _, _, done in
                    action._compatPerformForRow(at: path)
                    done(true)
                }
                made.backgroundColor = action.backgroundColor
                return made
            })
        }
        guard let dataSource, dataSource.responds(to: #selector(UITableViewDataSource.tableView(_:commit:forRowAt:))),
              delegate?.tableView?(self, editingStyleForRowAt: path) ?? .delete == .delete else { return nil }
        let title = delegate?.tableView?(self, titleForDeleteConfirmationButtonForRowAt: path) ?? "Delete"
        return UISwipeActionsConfiguration(actions: [UIContextualAction(style: .destructive, title: title) { [weak self] _, _, done in
            if let self { self.dataSource?.tableView?(self, commit: .delete, forRowAt: path) }
            done(true)
        }])
    }

    func swipeWillBegin(at path: IndexPath) { tableDelegate?.tableView?(self, willBeginEditingRowAt: path) }
    func swipeDidEnd(at path: IndexPath) { tableDelegate?.tableView?(self, didEndEditingRowAt: path) }

    /// A tap on a cell's editing control: a green one inserts, a red one uncovers the delete button.
    @nonobjc func editControlTapped(in cell: UITableViewCell) {
        guard let path = indexPath(for: cell) else { return }
        switch cell.editingStyle {
        case .insert: dataSource?.tableView?(self, commit: .insert, forRowAt: path)
        case .delete: table.swipes?.open(cell, at: path)
        default: break
        }
    }

    /// A tap on a cell's detail button.
    @nonobjc func accessoryTapped(in cell: UITableViewCell) {
        guard let path = indexPath(for: cell) else { return }
        tableDelegate?.tableView?(self, accessoryButtonTappedForRowWith: path)
    }
}
