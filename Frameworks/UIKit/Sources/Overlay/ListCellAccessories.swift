import UIKitPrivate
import Foundation
import CoreGraphics

// The accessories a list cell draws: which are on show, in what order, their views and what tapping them does.
// Their order and frames were observed on Mac Catalyst 27.0 and are pinned by runListAccessoryTests.

/// A label or mark a list cell shows for an accessory, and what tapping it does.
struct ListAccessoryView {
    let accessory: __UICellAccessory
    let view: UIView
}

extension __UICellAccessory {
    /// Whether the accessory is at the leading edge.
    @nonobjc var isLeading: Bool {
        if let custom = self as? __UICellAccessoryCustomView { return custom.edge == .leading }
        return self is __UICellAccessoryMultiselect || self is __UICellAccessoryDelete || self is __UICellAccessoryInsert
            || self is __UICellAccessoryOutlineDisclosure
    }

    /// The place among the accessories of an edge, from its leading end; the order given does not count.
    @nonobjc var rank: Int {
        switch self {
        case is __UICellAccessoryMultiselect, is __UICellAccessoryLabel: return 0
        case is __UICellAccessoryDelete, is __UICellAccessoryPopUpMenu: return 1
        case is __UICellAccessoryInsert, is __UICellAccessoryCheckmark: return 2
        case is __UICellAccessoryOutlineDisclosure, is __UICellAccessoryDetail: return 3
        case is __UICellAccessoryDisclosureIndicator: return 4
        default: return 5
        }
    }

    /// Whether the accessory shows in or out of editing.
    @nonobjc func shows(editing: Bool) -> Bool {
        switch state {
        case .whenEditing: return editing
        case .whenNotEditing: return !editing
        default: return true
        }
    }

    /// The width of the slot the accessory is centred in; 0 for its own.
    @nonobjc var slot: CGFloat { width == __UICellAccessoryStandardDimension ? ListCellLayout.standardSlot : max(0, width) }
}

extension UICollectionViewListCell {
    /// The width between the accessories.
    override func _compatContentWidth(inWidth width: CGFloat) -> CGFloat {
        accessoryLayout(in: CGSize(width: width, height: 0)).layout.content.width
    }

    /// Takes the indentation of the item's level in an outline.
    ///
    /// QUIRK: the level is set after the data source gave the cell, and a level is 20 points wide in a sidebar;
    /// observed on Mac Catalyst 27.0, pinned by runListOutlineTests.
    override func _compatPlaced() {
        if collectionCell.level != listCell.outlineLevel {
            listCell.outlineLevel = collectionCell.level
            listCell.indentationLevel = collectionCell.level
        }
        if !listCell.setsIndentationWidth { listCell.indentationWidth = collectionCell.place.isInSidebar ? 20 : 10 }
    }

    /// A tap on a row with an outline disclosure in the header style opens or closes the item.
    override func _compatTakesTap() -> Bool {
        let shown = shownAccessories(leading: true).compactMap { $0 as? __UICellAccessoryOutlineDisclosure }
        guard let outline = shown.first(where: { $0.disclosureStyle == .header }) else { return false }
        tapped(outline)
        return true
    }

    /// How far from the row's leading edge its line starts: with the text of list content, at the margin of other content, and at the edge
    /// without a content configuration.
    @nonobjc func separatorStart(content: CGRect) -> CGFloat {
        guard showsContentConfiguration else { return 0 }
        let start = directed(content, in: bounds).minX
        let margins = collectionCell.place.margins
        guard let list = contentView as? UIListContentView else { return start + (runsRightToLeft ? margins.right : margins.left) }
        list.layoutIfNeeded()
        return start + (list.textLayoutGuide.map { list.directed($0.layoutFrame, in: list.bounds).minX } ?? list.directionalLayoutMargins.leading)
    }

    /// The accessories on show at an edge, from the leading end: the standard ones in their order, then custom views
    /// where their positions say.
    @nonobjc func shownAccessories(leading: Bool) -> [__UICellAccessory] {
        let editing = collectionCell.editing
        let shown = listCell.objcAccessories.filter { $0.isLeading == leading && $0.shows(editing: editing) }
        var ordered = shown.filter { !($0 is __UICellAccessoryCustomView) }.enumerated()
            .sorted { ($0.element.rank, $0.offset) < ($1.element.rank, $1.offset) }.map(\.element)
        for case let custom as __UICellAccessoryCustomView in shown {
            ordered.insert(custom, at: min(ordered.count, Int(clamping: custom.position(ordered))))
        }
        return ordered
    }

    /// Where the accessories on show and the content go at a size.
    @nonobjc func accessoryLayout(in size: CGSize) -> (layout: ListCellLayout, leading: [ListAccessoryView], trailing: [ListAccessoryView]) {
        let leading = shownAccessories(leading: true).map(view(for:)), trailing = shownAccessories(leading: false).map(view(for:))
        func measured(_ shown: ListAccessoryView) -> ListCellLayout.Accessory {
            ListCellLayout.Accessory(size: Self.size(of: shown), slot: shown.accessory.slot)
        }
        let place = collectionCell.place, mirrored = runsRightToLeft, inList = place.appearance != nil
        // The view's margins count where they reach into the row.
        let margins = inList ? ListSides(left: max(place.margins.left, layoutMargins.left - place.safe.left),
                                         right: max(place.margins.right, layoutMargins.right - place.safe.right)) : ListSides(left: 16, right: 16)
        let layout = ListCellLayout(size: size, leading: leading.map(measured), trailing: trailing.map(measured),
                                    dividesLast: (trailing.last?.accessory as? __UICellAccessoryReorder)?.separator ?? false,
                                    margin: mirrored ? margins.right : margins.left,
                                    trailingMargin: mirrored ? margins.left : margins.right,
                                    indent: CGFloat(listCell.indentationLevel) * listCell.indentationWidth,
                                    indentsAccessories: listCell.indentsAccessories,
                                    safe: mirrored ? (place.safe.right, place.safe.left) : (place.safe.left, place.safe.right))
        return (layout, leading, trailing)
    }

    @nonobjc private static func size(of shown: ListAccessoryView) -> CGSize {
        switch shown.view {
        case let label as UILabel:
            let size = label.sizeThatFits(.zero)
            return CGSize(width: size.width.rounded(.up), height: size.height.rounded(.up))
        case let control as CellControl: return control.glyphView.image?.size ?? .zero
        case let image as UIImageView where shown.accessory is __UICellAccessoryCheckmark: return image.image?.size ?? .zero
        default:
            let size = shown.view.bounds.size
            return size == .zero ? shown.view.sizeThatFits(.zero) : size
        }
    }

    /// The view showing an accessory, kept while the cell has it.
    @nonobjc private func view(for accessory: __UICellAccessory) -> ListAccessoryView {
        if let made = listCell.accessoryViews[ObjectIdentifier(accessory)] {
            tint(made)
            return made
        }
        let view: UIView
        switch accessory {
        case let custom as __UICellAccessoryCustomView: view = custom.customView
        case let label as __UICellAccessoryLabel:
            let made = UILabel(frame: .zero)
            made.text = label.shownText
            made.font = label.textFont
            made.adjustsFontForContentSizeCategory = label.adjustsFont
            made.textAlignment = .center
            view = made
        case is __UICellAccessoryCheckmark: view = UIImageView(image: CellGlyph.checkmark.image)
        case is __UICellAccessoryPopUpMenu:
            let made = UIButton(type: .system)
            made.menu = (accessory as? __UICellAccessoryPopUpMenu)?.shownMenu
            made.showsMenuAsPrimaryAction = true
            made.setTitle(made.menu?.title, for: .normal)
            view = made
        default:
            let made = CellControl(glyph(of: accessory))
            made.action = { [weak self, weak accessory] in if let self, let accessory { self.tapped(accessory) } }
            // The indicator is part of the row, and a tap on a selection circle selects the row.
            made.isUserInteractionEnabled = !(accessory is __UICellAccessoryDisclosureIndicator || accessory is __UICellAccessoryMultiselect)
            if accessory is __UICellAccessoryReorder {
                let handler = ListReorderHandler(cell: self)
                made.addGestureRecognizer(handler.recognizer)
                listCell.reorderHandler = handler
            }
            view = made
        }
        let made = ListAccessoryView(accessory: accessory, view: view)
        listCell.accessoryViews[ObjectIdentifier(accessory)] = made
        tint(made)
        return made
    }

    @nonobjc private func glyph(of accessory: __UICellAccessory) -> CellGlyph {
        switch accessory {
        case is __UICellAccessoryDetail: return .detail
        case is __UICellAccessoryDelete: return .delete
        case is __UICellAccessoryInsert: return .insert
        case is __UICellAccessoryReorder: return .reorder
        case is __UICellAccessoryMultiselect: return isSelected ? .selected : .unselected
        case is __UICellAccessoryOutlineDisclosure: return .outlineDisclosure
        default: return .disclosure
        }
    }

    /// Gives an accessory's view its color, and its mark where the cell's state changes it.
    @nonobjc private func tint(_ shown: ListAccessoryView) {
        let accessory = shown.accessory
        shown.view.isHidden = accessory.hiddenFlag
        switch shown.view {
        case let label as UILabel where accessory is __UICellAccessoryLabel: label.textColor = accessory.tint ?? .secondaryLabel
        case let control as CellControl:
            let color: UIColor?
            switch accessory {
            case let delete as __UICellAccessoryDelete: color = delete.background ?? .systemRed
            case let insert as __UICellAccessoryInsert: color = insert.background ?? .systemGreen
            case is __UICellAccessoryDisclosureIndicator, is __UICellAccessoryReorder: color = .tertiaryLabel
            case is __UICellAccessoryOutlineDisclosure: color = .secondaryLabel
            case let circle as __UICellAccessoryMultiselect: color = isSelected ? circle.background : .tertiaryLabel
            default: color = nil
            }
            control.show(glyph(of: accessory), tint: accessory.tint ?? color)
            if accessory is __UICellAccessoryOutlineDisclosure {
                // An open item's indicator points down, a closed one's at the end of the line.
                control.glyphView.transform = isExpanded ? CGAffineTransform(rotationAngle: .pi / 2)
                    : runsRightToLeft ? CGAffineTransform(scaleX: -1, y: 1) : .identity
            } else if accessory is __UICellAccessoryDisclosureIndicator {
                control.glyphView.transform = runsRightToLeft ? CGAffineTransform(scaleX: -1, y: 1) : .identity
            }
        case let image as UIImageView where accessory is __UICellAccessoryCheckmark: image.tintColor = accessory.tint
        default: if let tint = accessory.tint { shown.view.tintColor = tint }
        }
    }

    /// Places the accessories on show and takes away the others. Returns the content's frame.
    @nonobjc func layOutAccessories() -> CGRect {
        let (layout, leading, trailing) = accessoryLayout(in: bounds.size)
        var shown: Set<ObjectIdentifier> = []
        for (accessory, frame) in zip(leading + trailing, layout.leading + layout.trailing) {
            accessory.view.frame = directed(frame, in: bounds)
            if accessory.view.superview !== self { addSubview(accessory.view) }
            shown.insert(ObjectIdentifier(accessory.view))
        }
        for made in listCell.accessoryViews.values where !shown.contains(ObjectIdentifier(made.view)) && made.view.superview === self {
            made.view.removeFromSuperview()
        }
        if let frame = layout.divider {
            let line = listCell.divider ?? UIView(frame: frame)
            listCell.divider = line
            line.backgroundColor = .separator
            line.frame = directed(frame, in: bounds)
            if line.superview !== self { addSubview(line) }
        } else {
            listCell.divider?.removeFromSuperview()
            listCell.divider = nil
        }
        return directed(layout.content, in: bounds)
    }

    /// Forgets the views of accessories the cell no longer has.
    @nonobjc func accessoriesChanged() {
        let kept = Set(listCell.objcAccessories.map(ObjectIdentifier.init))
        for (key, made) in listCell.accessoryViews where !kept.contains(key) {
            if made.view.superview === self { made.view.removeFromSuperview() }
            listCell.accessoryViews[key] = nil
        }
        setNeedsLayout()
        contentChanged()
    }

    /// Whether the item's children show in the data source's section snapshot.
    @nonobjc var isExpanded: Bool {
        guard let list = collectionView, let path = list.indexPath(for: self) else { return false }
        return list.collection.outline?.isExpanded(at: path) ?? false
    }

    /// Runs an accessory's handler, or what it does without one: a delete control uncovers the row's trailing swipe
    /// actions, and an outline's opens or closes the item.
    @nonobjc func tapped(_ accessory: __UICellAccessory) {
        guard let list = collectionView else { return }
        switch accessory {
        case let detail as __UICellAccessoryDetail: detail.handler?()
        case let insert as __UICellAccessoryInsert: insert.handler?()
        case let delete as __UICellAccessoryDelete:
            if let handler = delete.handler { handler() } else if let path = list.indexPath(for: self) { list.swipeController.open(self, at: path) }
        case let outline as __UICellAccessoryOutlineDisclosure:
            if let handler = outline.handler {
                handler()
            } else if let path = list.indexPath(for: self) {
                list.collection.outline?.toggleExpansion(at: path)
                setNeedsUpdate()
            }
        default: break
        }
    }
}

/// Moves a list's row with a drag of its reorder control.
final class ListReorderHandler: NSObject {
    weak var cell: UICollectionViewListCell?
    let recognizer = UIPanGestureRecognizer()

    init(cell: UICollectionViewListCell) {
        self.cell = cell
        super.init()
        recognizer.addTarget(self, action: #selector(pan(_:)))
    }

    @objc private func pan(_ recognizer: UIPanGestureRecognizer) {
        guard let cell, let list = cell.collectionView else { return }
        switch recognizer.state {
        case .began:
            guard let path = list.indexPath(for: cell), list.beginInteractiveMovementForItem(at: path) else { return }
            // The drag that moves the row does not scroll the list.
            list.panGestureRecognizer.isEnabled = false
            list.panGestureRecognizer.isEnabled = true
        case .changed: list.updateInteractiveMovementTargetPosition(CGPoint(x: list.bounds.midX, y: recognizer.location(in: list).y))
        case .ended: list.endInteractiveMovement()
        case .cancelled, .failed: list.cancelInteractiveMovement()
        default: break
        }
    }
}
