import UIKitPrivate
import Foundation
import CoreGraphics

// What a cell does in a table: its margins, background and separators, its accessory and editing controls, and
// the height it asks for.

/// A cell's place in a table.
final class TableCellPlacement {
    weak var table: UITableView?
    var separators = TableSeparators(top: .none, bottom: .none)
    var color: UIColor?
    var effect: UIVisualEffect?
    /// The corners the row rounds in an inset grouped table.
    var corners: SectionCorners?
    var topLine: UIView?
    var bottomLine: UIView?
    /// The margins the cell was given for its table.
    var givenMargins: UIEdgeInsets?
    /// The margins its content view was given, and whether that is moved in for editing.
    var givenContentMargins: UIEdgeInsets?
    var contentIsIndented = false

    init(table: UITableView) { self.table = table }
}

extension UITableViewCell {
    /// The margins a table gives the cells it shows, whose sides in an inset grouped one go by its width and its own
    /// margins; observed on Mac Catalyst 27.0, pinned by runTableSeparatorTests and runInsetGroupedMarginTests.
    @nonobjc static func tableMargins(in table: UITableView) -> UIEdgeInsets {
        let side: CGFloat = table.style == .insetGrouped ? table.rowMargins.cellMargin(tableWidth: table.bounds.width, betweenSafeAreas: table.isBetweenSafeAreas) : 8
        return UIEdgeInsets(top: 15, left: side, bottom: 15, right: side)
    }

    /// Gives the cell and its content the margins of a cell in a table, in place of those a cell starts with or the table
    /// gave them before, unless the program set its own.
    @nonobjc func followMargins(of table: UITableView) {
        guard let placement = cell.placement else { return }
        let untouched = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        let margins = Self.tableMargins(in: table), given = placement.givenMargins
        if let given, insetsEqual(given, margins) { return }
        if insetsEqual(ownMargins, given ?? untouched) { layoutMargins = margins }
        placement.givenMargins = margins
        giveContentMargins(indented: placement.contentIsIndented)
        setNeedsLayout()
    }

    /// Gives the content view the margins it has beside what the table puts around it, unless the program set its own.
    ///
    /// QUIRK: they are 8 points, and 16 at the side where the content begins when it is moved in for editing; where the
    /// content reaches the cell's edge the cell's own margin counts as well. Observed on Mac Catalyst 27.0 with tables and
    /// cells of margins from 0 to 50, pinned by runEditedCellTests.
    @nonobjc func giveContentMargins(indented: Bool) {
        guard let placement = cell.placement, !(contentView is UIListContentView) else { return }
        placement.contentIsIndented = indented
        let leading: CGFloat = indented ? 16 : 8, mirrored = runsRightToLeft
        let margins = UIEdgeInsets(top: 15, left: mirrored ? 8 : leading, bottom: 15, right: mirrored ? leading : 8)
        let given = placement.givenContentMargins ?? UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        if !insetsEqual(given, margins), insetsEqual(contentView.ownMargins, given) { contentView.layoutMargins = margins }
        placement.givenContentMargins = margins
    }

    /// Takes on the margins and background of a cell in a table, unless the program set its own, and the table's direction.
    @nonobjc func join(_ table: UITableView) {
        followDirection(of: table)
        guard cell.placement?.table !== table else { return }
        let given = cell.placement?.givenMargins, givenContent = cell.placement?.givenContentMargins
        cell.placement?.topLine?.removeFromSuperview()
        cell.placement?.bottomLine?.removeFromSuperview()
        cell.placement = TableCellPlacement(table: table)
        cell.placement?.givenMargins = given
        cell.placement?.givenContentMargins = givenContent
        followMargins(of: table)
        if backgroundColor == nil, !showsBackgroundConfiguration, cell.backgroundView == nil {
            backgroundColor = table.style == .plain ? .systemBackground : .secondarySystemGroupedBackground
        }
        setNeedsLayout()
    }

    // MARK: Separators

    /// How far the separator's ends are from the cell's edges: the left one is where the line begins.
    ///
    /// QUIRK: in a cell that runs from right to left the left of a separator's inset is its right; observed on Mac Catalyst
    /// 27.0, pinned by runMirroredCellTests.
    @nonobjc var separatorEnds: (left: CGFloat, right: CGFloat) {
        let margins = sideMargins(of: self)
        // QUIRK: a line that was given no inset starts at the title of a cell with an image, which the editing controls
        // move, and not past the indentation; observed on Mac Catalyst 27.0, pinned by runCellImageAndSubtitleTests.
        let afterImage = shownImageSize.map { image in
            (cell.placement == nil ? 0 : directed(cell.contentView.frame, in: restingBounds).minX) + sideMargins(of: contentView).left
                + image.width + CellLabelLayout.imageSpacing
        }
        guard let table = cell.placement?.table else {
            let left = cell.separatorInsetIsSet ? nil : afterImage
            return (left ?? cell.separatorInset.left + margins.left, cell.separatorInset.right + margins.right)
        }
        let given = givenSeparatorInset(in: table)
        // QUIRK: a cell's own inset is from its edges in a table, and past its margins outside one; observed on Mac
        // Catalyst 27.0, pinned by runTableSeparatorTests.
        // QUIRK: a separator that was given no inset starts where the text does, at the table's left margin or the content
        // view's if they are deeper than 16 points. The rows of an inset grouped table are already inside the table's, and
        // those 16 points are from the table's edge. Observed on Mac Catalyst 27.0, pinned by runTableCellMarginTests and
        // runInsetGroupedMarginTests.
        // QUIRK: the line ends at the table's section index; observed on Mac Catalyst 27.0, pinned by runEditedCellTests.
        var ends = TableSeparators.insets(given: given.map { ($0.left, $0.right) },
                                      fromMargins: table.separatorInsetReference == .fromAutomaticInsets,
                                      margins: (margins.left, margins.right),
                                      leadingMargins: [table.style == .insetGrouped ? 0 : sideMargins(of: table).left, sideMargins(of: contentView).left],
                                      leastLeading: TableSeparators.automaticLeading - (runsRightToLeft ? table.rowMargins.right : table.rowMargins.left), afterImage: afterImage)
        if given == nil { ends.right = max(ends.right, indexWidth) }
        return (ends.left, ends.right)
    }

    /// A view's side margins, the left one being where the cell's content begins.
    @nonobjc func sideMargins(of view: UIView) -> (left: CGFloat, right: CGFloat) {
        let margins = view.layoutMargins
        return runsRightToLeft ? (margins.right, margins.left) : (margins.left, margins.right)
    }

    /// The inset the cell was given, or else its table.
    @nonobjc func givenSeparatorInset(in table: UITableView) -> UIEdgeInsets? {
        cell.separatorInsetIsSet ? cell.separatorInset : table.table.separatorInsetIsSet ? table.separatorInset : nil
    }

    /// Places the lines the table asked for over the cell's first and last points.
    @nonobjc func layOutSeparators() {
        guard let placement = cell.placement else { return }
        layOutSectionCorners(placement.corners)
        let ends = separatorEnds
        func show(_ line: inout UIView?, _ kind: TableSeparators.Line, atTop: Bool) {
            guard let frame = TableSeparators.frame(kind, atTop: atTop, in: restingBounds, leading: ends.left, trailing: ends.right)
                .map({ directed($0, in: restingBounds) }) else {
                line?.removeFromSuperview()
                line = nil
                return
            }
            let view = line ?? UIView(frame: frame)
            line = view
            view.isUserInteractionEnabled = false
            view.frame = frame
            Self.paint(view, placement.color, placement.effect)
            if view.superview !== self { addSubview(view) }
        }
        show(&placement.topLine, placement.separators.top, atTop: true)
        show(&placement.bottomLine, placement.separators.bottom, atTop: false)
        updateSeparatorVisibility()
    }

    /// Colors a separator, or shows its effect in it.
    ///
    /// QUIRK: a vibrancy effect takes the place of the color, being laid over white, while a blur is laid over the color;
    /// observed on Mac Catalyst 27.0 in the views of a cell's separator, pinned by runTableSeparatorTests.
    @nonobjc private static func paint(_ line: UIView, _ color: UIColor?, _ effect: UIVisualEffect?) {
        let vibrant = effect is UIVibrancyEffect
        line.backgroundColor = vibrant ? nil : color
        var shown = line.subviews.first as? UIVisualEffectView
        guard let effect else {
            shown?.removeFromSuperview()
            return
        }
        if shown == nil {
            let made = UIVisualEffectView(effect: effect)
            line.addSubview(made)
            shown = made
        }
        if shown?.effect != effect { shown?.effect = effect }
        shown?.frame = line.bounds
        shown?.contentView.backgroundColor = vibrant ? .white : nil
    }

    /// QUIRK: a selected cell's separator is there but transparent; observed on Mac Catalyst 27.0, pinned by
    /// runTableSeparatorTests.
    @nonobjc func updateSeparatorVisibility() {
        cell.placement?.bottomLine?.alpha = cell.selected ? 0 : 1
    }

    // MARK: Accessories and editing controls

    /// Where the content view and what is beside it go at a size. A cell that runs from right to left is the other way
    /// round as a whole, its table's section index included.
    @nonobjc func parts(in whole: CGRect) -> CellLayout.Parts {
        let accessory = cell.editing ? cell.editingAccessoryView : cell.accessoryView
        let type = cell.editing ? cell.editingAccessoryType : cell.accessoryType
        let inTable = cell.placement != nil, margins = sideMargins(of: self), index = indexWidth
        let free = cell.placement?.table?.contentSafeArea ?? TableLayout.RowMargins()
        let parts = CellLayout.parts(
            in: whole, accessoryType: type.rawValue, accessoryViewSize: accessory?.frame.size,
            margin: inTable ? max(16, margins.right, index) : CellLayout.accessoryMargin,
            leadingMargin: inTable ? max(16, margins.left) : 16, reserved: max(index, runsRightToLeft ? free.left : free.right),
            leadingReserved: runsRightToLeft ? free.right : free.left,
            editControlSize: cell.editing && cell.editingStyle != .none ? CellGlyph.delete.size : nil,
            indents: cell.editing && cell.shouldIndentWhileEditing,
            reorderControlWidth: cell.editing && cell.showsReorderControl && cell.movable ? CellGlyph.reorder.size.width : nil)
        return runsRightToLeft ? parts.mirrored(in: whole) : parts
    }

    /// The width of the table's section index where it is over the cell.
    ///
    /// QUIRK: the rows of an inset grouped table are laid out as without one, and in the others the cell's margin at that side
    /// is part of it, while the safe area at that side is beside it; observed on Mac Catalyst 27.0, pinned by
    /// runEditedCellTests and runTableSafeAreaTests.
    @nonobjc private var indexWidth: CGFloat {
        guard let table = cell.placement?.table, table.style != .insetGrouped else { return 0 }
        return table.sectionIndexWidth
    }

    /// Places the content view, the accessory and the editing controls.
    @nonobjc func layOutParts() {
        let parts = parts(in: restingBounds)
        cell.contentView.frame = parts.content
        giveContentMargins(indented: cell.editing && (cell.editingStyle != .none || cell.shouldIndentWhileEditing))
        if let frame = parts.reorderLine {
            let line = cell.reorderLine ?? UIView(frame: frame)
            cell.reorderLine = line
            line.backgroundColor = .separator
            line.frame = frame
            if line.superview !== self { addSubview(line) }
        } else {
            cell.reorderLine?.removeFromSuperview()
            cell.reorderLine = nil
        }
        let accessory = cell.editing ? cell.editingAccessoryView : cell.accessoryView
        for view in [cell.accessoryView, cell.editingAccessoryView] where view !== accessory {
            if view?.superview === self { view?.removeFromSuperview() }
        }
        if let accessory, let frame = parts.accessoryView {
            accessory.frame = frame
            if accessory.superview !== self { addSubview(accessory) }
        }
        let type = cell.editing ? cell.editingAccessoryType : cell.accessoryType
        if let frame = parts.mark {
            let view = cell.mark ?? UIImageView(frame: frame)
            cell.mark = view
            view.image = type == .checkmark ? CellGlyph.checkmark.image : CellGlyph.disclosureImage(mirrored: runsRightToLeft)
            view.tintColor = type == .checkmark ? nil : .tertiaryLabel
            view.frame = frame
            if view.superview !== self { addSubview(view) }
        } else {
            cell.mark?.removeFromSuperview()
            cell.mark = nil
        }
        control(\.detailButton, .detail, at: parts.detailButton, tint: nil) { cell in
            cell.cell.placement?.table?.accessoryTapped(in: cell)
        }
        let edit: (glyph: CellGlyph, tint: UIColor?)
        switch cell.editingStyle {
        case .insert: edit = (.insert, .systemGreen)
        case .delete: edit = (.delete, .systemRed)
        default: edit = cell.selected ? (.selected, nil) : (.unselected, .tertiaryLabel)
        }
        control(\.editControl, edit.glyph, at: parts.editControl, tint: edit.tint) { cell in
            cell.cell.placement?.table?.editControlTapped(in: cell)
        }
        // Selecting several rows, a tap anywhere on the row counts.
        cell.editControl?.isUserInteractionEnabled = cell.editingStyle == .insert || cell.editingStyle == .delete
        control(\.reorderControl, .reorder, at: parts.reorderControl, tint: .tertiaryLabel) { _ in }
        if let control = cell.reorderControl, control.gestureRecognizers?.isEmpty ?? true {
            let handler = TableReorderHandler(cell: self)
            control.addGestureRecognizer(handler.recognizer)
            cell.reorderHandler = handler
        }
    }

    @nonobjc private func control(_ path: ReferenceWritableKeyPath<CellRecord, CellControl?>, _ glyph: CellGlyph, at frame: CGRect?, tint: UIColor?,
                                  action: @escaping (UITableViewCell) -> Void) {
        guard let frame else {
            cell[keyPath: path]?.removeFromSuperview()
            cell[keyPath: path] = nil
            return
        }
        let view = cell[keyPath: path] ?? CellControl(glyph)
        cell[keyPath: path] = view
        view.show(glyph, tint: tint)
        view.action = { [weak self] in if let self { action(self) } }
        view.frame = frame
        if view.superview !== self { addSubview(view) }
    }

    // MARK: Height

    /// The height of the content at the cell's width: its content configuration's, its constraints' or its labels'.
    @nonobjc func fittingContentHeight(width: CGFloat) -> CGFloat {
        updateConfigurationIfWaiting()
        let room = parts(in: CGRect(x: 0, y: 0, width: width, height: 0)).content.width
        if showsContentConfiguration || contentView.hasConstrainedContent { return contentView.fittingHeight(width: room) }
        return fittingLabelHeight(width: room)
    }

    /// The room for the separator below the content, which a cell of a table without separators does not have.
    ///
    /// QUIRK: a cell in no table has it too, and it counts in the fitting size; observed with the three separator styles in
    /// the three table styles on Mac Catalyst 27.0, pinned by runTableScrollPlaceTests.
    @nonobjc var separatorRoom: CGFloat { cell.hasSeparator ? TableMetrics.separatorHeight : 0 }

    /// The height of a self-sized row: what the cell fits in at its width, with its separator.
    @nonobjc var fittingRowHeight: CGFloat {
        systemLayoutSizeFitting(CGSize(width: bounds.width, height: 0), withHorizontalFittingPriority: .required,
                                verticalFittingPriority: .fittingSizeLevel).height
    }
}

extension UIView {
    /// The bounds of a cell when it is not slid aside over its swipe actions, which its parts are laid out in.
    @nonobjc var restingBounds: CGRect { CGRect(origin: .zero, size: bounds.size) }

    /// The height a content view needs at a width: its constraints', else what it says fits.
    @nonobjc func fittingHeight(width: CGFloat) -> CGFloat {
        if !(self is UIListContentView), hasConstrainedContent {
            return systemLayoutSizeFitting(CGSize(width: width, height: 0), withHorizontalFittingPriority: .required,
                                           verticalFittingPriority: .fittingSizeLevel).height
        }
        return sizeThatFits(CGSize(width: width, height: 0)).height
    }
}
