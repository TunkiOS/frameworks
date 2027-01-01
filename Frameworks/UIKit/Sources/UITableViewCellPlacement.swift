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

    init(table: UITableView) { self.table = table }
}

extension UITableViewCell {
    /// The margins a table gives the cells it shows, whose sides in an inset grouped one go by its width and its own
    /// margins; observed on Mac Catalyst 27.0, pinned by runTableSeparatorTests and runInsetGroupedMarginTests.
    @nonobjc static func tableMargins(in table: UITableView) -> UIEdgeInsets {
        let side: CGFloat = table.style == .insetGrouped ? table.rowMargins.cellMargin(tableWidth: table.bounds.width) : 8
        return UIEdgeInsets(top: 15, left: side, bottom: 15, right: side)
    }

    /// Gives the cell and its content the margins of a cell in a table, in place of those a cell starts with or the table
    /// gave them before, unless the program set its own.
    @nonobjc func followMargins(of table: UITableView) {
        guard let placement = cell.placement else { return }
        let untouched = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        let margins = Self.tableMargins(in: table), given = placement.givenMargins
        if let given, insetsEqual(given, margins) { return }
        for view in [self, contentView] where !(view is UIListContentView) && insetsEqual(view.ownMargins, given ?? untouched) {
            view.layoutMargins = margins
        }
        placement.givenMargins = margins
        setNeedsLayout()
    }

    /// Takes on the margins and background of a cell in a table, unless the program set its own.
    @nonobjc func join(_ table: UITableView) {
        guard cell.placement?.table !== table else { return }
        let given = cell.placement?.givenMargins
        cell.placement?.topLine?.removeFromSuperview()
        cell.placement?.bottomLine?.removeFromSuperview()
        cell.placement = TableCellPlacement(table: table)
        cell.placement?.givenMargins = given
        followMargins(of: table)
        if backgroundColor == nil, !showsBackgroundConfiguration, cell.backgroundView == nil {
            backgroundColor = table.style == .plain ? .systemBackground : .secondarySystemGroupedBackground
        }
        setNeedsLayout()
    }

    // MARK: Separators

    /// How far the separator's ends are from the cell's edges.
    @nonobjc var separatorEnds: (left: CGFloat, right: CGFloat) {
        let margins = layoutMargins
        // QUIRK: a line that was given no inset starts at the title of a cell with an image, which the editing controls
        // move, and not past the indentation; observed on Mac Catalyst 27.0, pinned by runCellImageAndSubtitleTests.
        let afterImage = shownImageSize.map { image in
            (cell.placement == nil ? 0 : cell.contentView.frame.minX) + cell.contentView.layoutMargins.left + image.width + CellLabelLayout.imageSpacing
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
        return TableSeparators.insets(given: given.map { ($0.left, $0.right) },
                                      fromMargins: table.separatorInsetReference == .fromAutomaticInsets,
                                      margins: (margins.left, margins.right),
                                      leadingMargins: [table.style == .insetGrouped ? 0 : table.layoutMargins.left, contentView.layoutMargins.left],
                                      leastLeading: TableSeparators.automaticLeading - table.rowMargins.left, afterImage: afterImage)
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
            guard let frame = TableSeparators.frame(kind, atTop: atTop, in: besideIndex(restingBounds), leading: ends.left, trailing: ends.right) else {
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

    /// Where the content view and what is beside it go at a size.
    @nonobjc func parts(in whole: CGRect) -> CellLayout.Parts {
        let bounds = besideIndex(whole)
        let accessory = cell.editing ? cell.editingAccessoryView : cell.accessoryView
        let type = cell.editing ? cell.editingAccessoryType : cell.accessoryType
        let inTable = cell.placement != nil
        return CellLayout.parts(
            in: bounds, accessoryType: type.rawValue, accessoryViewSize: accessory?.frame.size, margin: inTable ? 16 : CellLayout.accessoryMargin,
            editControlSize: cell.editing && cell.editingStyle != .none ? CellGlyph.delete.size : nil,
            indents: cell.editing && cell.shouldIndentWhileEditing,
            reorderControlWidth: cell.editing && cell.showsReorderControl && cell.movable ? CellGlyph.reorder.size.width : nil)
    }

    /// The part of a cell's rectangle that the table's section index leaves.
    @nonobjc private func besideIndex(_ whole: CGRect) -> CGRect {
        CGRect(x: whole.minX, y: whole.minY, width: max(0, whole.width - (cell.placement?.table?.sectionIndexWidth ?? 0)), height: whole.height)
    }

    /// Places the content view, the accessory and the editing controls.
    @nonobjc func layOutParts() {
        let parts = parts(in: restingBounds)
        cell.contentView.frame = parts.content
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
            view.image = (type == .checkmark ? CellGlyph.checkmark : .disclosure).image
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

    /// The height of a self-sized row: what the cell fits in at its width, and its separator.
    @nonobjc var fittingRowHeight: CGFloat {
        systemLayoutSizeFitting(CGSize(width: bounds.width, height: 0), withHorizontalFittingPriority: .required,
                                verticalFittingPriority: .fittingSizeLevel).height + TableMetrics.separatorHeight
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
