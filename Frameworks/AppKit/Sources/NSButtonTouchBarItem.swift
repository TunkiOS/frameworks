#if os(macOS)
import Foundation

private final class ButtonTouchBarItemState {
    var title = ""
    var image: NSImage?
    var bezelColor: NSColor?
    weak var target: AnyObject?
    var action: Selector?
    var enabled = true
    var customizationLabel = ""
    var button: NSButton?
    var relay: TouchBarActionRelay?
}

@objc @implementation
extension NSButtonTouchBarItem {
    @nonobjc private var buttonItem = ButtonTouchBarItemState()

    /// The button shown, made the first time it is asked for; pressing it
    /// sends the item's action with the item as the sender.
    @objc public override var view: NSView? { shownButton }

    @nonobjc private final var shownButton: NSButton {
        if let button = buttonItem.button { return button }
        let relay = TouchBarActionRelay(item: self) { [weak self] in (self?.buttonItem.target, self?.buttonItem.action) }
        let button = NSButton.button(title: buttonItem.title, target: relay, action: #selector(TouchBarActionRelay.send(_:)))
        buttonItem.relay = relay
        buttonItem.button = button
        refreshButton()
        return button
    }

    /// Shows the item's title, image, colour and state on its button.
    @nonobjc private final func refreshButton() {
        guard let button = buttonItem.button else { return }
        button.title = buttonItem.title
        button.image = buttonItem.image
        button.bezelColor = buttonItem.bezelColor
        button.isEnabled = buttonItem.enabled
        if buttonItem.image != nil {
            button.imagePosition = buttonItem.title.isEmpty ? .imageOnly : .imageLeading
        } else {
            button.imagePosition = .noImage
        }
    }

    /// The title; empty unless set.
    @objc var title: String {
        get { buttonItem.title }
        set {
            buttonItem.title = newValue
            refreshButton()
        }
    }

    /// The image; none unless set.
    @objc var image: NSImage? {
        get { buttonItem.image }
        set {
            buttonItem.image = newValue
            refreshButton()
        }
    }

    /// The bezel's colour; the standard one unless set.
    @objc var bezelColor: NSColor? {
        get { buttonItem.bezelColor }
        set {
            buttonItem.bezelColor = newValue?.copy() as? NSColor
            refreshButton()
        }
    }

    /// The object the action goes to; held weakly.
    @objc weak var target: AnyObject? {
        get { buttonItem.target }
        set { buttonItem.target = newValue }
    }

    /// The message sent when the button is pressed.
    @objc var action: Selector? {
        get { buttonItem.action }
        set { buttonItem.action = newValue }
    }

    /// Whether the button can be pressed; yes unless set.
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { buttonItem.enabled }
        @objc(setEnabled:) set {
            buttonItem.enabled = newValue
            refreshButton()
        }
    }

    /// The palette name; nil sets it back to empty.
    @objc public override var customizationLabel: String {
        get { buttonItem.customizationLabel }
        set { buttonItem.customizationLabel = newValue }
    }
}
#endif
