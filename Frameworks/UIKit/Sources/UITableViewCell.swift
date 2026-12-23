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

    /// Makes a default cell with no reuse identifier, at a frame.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        setUpCell()
    }

    /// Makes a default cell with no reuse identifier, 320 by 44 points.
    @objc override init() {
        super.init(frame: CGRect(x: 0, y: 0, width: 320, height: TableMetrics.rowHeight))
        setUpCell()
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
    /// The getter of `selected`, under the name the header gives it.
    @objc(isSelected) final func selectedGetter() -> Bool { cell.selected }

    @objc(selected) var isSelected: Bool {
        get { cell.selected }
        set { setSelected(newValue, animated: false) }
    }

    /// Whether the cell is highlighted; setting it goes through `setHighlighted:animated:`.
    /// The getter of `highlighted`, under the name the header gives it.
    @objc(isHighlighted) final func highlightedGetter() -> Bool { cell.highlighted }

    @objc(highlighted) var isHighlighted: Bool {
        get { cell.highlighted }
        set { setHighlighted(newValue, animated: false) }
    }

    /// Selects or deselects the cell, showing the selected background unless the style is none.
    @objc(setSelected:animated:) func setSelected(_ selected: Bool, animated: Bool) {
        cell.selected = selected
        setNeedsUpdate()
    }

    /// Highlights the cell or takes the highlight away.
    @objc(setHighlighted:animated:) func setHighlighted(_ highlighted: Bool, animated: Bool) {
        cell.highlighted = highlighted
        setNeedsUpdate()
    }

    // MARK: Editing

    /// The control the cell shows while editing, which its table sets.
    @objc var editingStyle: UITableViewCell.EditingStyle { cell.editingStyle }

    /// Whether a reorder control shows while editing; NO by default.
    @objc var showsReorderControl: Bool {
        get { cell.showsReorderControl }
        set { cell.showsReorderControl = newValue }
    }

    /// Whether the content moves in while editing; NO by default, as observed on Mac Catalyst 27.0.
    @objc var shouldIndentWhileEditing: Bool {
        get { cell.shouldIndentWhileEditing }
        set { cell.shouldIndentWhileEditing = newValue }
    }

    /// Whether the cell is editing; setting it goes through `setEditing:animated:`.
    /// The getter of `editing`, under the name the header gives it.
    @objc(isEditing) final func editingGetter() -> Bool { cell.editing }

    @objc(editing) var isEditing: Bool {
        get { cell.editing }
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

    /// Whether the delete confirmation shows; never, as swiping to delete does not show one here.
    @objc var showingDeleteConfirmation: Bool { false }

    /// Does nothing itself; subclasses override it to hear the cell is about to change state.
    @objc(willTransitionToState:) func willTransition(to state: UITableViewCell.StateMask) {}

    /// Does nothing itself; subclasses override it to hear the cell changed state.
    @objc(didTransitionToState:) func didTransition(to state: UITableViewCell.StateMask) {}

    // MARK: Accessories

    /// The standard accessory; it narrows the content view.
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

    /// Steps of indentation; kept for the content to use.
    @objc var indentationLevel: Int {
        get { cell.indentationLevel }
        set { cell.indentationLevel = newValue }
    }

    /// The width of one step of indentation; 10 points by default.
    @objc var indentationWidth: CGFloat {
        get { cell.indentationWidth }
        set { cell.indentationWidth = newValue }
    }

    /// Where the separator below the cell starts and ends: the left and right
    /// of the inset that was set, each past the cell's layout margin on its side.
    ///
    /// QUIRK: the top and bottom read as zero, and the margins are added when
    /// the inset is read, so it follows later changes to them; observed on Mac
    /// Catalyst 27.0, pinned by runTableViewCellTests.
    @objc var separatorInset: UIEdgeInsets {
        get {
            let margins = layoutMargins
            return UIEdgeInsets(top: 0, left: cell.separatorInset.left + margins.left, bottom: 0, right: cell.separatorInset.right + margins.right)
        }
        set { cell.separatorInset = newValue }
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
        let accessory = cell.editing ? cell.editingAccessoryView : cell.accessoryView
        let type = cell.editing ? cell.editingAccessoryType : cell.accessoryType
        let frames = CellLayout.frames(in: bounds, accessoryType: type.rawValue, accessoryViewSize: accessory?.frame.size)
        cell.contentView.frame = frames.content
        layOutLabels()
        for view in [cell.accessoryView, cell.editingAccessoryView] where view !== accessory {
            if view?.superview === self { view?.removeFromSuperview() }
        }
        if let accessory, let frame = frames.accessory {
            accessory.frame = frame
            if accessory.superview !== self { addSubview(accessory) }
        }
        var below: UIView = cell.contentView
        let showsSelected = (cell.selected || cell.highlighted) && cell.selectionStyle != .none
        if let selected = cell.selectedBackgroundView {
            if showsSelected {
                selected.frame = bounds
                insertSubview(selected, belowSubview: below)
                below = selected
            } else if selected.superview === self {
                selected.removeFromSuperview()
            }
        }
        if let background = cell.backgroundView {
            background.frame = bounds
            insertSubview(background, belowSubview: below)
        }
        layOutBackground()
    }
}

extension UITableViewCell {
    @nonobjc fileprivate func setUpCell() {
        let content = UIView(frame: bounds)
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
    var focusStyle = UITableViewCell.FocusStyle.default
    var userInteractionEnabledWhileDragging = false
    var textLabel: UILabel?
    var detailTextLabel: UILabel?
    var imageView: UIImageView?
}
