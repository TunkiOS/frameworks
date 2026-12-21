#if os(macOS)
import Foundation

@objc @implementation
extension NSWindowTab {
    /// The window the tab shows, which owns it.
    @nonobjc final weak var owningWindow: NSWindow?
    private var customTitle: String?
    private var customToolTip: String?
    private var styledTitle: NSAttributedString?
    private var accessory: NSView?

    /// The custom title, or the window's.
    @objc var title: String! {
        get { customTitle ?? owningWindow?.title ?? "" }
        set { customTitle = newValue.map { String($0) } }
    }

    @objc var attributedTitle: NSAttributedString? {
        get { styledTitle }
        set { styledTitle = newValue?.copy() as? NSAttributedString }
    }

    /// The custom help tag, or the tab's title.
    @objc var toolTip: String! {
        get { customToolTip ?? title }
        set { customToolTip = newValue.map { String($0) } }
    }

    @objc var accessoryView: NSView? {
        get { accessory }
        set { accessory = newValue }
    }
}
#endif
