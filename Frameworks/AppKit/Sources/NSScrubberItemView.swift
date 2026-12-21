#if os(macOS)
import Foundation

@objc @implementation
extension NSScrubberArrangedView {
    private var isItemSelected = false
    private var isItemHighlighted = false

    /// Makes a view with the frame given.
    @objc(initWithFrame:) override init(frame frameRect: NSRect) { super.init(frame: frameRect) }
    /// Makes a view with an empty frame.
    @objc override init() { super.init() }
    /// Makes a view from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// Takes nothing from the layout's attributes; subclasses do.
    @objc(applyLayoutAttributes:) func apply(_ layoutAttributes: NSScrubberLayoutAttributes) {}

    /// Whether the item is selected; redraws when it changes.
    @objc(selected) var isSelected: Bool {
        @objc(isSelected) get { isItemSelected }
        @objc(setSelected:) set {
            guard newValue != isItemSelected else { return }
            isItemSelected = newValue
            needsDisplay = true
        }
    }

    /// Whether the item is highlighted; redraws when it changes.
    @objc(highlighted) var isHighlighted: Bool {
        @objc(isHighlighted) get { isItemHighlighted }
        @objc(setHighlighted:) set {
            guard newValue != isItemHighlighted else { return }
            isItemHighlighted = newValue
            needsDisplay = true
        }
    }
}

#endif
