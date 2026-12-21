#if os(macOS)
import Foundation

// A cell with a target and an action. Its tag starts at 0, not -1.
@objc @implementation
extension NSActionCell {
    /// Makes an action cell that shows nothing.
    /// QUIRK: an action cell's tag is 0, while a plain cell's is -1; observed on macOS 27.0.1, pinned by ControlTests.
    @objc override init() {
        super.init()
        tag = 0
    }

    /// Makes a text cell.
    @objc(initTextCell:) override init(textCell string: String) {
        super.init(textCell: string)
        tag = 0
    }

    /// Makes an image cell.
    @objc(initImageCell:) override init(imageCell image: NSImage?) {
        super.init(imageCell: image)
        tag = 0
    }

    /// Makes an action cell from an archive.
    @objc(initWithCoder:) public required init(coder: NSCoder) { super.init(coder: coder) }

    /// The object the action goes to; not retained.
    @objc public override weak var target: AnyObject? {
        get { super.target }
        set { super.target = newValue; (controlView as? NSControl)?.updateCell(self) }
    }
    /// The message sent to the target.
    @objc public override var action: Selector? {
        get { super.action }
        set { super.action = newValue }
    }
    /// A number that identifies the cell.
    @objc public override var tag: Int {
        get { super.tag }
        set { super.tag = newValue }
    }
}
#endif
