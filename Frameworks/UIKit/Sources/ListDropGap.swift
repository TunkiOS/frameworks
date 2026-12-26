import Foundation
import CoreGraphics
import QuartzCore
import UIKitPrivate

/// Moves the cells of a list apart where a drop would insert, and back.
///
/// Only the picture moves, by an animation that stays: the cells keep their frames, so that the layout, and what is
/// under the finger, are as they were.
final class ListDropGap {
    static let key = "dropGap"
    private static let duration: CFTimeInterval = 0.2
    private var moved: [ObjectIdentifier: (cell: UIView, by: CGPoint)] = [:]

    /// Has each cell drawn away from its place by an offset; cells that are not named go back.
    func show(_ offsets: [(cell: UIView, by: CGPoint)]) {
        var wanted: [ObjectIdentifier: (cell: UIView, by: CGPoint)] = [:]
        for offset in offsets where offset.by != .zero { wanted[ObjectIdentifier(offset.cell)] = offset }
        for (id, old) in moved where wanted[id] == nil { move(old.cell, from: old.by, to: .zero) }
        for (id, new) in wanted where moved[id]?.by != new.by { move(new.cell, from: moved[id]?.by ?? .zero, to: new.by) }
        moved = wanted
    }

    private func move(_ cell: UIView, from old: CGPoint, to new: CGPoint) {
        let animation = CABasicAnimation(keyPath: "position")
        animation.isAdditive = true
        animation.fromValue = NSValue(cgPoint: old)
        animation.toValue = NSValue(cgPoint: new)
        animation.duration = Self.duration
        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        // A cell back in its place needs it no more.
        if new != .zero {
            animation.fillMode = .forwards
            animation.isRemovedOnCompletion = false
        }
        cell.layer.add(animation, forKey: Self.key)
    }
}

extension DropGap {
    /// How far a row is drawn from its place, given the frames of its section's rows.
    func offset(of index: Int, count: Int, frame: (Int) -> CGRect) -> CGPoint {
        let slot = slot(of: index), here = frame(index).origin
        guard slot >= count else {
            let there = frame(slot).origin
            return CGPoint(x: there.x - here.x, y: there.y - here.y)
        }
        // Past the last one there is no frame: as far on as the last is from the one before it.
        guard count > 1 else { return CGPoint(x: 0, y: frame(index).height) }
        let before = frame(count - 2).origin, last = frame(count - 1).origin
        return CGPoint(x: last.x - before.x, y: last.y - before.y)
    }
}

extension UITableView {
    /// The offsets that open a gap as high as the dragged row, or as the row that would make room.
    @nonobjc func dropOffsets(for proposal: UIDropProposal, over path: RowPath?, source: RowPath?) -> [(cell: UIView, by: CGPoint)] {
        guard (proposal as? UITableViewDropProposal)?.intent == .insertAtDestinationIndexPath, let path else { return [] }
        let gap = DropGap(destination: path.row, source: source.flatMap { $0.section == path.section ? $0.row : nil })
        let height = tableLayout.rect(forRow: source ?? path).height, room = height > 0 ? height : 44
        return table.visibleCells.compactMap { place, cell in
            guard place.section == path.section else { return nil }
            return (cell, CGPoint(x: 0, y: CGFloat(gap.slot(of: place.row) - place.row) * room))
        }
    }
}

extension UICollectionView {
    /// The offsets that put each item where the next one, or the one before it, is.
    @nonobjc func dropOffsets(for proposal: UIDropProposal, over path: RowPath?, source: RowPath?) -> [(cell: UIView, by: CGPoint)] {
        guard (proposal as? UICollectionViewDropProposal)?.intent == .insertAtDestinationIndexPath, let path else { return [] }
        let gap = DropGap(destination: path.row, source: source.flatMap { $0.section == path.section ? $0.row : nil })
        let count = numberOfItems(inSection: path.section)
        return collection.visibleCells.compactMap { place, cell -> (cell: UIView, by: CGPoint)? in
            guard place.section == path.section, place.row < count else { return nil }
            return (cell, gap.offset(of: place.row, count: count) { row in
                layoutAttributesForItem(at: IndexPath(indexes: [path.section, row]))?.frame ?? cell.frame
            })
        }
    }
}
