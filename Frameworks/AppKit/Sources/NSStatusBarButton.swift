#if os(macOS)
import Foundation

@objc @implementation
extension NSStatusBarButton {
    private var buttonAppearsDisabled = false
    /// The item the button shows, which is sized again when the button's content changes.
    @nonobjc final weak var statusItem: NSStatusItem?

    /// Whether the button looks disabled; no at first.
    @objc var appearsDisabled: Bool {
        get { buttonAppearsDisabled }
        set {
            buttonAppearsDisabled = newValue
            needsDisplay = true
        }
    }

    /// The title; a variable-length item takes the new width.
    @objc public override var title: String {
        get { super.title }
        set {
            super.title = newValue
            statusItem?.layOut()
        }
    }

    /// The image; a variable-length item takes the new width.
    @objc public override var image: NSImage? {
        get { super.image }
        set {
            super.image = newValue
            statusItem?.layOut()
        }
    }

}
#endif
