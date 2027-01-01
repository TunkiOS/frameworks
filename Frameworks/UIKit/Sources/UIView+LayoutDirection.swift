import Foundation
import CoreGraphics

// What the direction of a view's content decides, and what a change of it lays out again.

extension UIView {
    /// Whether the view's content runs from right to left.
    @nonobjc var runsRightToLeft: Bool { effectiveUserInterfaceLayoutDirection == .rightToLeft }

    /// A rectangle as it is in a view whose content runs from right to left: on the other side of a width.
    @nonobjc final func directed(_ rect: CGRect, in whole: CGRect) -> CGRect {
        runsRightToLeft ? rect.mirrored(in: whole) : rect
    }

    /// The content turned around: the margins that go by its direction change sides, and what the view places by it is laid
    /// out again.
    @nonobjc func layoutDirectionChanged() {
        if hasLayoutRecord {
            if let margins = layoutRecord.directionalMargins {
                layoutRecord.margins = ownMargins
                if margins.leading != margins.trailing { marginsChanged() }
            }
            if !layoutRecord.constraints.isEmpty { constraintsChanged(near: self) }
        }
        if let list = self as? UICollectionView, hasLayoutRecord || list.collection.layout != nil { list.collectionViewLayout.invalidateLayout() }
        if self is UIControl || self is UILabel || self is UIStackView || self is UITableViewCell || self is UITableViewHeaderFooterView
            || self is UICollectionReusableView || self is UITableView || self is UICollectionView || self is UIListContentView {
            constraintsChanged(near: self)
            setNeedsDisplay()
        }
    }
}

extension UIView {
    /// Runs as the list showing the view does.
    ///
    /// QUIRK: a list gives the cells it shows, and its titles, its own semantic content attribute in place of theirs; observed on
    /// Mac Catalyst 27.0 with tables and collection views, pinned by runMirroredCellTests and runMirroredCollectionTests.
    @nonobjc func followDirection(of list: UIScrollView) {
        let attribute = list.semanticContentAttribute
        if semanticContentAttribute != attribute || (contentOfElement.map { $0.semanticContentAttribute != attribute } ?? false) {
            semanticContentAttribute = attribute
        }
    }

    /// The content view of a cell, a header or a footer.
    @nonobjc var contentOfElement: UIView? {
        switch self {
        case let cell as UITableViewCell: return cell.cell.contentView
        case let view as UITableViewHeaderFooterView: return view.headerFooter.contentView
        case let cell as UICollectionViewCell: return cell.collectionCell.contentView
        default: return nil
        }
    }

    /// Gives a cell's content view the cell's attribute, which it has when a content configuration made it too.
    @nonobjc func takeDirection(_ content: UIView) {
        if content.semanticContentAttribute != semanticContentAttribute { content.semanticContentAttribute = semanticContentAttribute }
    }

    /// Passes a new attribute on: a cell's to its content view, and a list's to the elements it shows.
    @nonobjc func passDirectionOn() {
        if let content = contentOfElement { takeDirection(content) }
        if let list = self as? UITableView {
            for cell in list.table.visibleCells.values { cell.followDirection(of: list) }
            for view in Array(list.table.visibleHeaders.values) + Array(list.table.visibleFooters.values)
            where (view as? UITableViewHeaderFooterView)?.headerFooter.isMadeByTable == true {
                view.followDirection(of: list)
            }
        } else if let list = self as? UICollectionView {
            for view in Array(list.collection.visibleCells.values) as [UIView] + Array(list.collection.visibleSupplementaryViews.values) {
                view.followDirection(of: list)
            }
        }
    }
}

extension CGRect {
    /// The rectangle as far from the right of another as it is from its left.
    func mirrored(in whole: CGRect) -> CGRect {
        CGRect(x: whole.minX + whole.maxX - maxX, y: minY, width: width, height: height)
    }
}
