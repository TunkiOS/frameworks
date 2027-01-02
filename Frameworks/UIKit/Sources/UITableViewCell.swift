import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension UITableViewCell {
    @nonobjc final let cell = CellRecord()

    /// Reads a cell from an archive: its style and identifier, the archived content view and labels when
    /// there are some (new ones otherwise), then its values on top of the view's.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        cell.style = CellStyle(rawValue: coder.decodeInteger(forKey: "UITableViewCellStyle")) ?? .default
        cell.reuseIdentifier = coder.decoded("UIReuseIdentifier", as: String.self)
        let title = coder.decoded("UITextLabel", as: UILabel.self)
        let detail = coder.decoded("UIDetailTextLabel", as: UILabel.self)
        let image = coder.decoded("UIImageView", as: UIImageView.self)
        if let content = coder.decoded("UIContentView", as: UIView.self) {
            // The archived subviews put the content view in place.
            cell.contentView = content
        } else {
            let content = UIView(frame: bounds)
            cell.contentView = content
            addSubview(content)
        }
        if let title {
            cell.textLabel = title
            cell.detailTextLabel = detail
            cell.imageView = image
        } else {
            setUpLabels()
        }
        decodeCell(from: coder)
    }

    /// Writes the cell's values after the view's own.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeCell(to: coder)
    }

    /// Makes a cell 320 by 44 points with an empty content view filling it.
    @objc(initWithStyle:reuseIdentifier:) init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(frame: CGRect(x: 0, y: 0, width: 320, height: TableMetrics.rowHeight))
        cell.style = style
        cell.reuseIdentifier = reuseIdentifier
        setUpCell()
    }

    /// Makes a default cell with no reuse identifier, 320 by 44 points whatever the frame.
    /// QUIRK: the frame is not used, since a table places its cells; observed on Mac Catalyst 27.0, pinned by
    /// runMadeViewTests.
    @objc(initWithFrame:) override convenience init(frame: CGRect) {
        self.init(style: .default, reuseIdentifier: nil)
    }

    // MARK: Views

    /// The view the content goes in.
    @objc var contentView: UIView { cell.contentView }

    /// A view behind the content.
    @objc var backgroundView: UIView? {
        get { cell.backgroundView }
        set {
            cell.backgroundView?.removeFromSuperview()
            cell.backgroundView = newValue
            if newValue != nil { setBackground(nil) }
            setNeedsLayout()
        }
    }

    /// A view behind the content while selected or highlighted.
    @objc var selectedBackgroundView: UIView? {
        get { cell.selectedBackgroundView }
        set {
            cell.selectedBackgroundView?.removeFromSuperview()
            cell.selectedBackgroundView = newValue
            setNeedsLayout()
        }
    }

    /// The selected background while several rows can be selected; kept for the table to use.
    @objc var multipleSelectionBackgroundView: UIView? {
        get { cell.multipleSelectionBackgroundView }
        set { cell.multipleSelectionBackgroundView = newValue }
    }

    /// The identifier the cell is reused under.
    @objc var reuseIdentifier: String? { cell.reuseIdentifier }

    /// Takes away the selection and highlight before the cell is handed out again.
    @objc func prepareForReuse() {
        // Observed on Mac Catalyst 27.0: a selected, highlighted cell is neither after prepareForReuse
        // (checked by runTableViewCellTests).
        if cell.selected { setSelected(false, animated: false) }
        if cell.highlighted { setHighlighted(false, animated: false) }
    }

    // MARK: Selection

    /// How the cell looks when selected.
    @objc var selectionStyle: UITableViewCell.SelectionStyle {
        get { cell.selectionStyle }
        set {
            cell.selectionStyle = newValue
            setNeedsLayout()
        }
    }

    /// Whether the cell is selected; setting it goes through `setSelected:animated:`.

    @objc(selected) var isSelected: Bool {
        @objc(isSelected) get { cell.selected }
        set { setSelected(newValue, animated: false) }
    }

    /// Whether the cell is highlighted; setting it goes through `setHighlighted:animated:`.

    @objc(highlighted) var isHighlighted: Bool {
        @objc(isHighlighted) get { cell.highlighted }
        set { setHighlighted(newValue, animated: false) }
    }

    /// Selects or deselects the cell, showing the selected background unless the style is none.
    @objc(setSelected:animated:) func setSelected(_ selected: Bool, animated: Bool) {
        cell.selected = selected
        setNeedsUpdate()
        updateSeparatorVisibility()
    }

    /// Highlights the cell or takes the highlight away.
    @objc(setHighlighted:animated:) func setHighlighted(_ highlighted: Bool, animated: Bool) {
        cell.highlighted = highlighted
        setNeedsUpdate()
    }

    // MARK: Editing

    /// The control the cell shows while editing, which its table sets.
    @objc var editingStyle: UITableViewCell.EditingStyle { cell.editingStyle }

    /// Whether a reorder control shows while editing, in a table whose data source moves the row; NO by default.
    @objc var showsReorderControl: Bool {
        get { cell.showsReorderControl }
        set {
            cell.showsReorderControl = newValue
            setNeedsLayout()
        }
    }

    /// Whether the content moves in while editing with no editing control; NO by default, as observed on Mac
    /// Catalyst 27.0, until a table sets it as its delegate says.
    @objc var shouldIndentWhileEditing: Bool {
        get { cell.shouldIndentWhileEditing }
        set {
            cell.shouldIndentWhileEditing = newValue
            setNeedsLayout()
        }
    }

    /// Whether the cell is editing; setting it goes through `setEditing:animated:`.

    @objc(editing) var isEditing: Bool {
        @objc(isEditing) get { cell.editing }
        set { setEditing(newValue, animated: false) }
    }

    /// Enters or leaves editing, telling the cell before and after its state changes.
    @objc(setEditing:animated:) func setEditing(_ editing: Bool, animated: Bool) {
        guard editing != cell.editing else { return }
        var state: UITableViewCell.StateMask = []
        if editing { state.insert(.showingEditControl) }
        willTransition(to: state)
        cell.editing = editing
        setNeedsUpdate()
        didTransition(to: state)
    }

    /// Whether the row's trailing actions are uncovered.
    @objc var showingDeleteConfirmation: Bool { cell.swipe?.isTrailing == true }

    /// Does nothing itself; subclasses override it to hear the cell is about to change state.
    @objc(willTransitionToState:) func willTransition(to state: UITableViewCell.StateMask) {}

    /// Does nothing itself; subclasses override it to hear the cell changed state.
    @objc(didTransitionToState:) func didTransition(to state: UITableViewCell.StateMask) {}

    // MARK: Accessories

    /// The standard accessory, drawn at the trailing edge past the content view.
    @objc var accessoryType: UITableViewCell.AccessoryType {
        get { cell.accessoryType }
        set {
            cell.accessoryType = newValue
            setNeedsLayout()
        }
    }

    /// A view shown at the trailing edge in place of the standard accessory.
    @objc var accessoryView: UIView? {
        get { cell.accessoryView }
        set {
            cell.accessoryView?.removeFromSuperview()
            cell.accessoryView = newValue
            setNeedsLayout()
        }
    }

    /// The standard accessory while editing.
    @objc var editingAccessoryType: UITableViewCell.AccessoryType {
        get { cell.editingAccessoryType }
        set {
            cell.editingAccessoryType = newValue
            setNeedsLayout()
        }
    }

    /// The accessory view while editing.
    @objc var editingAccessoryView: UIView? {
        get { cell.editingAccessoryView }
        set {
            cell.editingAccessoryView?.removeFromSuperview()
            cell.editingAccessoryView = newValue
            setNeedsLayout()
        }
    }

    /// Steps the built-in labels are moved in by.
    @objc var indentationLevel: Int {
        get { cell.indentationLevel }
        set {
            cell.indentationLevel = newValue
            setNeedsLayout()
        }
    }

    /// The width of one step of indentation; 10 points by default.
    @objc var indentationWidth: CGFloat {
        get { cell.indentationWidth }
        set {
            cell.indentationWidth = newValue
            setNeedsLayout()
        }
    }

    /// Where the separator below the cell starts and ends: the left and right
    /// of the inset that was set, each past the cell's layout margin on its side,
    /// or in a table from the cell's edges, the table's inset standing in for one
    /// that was not set.
    ///
    /// QUIRK: the top and bottom read as zero, and the margins are added when
    /// the inset is read, so it follows later changes to them; observed on Mac
    /// Catalyst 27.0, pinned by runTableViewCellTests.
    @objc var separatorInset: UIEdgeInsets {
        get {
            let insets = separatorEnds
            return UIEdgeInsets(top: 0, left: insets.left, bottom: 0, right: insets.right)
        }
        set {
            cell.separatorInset = newValue
            cell.separatorInsetIsSet = true
            setNeedsLayout()
        }
    }

    /// How the cell looks when focused.
    @objc var focusStyle: UITableViewCell.FocusStyle {
        get { cell.focusStyle }
        set { cell.focusStyle = newValue }
    }

    /// Does nothing itself; subclasses override it to follow a drag.
    @objc(dragStateDidChange:) func dragStateDidChange(_ dragState: UITableViewCell.DragState) {}

    /// Whether the cell takes touches while dragged; NO by default.
    @objc var userInteractionEnabledWhileDragging: Bool {
        get { cell.userInteractionEnabledWhileDragging }
        set { cell.userInteractionEnabledWhileDragging = newValue }
    }

    // MARK: Layout

    /// Puts the backgrounds behind the content view, which fills the cell less the accessory.
    @objc open override func layoutSubviews() {
        super.layoutSubviews()
        updateConfigurationIfWaiting()
        layOutParts()
        layOutLabels()
        var below: UIView = cell.contentView
        let showsSelected = (cell.selected || cell.highlighted) && cell.selectionStyle != .none
        if let selected = cell.selectedBackgroundView {
            if showsSelected {
                selected.frame = restingBounds
                insertSubview(selected, belowSubview: below)
                below = selected
            } else if selected.superview === self {
                selected.removeFromSuperview()
            }
        }
        if let background = cell.backgroundView {
            background.frame = restingBounds
            insertSubview(background, belowSubview: below)
        }
        layOutBackground()
        layOutSeparators()
    }

    /// The size the cell needs at a width: as tall as its content configuration, its constraints or its labels
    /// ask for, beside its accessory.
    @objc(sizeThatFits:) open override func sizeThatFits(_ size: CGSize) -> CGSize {
        CGSize(width: size.width, height: fittingContentHeight(width: size.width))
    }

    /// The cell's fitting size with its separator; one that keeps the target's width goes through `sizeThatFits`.
    @objc(systemLayoutSizeFittingSize:withHorizontalFittingPriority:verticalFittingPriority:)
    open override func systemLayoutSizeFitting(_ targetSize: CGSize, withHorizontalFittingPriority horizontalFittingPriority: UILayoutPriority,
                                               verticalFittingPriority: UILayoutPriority) -> CGSize {
        guard horizontalFittingPriority == .required, targetSize.width > 0 else {
            guard contentView.hasConstrainedContent, !showsContentConfiguration else {
                return super.systemLayoutSizeFitting(targetSize, withHorizontalFittingPriority: horizontalFittingPriority,
                                                     verticalFittingPriority: verticalFittingPriority)
            }
            let content = contentView.systemLayoutSizeFitting(targetSize, withHorizontalFittingPriority: horizontalFittingPriority,
                                                              verticalFittingPriority: verticalFittingPriority)
            return CGSize(width: content.width, height: content.height + separatorRoom)
        }
        let fitted = sizeThatFits(targetSize)
        return CGSize(width: fitted.width, height: fitted.height + separatorRoom)
    }
}

extension UITableViewCell {
    @nonobjc fileprivate func setUpCell() {
        let content = UIView(frame: bounds)
        // QUIRK: a cell and its content keep to the margins of the list on the left and the right; observed on Mac
        // Catalyst 27.0, pinned by runControlDefaultTests.
        layoutRecord.preservedMarginEdges = [.left, .right]
        content.layoutRecord.preservedMarginEdges = [.left, .right]
        cell.contentView = content
        addSubview(content)
        setUpLabels()
    }
}

extension UITableViewCell {
    /// Takes away the background view, for a background configuration that takes its place.
    @nonobjc func _dropBackgroundView() {
        cell.backgroundView?.removeFromSuperview()
        cell.backgroundView = nil
    }
}

/// The state of a table cell.
final class CellRecord {
    var style = UITableViewCell.CellStyle.default
    var reuseIdentifier: String?
    var contentView: UIView!
    var backgroundView: UIView?
    let configuration = ConfigurationRecord()
    var selectedBackgroundView: UIView?
    var multipleSelectionBackgroundView: UIView?
    var selectionStyle = UITableViewCell.SelectionStyle.default
    var selected = false
    var highlighted = false
    var editing = false
    var editingStyle = UITableViewCell.EditingStyle.none
    var showsReorderControl = false
    var shouldIndentWhileEditing = false
    var accessoryType = UITableViewCell.AccessoryType.none
    var accessoryView: UIView?
    var editingAccessoryType = UITableViewCell.AccessoryType.none
    var editingAccessoryView: UIView?
    var indentationLevel = 0
    var indentationWidth: CGFloat = 10
    var separatorInset = UIEdgeInsets.zero
    var separatorInsetIsSet = false
    var focusStyle = UITableViewCell.FocusStyle.default
    var userInteractionEnabledWhileDragging = false
    /// Where the cell is in a drag, as `UITableViewCellDragState` numbers it, and whether it took touches before it.
    var dragState = 0
    var touchesHeldByDrag: Bool?
    var textLabel: UILabel?
    var detailTextLabel: UILabel?
    var imageView: UIImageView?
    /// The cell's place in a table, once one has shown it.
    var placement: TableCellPlacement?
    /// Whether the cell leaves room for a separator; one of a table without them does not.
    var hasSeparator = true
    /// Whether the row can be moved, as the table was told.
    var movable = false
    /// The views the cell draws its accessory and editing controls with.
    var mark: UIImageView?
    var detailButton: CellControl?
    var editControl: CellControl?
    var reorderControl: CellControl?
    /// The line between the accessory and the reorder control.
    var reorderLine: UIView?
    var reorderHandler: TableReorderHandler?
    /// The open row the cell is; the table's swipe controller keeps it, and it keeps the cell.
    weak var swipe: SwipedRow?
}
