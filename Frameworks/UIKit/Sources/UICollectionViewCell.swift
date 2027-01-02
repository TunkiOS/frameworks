import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension UICollectionReusableView {
    @nonobjc final let reusable = ReusableRecord()

    /// Reads the reuse identifier from an archive, on top of the view's own values.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        reusable.reuseIdentifier = coder.decoded("UIReuseIdentifier", as: String.self)
    }

    /// Writes the reuse identifier, when there is one, after the view's own values.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encodeIfPresent(reuseIdentifier, forKey: "UIReuseIdentifier")
    }

    /// Makes a view at a frame, with no reuse identifier.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
    }

    /// The identifier the view is reused under; set by the collection view that made it.
    @objc var reuseIdentifier: String? { reusable.reuseIdentifier }

    /// Does nothing here; subclasses reset their content and call super.
    @objc func prepareForReuse() {}

    /// Takes on the frame, opacity, depth and hidden state of layout attributes.
    @objc(applyLayoutAttributes:) func apply(_ layoutAttributes: UICollectionViewLayoutAttributes) {
        bounds = CGRect(origin: bounds.origin, size: layoutAttributes.size)
        center = layoutAttributes.center
        alpha = layoutAttributes.alpha
        isHidden = layoutAttributes.isHidden
        layer.zPosition = CGFloat(layoutAttributes.zIndex)
    }

    /// Does nothing; subclasses hear of a coming change of layout here.
    @objc(willTransitionFromLayout:toLayout:) func willTransition(from oldLayout: UICollectionViewLayout, to newLayout: UICollectionViewLayout) {}

    /// Does nothing; subclasses hear of a change of layout here.
    @objc(didTransitionFromLayout:toLayout:) func didTransition(from oldLayout: UICollectionViewLayout, to newLayout: UICollectionViewLayout) {}

    /// The attributes given, with the size the view's constraints or content configuration ask for along the ways the
    /// layout estimated.
    @objc(preferredLayoutAttributesFittingAttributes:)
    func preferredLayoutAttributesFitting(_ layoutAttributes: UICollectionViewLayoutAttributes) -> UICollectionViewLayoutAttributes {
        fittedAttributes(layoutAttributes)
    }
}

/// What a collection view knows of a view it reuses.
final class ReusableRecord {
    var reuseIdentifier: String?
    var elementKind: String?
}

@objc @implementation
extension UICollectionViewCell {
    @nonobjc final let collectionCell = CollectionCellRecord()

    /// Reads a cell from an archive: the archived content view (a new one when there is none) and the
    /// background views, on top of the reusable view's values.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        if let content = coder.decoded("UIContentView", as: UIView.self) {
            // The archived subviews put the content view in place.
            collectionCell.contentView = content
        } else {
            collectionCell.contentView.frame = bounds
            addSubview(collectionCell.contentView)
        }
        decodeCollectionCell(from: coder)
    }

    /// Writes the content and background views after the reusable view's values.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeCollectionCell(to: coder)
    }

    /// Makes a cell at a frame, with an empty content view filling it.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        collectionCell.contentView.frame = CGRect(origin: .zero, size: frame.size)
        addSubview(collectionCell.contentView)
        guard self is UICollectionViewListCell else { return }
        // QUIRK: a list cell and its content keep to the margins of the list on the left and the right, another cell to
        // none; observed on Mac Catalyst 27.0, pinned by runControlDefaultTests.
        layoutRecord.preservedMarginEdges = [.left, .right]
        collectionCell.contentView.layoutRecord.preservedMarginEdges = [.left, .right]
    }

    /// The view the content goes in; it fills the cell.
    @objc var contentView: UIView { collectionCell.contentView }

    /// Whether the cell is selected; the selected background shows while it is.
    @objc(selected) var isSelected: Bool {
        @objc(isSelected) get { collectionCell.selected }
        set {
            collectionCell.selected = newValue
            setNeedsUpdate()
        }
    }

    /// Whether the cell is highlighted; the selected background shows while it is.
    @objc(highlighted) var isHighlighted: Bool {
        @objc(isHighlighted) get { collectionCell.highlighted }
        set {
            collectionCell.highlighted = newValue
            setNeedsUpdate()
        }
    }

    /// Does nothing; subclasses follow a drag here.
    @objc(dragStateDidChange:) func dragStateDidChange(_ dragState: UICollectionViewCell.DragState) {}

    /// A view behind the content, the size of the cell.
    @objc var backgroundView: UIView? {
        get { collectionCell.backgroundView }
        set {
            collectionCell.backgroundView?.removeFromSuperview()
            collectionCell.backgroundView = newValue
            // Observed on Mac Catalyst 27.0: a background view and a background configuration take each
            // other's place (checked by runCellConfigurationTests).
            if newValue != nil { setBackground(nil) }
            setNeedsLayout()
        }
    }

    /// A view behind the content while the cell is selected or highlighted.
    @objc var selectedBackgroundView: UIView? {
        get { collectionCell.selectedBackgroundView }
        set {
            collectionCell.selectedBackgroundView?.removeFromSuperview()
            collectionCell.selectedBackgroundView = newValue
            setNeedsLayout()
        }
    }

    /// Takes away the selection and highlight before the cell is handed out again.
    @objc open override func prepareForReuse() {
        super.prepareForReuse()
        collectionCell.selected = false
        collectionCell.highlighted = false
        setNeedsUpdate()
    }

    /// The size the content asks for, at the target's width when the horizontal priority is required.
    @objc(systemLayoutSizeFittingSize:withHorizontalFittingPriority:verticalFittingPriority:)
    open override func systemLayoutSizeFitting(_ targetSize: CGSize, withHorizontalFittingPriority horizontalFittingPriority: UILayoutPriority,
                                               verticalFittingPriority: UILayoutPriority) -> CGSize {
        if hasConstrainedContent {
            // Constraints of the cell itself, which may hold its content view too.
            return super.systemLayoutSizeFitting(targetSize, withHorizontalFittingPriority: horizontalFittingPriority,
                                                 verticalFittingPriority: verticalFittingPriority)
        }
        return fittingCellSize(targetSize, fitsWidth: horizontalFittingPriority.rawValue < UILayoutPriority.required.rawValue,
                               fitsHeight: verticalFittingPriority.rawValue < UILayoutPriority.required.rawValue)
    }

    /// Fills the cell with the content view, and the background views behind it.
    @objc open override func layoutSubviews() {
        super.layoutSubviews()
        updateConfigurationIfWaiting()
        let state = collectionCell
        let whole = CGRect(origin: .zero, size: bounds.size)
        state.contentView.frame = whole
        var below = 0
        if let background = state.backgroundView {
            background.frame = whole
            insertSubview(background, at: below)
            below += 1
        }
        if let selected = state.selectedBackgroundView {
            if state.selected || state.highlighted {
                selected.frame = whole
                insertSubview(selected, at: below)
            } else {
                selected.removeFromSuperview()
            }
        }
        layOutBackground()
        layOutSectionCorners(state.place.corners)
    }
}

extension UICollectionViewCell {
    /// The cell was put in another place of a list; list cells take their indentation from it.
    @objc func _compatPlaced() {}

    /// Takes the margins of the list's rows, unless the program gave the cell some.
    @nonobjc func followListMargins() {
        let sides = collectionCell.place.margins, own = ownMargins, given = collectionCell.givenMargins
        guard collectionCell.place.appearance != nil, given.map({ insetsEqual($0, own) }) ?? !layoutRecord.marginsAreSet else { return }
        let margins = UIEdgeInsets(top: own.top, left: sides.left, bottom: own.bottom, right: sides.right)
        layoutMargins = margins
        collectionCell.givenMargins = margins
    }

    /// Whether a tap on the cell does something other than select it.
    @objc func _compatTakesTap() -> Bool { false }

    /// Takes away the background view, for a background configuration that takes its place.
    @nonobjc func _dropBackgroundView() {
        collectionCell.backgroundView?.removeFromSuperview()
        collectionCell.backgroundView = nil
    }
}

/// A distance at each side of a row.
struct ListSides: Equatable {
    var left: CGFloat = 0
    var right: CGFloat = 0
}

/// What a cell is in a list.
struct ListPlace: Equatable {
    enum Part { case row, header, footer }
    var part = Part.row
    /// The list's appearance; nil outside a list.
    var appearance: __UICollectionLayoutListAppearance?
    /// The corners a row of an inset grouped section rounds.
    var corners: SectionCorners?
    /// The margins the list gives its cells at the sides, and how far the safe area reaches into them there.
    var margins = ListSides()
    var safe = ListSides()

    var isInSidebar: Bool { appearance == .sidebar || appearance == .sidebarPlain }
}

/// The state of a collection view cell.
final class CollectionCellRecord {
    var contentView = UIView(frame: .zero)
    let configuration = ConfigurationRecord()
    var selected = false
    var highlighted = false
    var backgroundView: UIView?
    var selectedBackgroundView: UIView?
    /// Whether the collection view showing the cell is editing.
    var editing = false
    /// Where the cell is in a drag, as `UICollectionViewCellDragState` numbers it.
    var dragState = 0
    /// What the cell is in a list, and how deep its item is in an outline.
    var place = ListPlace()
    var level = 0
    /// The margins a list gave the cell.
    var givenMargins: UIEdgeInsets?
    /// Where the line under a list row starts: with the text, or 0 for a row without a content configuration.
    var separatorStart: CGFloat?
}
