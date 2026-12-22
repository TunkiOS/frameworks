#if os(macOS)
import Foundation

// A swipe button of a table row. It keeps its style, title, color, image and
// handler; a copy shares the handler.

@objc @implementation
extension NSTableViewRowAction {
    private var actionStyle = NSTableViewRowAction.Style.regular
    private var actionTitle = ""
    private var actionColor: NSColor?
    private var actionImage: NSImage?
    private var actionHandler: ((NSTableViewRowAction, Int) -> Void)?

    /// The style.
    @objc var style: NSTableViewRowAction.Style { actionStyle }
    /// The title.
    @objc var title: String {
        get { actionTitle }
        set { actionTitle = newValue }
    }
    /// The color set, or the style's: red when destructive, blue otherwise.
    /// QUIRK: setting nil goes back to the style's color; observed on macOS 27.0.1 through NSTableViewRowAction.backgroundColor, pinned by ListControlTests.
    @objc var backgroundColor: NSColor! {
        get { actionColor ?? (actionStyle == .destructive ? .systemRed : .systemBlue) }
        set { actionColor = newValue?.copy() as? NSColor }
    }
    /// The image.
    @objc var image: NSImage? {
        get { actionImage }
        set { actionImage = newValue }
    }

    /// A new action with the same style, title, color, image and handler.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = (Swift.type(of: self) as NSObject.Type).init() as! NSTableViewRowAction
        copy._compatSet(style: actionStyle, title: actionTitle, handler: actionHandler)
        copy.actionColor = actionColor
        copy.actionImage = actionImage
        return copy
    }
}

@objc(NSTableViewRowActionSetup) @implementation
extension NSTableViewRowAction {
    /// Sets the style, title and handler of a new action.
    @objc(_compatSetStyle:title:handler:) func _compatSet(style: NSTableViewRowAction.Style, title: String, handler: ((NSTableViewRowAction, Int) -> Void)?) {
        actionStyle = style
        actionTitle = title
        actionHandler = handler
    }
}
#endif
