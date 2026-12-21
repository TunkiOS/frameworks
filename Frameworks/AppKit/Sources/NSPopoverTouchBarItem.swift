#if os(macOS)
import AppKitPrivate
import Foundation

private final class PopoverTouchBarItemState {
    var popoverTouchBar = NSTouchBar()
    var customizationLabel = ""
    var collapsedRepresentation: NSView?
    var collapsedRepresentationImage: NSImage?
    var collapsedRepresentationLabel = ""
    var pressAndHoldTouchBar: NSTouchBar?
    var showsCloseButton = true
    var shown: NSTouchBar?
}

/// Opens a popover item's press-and-hold bar when its recognizer fires.
private final class PressAndHoldRelay: NSObject {
    weak var item: NSPopoverTouchBarItem?

    init(item: NSPopoverTouchBarItem) { self.item = item }

    /// Shows the press-and-hold bar, or the popover bar when there is none,
    /// once the press is recognized.
    @objc func pressed(_ recognizer: NSGestureRecognizer) {
        guard recognizer.state == .began, let item else { return }
        item._present(item.pressAndHoldTouchBar ?? item.popoverTouchBar)
    }
}

@objc @implementation
extension NSPopoverTouchBarItem {
    @nonobjc private var popover = PopoverTouchBarItemState()

    /// The bar shown when the item is pressed; an empty bar unless set.
    @objc var popoverTouchBar: NSTouchBar {
        get { popover.popoverTouchBar }
        set { popover.popoverTouchBar = newValue }
    }

    /// The palette name; nil sets it back to empty.
    @objc public override var customizationLabel: String {
        get { popover.customizationLabel }
        set { popover.customizationLabel = newValue }
    }

    /// The item's view: its collapsed representation.
    @objc public override var view: NSView? { collapsedRepresentation }

    /// The view shown while the bar is closed: unless set, a button made
    /// the first time it is asked for, showing the label and image and
    /// opening the bar when pressed.
    @objc var collapsedRepresentation: NSView {
        get {
            if let view = popover.collapsedRepresentation { return view }
            let button = NSButton.button(title: popover.collapsedRepresentationLabel, target: self,
                                         action: #selector(NSPopoverTouchBarItem.showPopover(_:)))
            popover.collapsedRepresentation = button
            refreshButton()
            return button
        }
        set { popover.collapsedRepresentation = newValue }
    }

    /// Shows the label and image on the standard button, when that is the
    /// collapsed view.
    @nonobjc private final func refreshButton() {
        guard let button = popover.collapsedRepresentation as? NSButton,
              button.target === self, button.action == #selector(NSPopoverTouchBarItem.showPopover(_:)) else { return }
        button.title = popover.collapsedRepresentationLabel
        button.image = popover.collapsedRepresentationImage
        if popover.collapsedRepresentationImage != nil {
            button.imagePosition = popover.collapsedRepresentationLabel.isEmpty ? .imageOnly : .imageLeading
        }
    }

    /// The image of the collapsed button; none unless set.
    @objc var collapsedRepresentationImage: NSImage? {
        get { popover.collapsedRepresentationImage }
        set {
            popover.collapsedRepresentationImage = newValue
            refreshButton()
        }
    }

    /// The words of the collapsed button; empty unless set.
    @objc var collapsedRepresentationLabel: String {
        get { popover.collapsedRepresentationLabel }
        set {
            popover.collapsedRepresentationLabel = newValue
            refreshButton()
        }
    }

    /// The bar shown while the item is pressed and held; none unless set.
    @objc var pressAndHoldTouchBar: NSTouchBar? {
        get { popover.pressAndHoldTouchBar }
        set { popover.pressAndHoldTouchBar = newValue }
    }

    /// Whether the bar shown has a close button; yes unless set.
    @objc var showsCloseButton: Bool {
        get { popover.showsCloseButton }
        set { popover.showsCloseButton = newValue }
    }

    /// Opens the popover bar on the Touch Bar, when the machine has one.
    @objc(showPopover:) func showPopover(_ sender: Any?) {
        _present(popover.popoverTouchBar)
    }

    /// Closes the bar that is open, if any.
    @objc(dismissPopover:) func dismissPopover(_ sender: Any?) {
        guard let shown = popover.shown else { return }
        popover.shown = nil
        TouchBarSinks.current.dismiss(shown, for: self)
    }

    /// A recognizer that opens the press-and-hold bar after a press of a
    /// quarter of a second that moves no more than 5 points.
    /// QUIRK: these are the duration and movement of the system's recognizer
    /// on macOS 27.0.1; pinned by TouchBarItemTests.
    @objc func makeStandardActivatePopoverGestureRecognizer() -> NSGestureRecognizer {
        let relay = PressAndHoldRelay(item: self)
        let recognizer = NSPressGestureRecognizer(target: relay, action: #selector(PressAndHoldRelay.pressed(_:)))
        recognizer.minimumPressDuration = 0.25
        recognizer.allowableMovement = 5
        objc_setAssociatedObject(recognizer, Unmanaged.passUnretained(relay).toOpaque(), relay, .OBJC_ASSOCIATION_RETAIN)
        return recognizer
    }
}

extension NSPopoverTouchBarItem {
    /// Hands a bar to the platform's Touch Bar to show over the others.
    @nonobjc func _present(_ bar: NSTouchBar) {
        if let shown = popover.shown, shown !== bar { TouchBarSinks.current.dismiss(shown, for: self) }
        popover.shown = bar
        TouchBarSinks.current.present(bar, for: self, showsCloseButton: popover.showsCloseButton)
    }
}
#endif
