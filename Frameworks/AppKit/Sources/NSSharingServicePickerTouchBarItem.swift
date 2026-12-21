#if os(macOS)
import Foundation

/// Opens the sharing picker for an item when its button is pressed.
private final class SharingButtonRelay: NSObject {
    weak var item: NSSharingServicePickerTouchBarItem?

    init(item: NSSharingServicePickerTouchBarItem) { self.item = item }

    /// Asks the delegate for the items and offers the services that can
    /// share them, below the button.
    @objc func pressed(_ sender: NSButton) {
        guard let item, let delegate = item.delegate else { return }
        let picker = NSSharingServicePicker(items: delegate.items(for: item))
        picker.delegate = delegate
        picker.show(relativeTo: sender.bounds, of: sender, preferredEdge: .minY)
    }
}

private final class SharingServicePickerTouchBarItemState {
    weak var delegate: NSSharingServicePickerTouchBarItemDelegate?
    var enabled = true
    var buttonTitle = ""
    var buttonImage: NSImage? = NSImage.imageNamed(NSImage.Name("NSTouchBarShareTemplate"))
    var button: NSButton?
    var relay: SharingButtonRelay?
}

@objc @implementation
extension NSSharingServicePickerTouchBarItem {
    @nonobjc private var sharing = SharingServicePickerTouchBarItemState()

    /// The Share button, made the first time it is asked for.
    @objc public override var view: NSView? {
        if let button = sharing.button { return button }
        let relay = SharingButtonRelay(item: self)
        let button = NSButton(frame: .zero)
        button.target = relay
        button.action = #selector(SharingButtonRelay.pressed(_:))
        sharing.relay = relay
        sharing.button = button
        refreshButton()
        return button
    }

    /// Shows the title, image and state on the button.
    @nonobjc private final func refreshButton() {
        guard let button = sharing.button else { return }
        button.title = sharing.buttonTitle
        button.image = sharing.buttonImage
        button.imagePosition = sharing.buttonImage == nil ? .noImage : (sharing.buttonTitle.isEmpty ? .imageOnly : .imageLeading)
        button.isEnabled = sharing.enabled
    }

    /// "Share".
    /// QUIRK: the system's item gave this name on macOS 27.0.1; pinned by
    /// TouchBarItemTests.
    @objc public override var customizationLabel: String { "Share" }

    /// The object asked for the items; held weakly.
    @objc weak var delegate: NSSharingServicePickerTouchBarItemDelegate? {
        get { sharing.delegate }
        set { sharing.delegate = newValue }
    }

    /// Whether the button can be pressed; yes unless set.
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { sharing.enabled }
        @objc(setEnabled:) set {
            sharing.enabled = newValue
            refreshButton()
        }
    }

    /// The button's words; empty unless set.
    @objc var buttonTitle: String {
        get { sharing.buttonTitle }
        set {
            sharing.buttonTitle = newValue
            refreshButton()
        }
    }

    /// The button's image; the standard share image unless set.
    @objc var buttonImage: NSImage? {
        get { sharing.buttonImage }
        set {
            sharing.buttonImage = newValue
            refreshButton()
        }
    }
}
#endif
