#if os(macOS)
import Foundation

/// One option of a picker.
private struct PickerOption {
    var label = ""
    // QUIRK: on macOS 27.0.1 an option without an image of its own gave an
    // empty image, not nil; pinned by TouchBarItemTests.
    var image = NSImage(size: .zero)
    var enabled = true
}

private final class PickerTouchBarItemState {
    var options: [PickerOption] = []
    var controlRepresentation = NSPickerTouchBarItem.ControlRepresentation.automatic
    var collapsedRepresentationLabel = ""
    var collapsedRepresentationImage: NSImage?
    var selectedIndex = -1
    var selectionColor: NSColor?
    var selectionMode = NSPickerTouchBarItem.SelectionMode.selectOne
    weak var target: AnyObject?
    var action: Selector?
    var enabled = true
    var customizationLabel = ""
    var control: NSSegmentedControl?
    var relay: TouchBarActionRelay?
}

/// Raises the exception the system raises for an option that is not there.
private func raiseBeyondBounds(_ index: Int, _ count: Int, _ method: String) -> Never {
    NSException(name: .rangeException, reason: "-[NSPickerTouchBarItem \(method)]: index (\(index)) beyond bounds (\(count))",
                userInfo: nil).raise()
    fatalError("unreachable")
}

@objc @implementation
extension NSPickerTouchBarItem {
    @nonobjc private var pickerItem = PickerTouchBarItemState()

    /// The segmented control that shows the options, made the first time it
    /// is asked for; a choice there becomes the item's and sends its action.
    @objc public override var view: NSView? { optionControl }

    @nonobjc private final var optionControl: NSSegmentedControl {
        if let control = pickerItem.control { return control }
        let control = NSSegmentedControl(frame: .zero)
        let relay = TouchBarActionRelay(item: self) { [weak self] in (self?.pickerItem.target, self?.pickerItem.action) }
        relay.willSend = { [weak self, weak control] in
            guard let self, let control else { return }
            if self.pickerItem.selectionMode != .momentary { self.pickerItem.selectedIndex = control.selectedSegment }
        }
        control.target = relay
        control.action = #selector(TouchBarActionRelay.send(_:))
        pickerItem.relay = relay
        pickerItem.control = control
        refreshControl()
        return control
    }

    /// Shows the options and the choice on the control.
    @nonobjc private final func refreshControl() {
        guard let control = pickerItem.control else { return }
        switch pickerItem.selectionMode {
        case .selectAny: control.trackingMode = .selectAny
        case .momentary: control.trackingMode = .momentary
        default: control.trackingMode = .selectOne
        }
        control.segmentCount = pickerItem.options.count
        for (index, option) in pickerItem.options.enumerated() {
            control.setLabel(option.label, forSegment: index)
            control.setImage(option.image.size == .zero ? nil : option.image, forSegment: index)
            control.setEnabled(option.enabled, forSegment: index)
        }
        if pickerItem.selectedIndex >= 0 { control.selectedSegment = pickerItem.selectedIndex }
        control.isEnabled = pickerItem.enabled
        control.selectedSegmentBezelColor = pickerItem.selectionColor
    }

    /// Whether the options show in a row or behind a button; automatic
    /// unless set.
    @objc var controlRepresentation: NSPickerTouchBarItem.ControlRepresentation {
        get { pickerItem.controlRepresentation }
        set { pickerItem.controlRepresentation = newValue }
    }

    /// The words of the collapsed button; empty unless set.
    @objc var collapsedRepresentationLabel: String {
        get { pickerItem.collapsedRepresentationLabel }
        set { pickerItem.collapsedRepresentationLabel = newValue }
    }

    /// The image of the collapsed button; none unless set.
    @objc var collapsedRepresentationImage: NSImage? {
        get { pickerItem.collapsedRepresentationImage }
        set { pickerItem.collapsedRepresentationImage = newValue }
    }

    /// The chosen option; -1 for none. A momentary picker keeps none.
    /// QUIRK: on macOS 27.0.1 choosing an option past the last raised a
    /// range exception, and a momentary picker read -1 after a choice;
    /// pinned by TouchBarItemTests.
    @objc var selectedIndex: Int {
        get { pickerItem.selectedIndex }
        set {
            if newValue >= pickerItem.options.count {
                raiseBeyondBounds(newValue, pickerItem.options.count, "setSelectedIndex:")
            }
            guard pickerItem.selectionMode != .momentary else { return }
            pickerItem.selectedIndex = max(newValue, -1)
            refreshControl()
        }
    }

    /// The colour a chosen option is marked with; the standard one unless
    /// set.
    @objc var selectionColor: NSColor? {
        get { pickerItem.selectionColor }
        set {
            pickerItem.selectionColor = newValue?.copy() as? NSColor
            refreshControl()
        }
    }

    /// Whether one option, several or none stay chosen.
    @objc var selectionMode: NSPickerTouchBarItem.SelectionMode {
        get { pickerItem.selectionMode }
        set {
            pickerItem.selectionMode = newValue
            refreshControl()
        }
    }

    /// How many options there are. New options are blank and usable; a
    /// choice past the end is forgotten.
    @objc var numberOfOptions: Int {
        get { pickerItem.options.count }
        set {
            let count = max(newValue, 0)
            if count < pickerItem.options.count {
                pickerItem.options.removeLast(pickerItem.options.count - count)
            } else {
                pickerItem.options += (pickerItem.options.count..<count).map { _ in PickerOption() }
            }
            if pickerItem.selectedIndex >= count { pickerItem.selectedIndex = -1 }
            refreshControl()
        }
    }

    /// Shows an image for an option.
    /// QUIRK: on macOS 27.0.1 a nil image raised an invalid-argument
    /// exception and an option past the last a range exception; pinned by
    /// TouchBarItemTests.
    @objc(setImage:atIndex:) func setImage(_ image: NSImage?, at index: Int) {
        guard index >= 0, index < pickerItem.options.count else {
            raiseBeyondBounds(index, pickerItem.options.count, "setImage:atIndex:")
        }
        guard let image else {
            NSException(name: .invalidArgumentException, reason: "-[NSPickerTouchBarItem setImage:atIndex:]: image cannot be nil",
                        userInfo: nil).raise()
            return
        }
        pickerItem.options[index].image = image
        refreshControl()
    }

    /// The image of an option; an option past the last raises a range
    /// exception.
    @objc(imageAtIndex:) func image(at index: Int) -> NSImage? {
        guard index >= 0, index < pickerItem.options.count else {
            raiseBeyondBounds(index, pickerItem.options.count, "imageAtIndex:")
        }
        return pickerItem.options[index].image
    }

    /// Shows a label for an option; an option past the last raises a range
    /// exception.
    @objc(setLabel:atIndex:) func setLabel(_ label: String, at index: Int) {
        guard index >= 0, index < pickerItem.options.count else {
            raiseBeyondBounds(index, pickerItem.options.count, "setLabel:atIndex:")
        }
        pickerItem.options[index].label = label
        refreshControl()
    }

    /// The label of an option; an option past the last raises a range
    /// exception.
    @objc(labelAtIndex:) func label(at index: Int) -> String? {
        guard index >= 0, index < pickerItem.options.count else {
            raiseBeyondBounds(index, pickerItem.options.count, "labelAtIndex:")
        }
        return pickerItem.options[index].label
    }

    /// The object the action goes to; held weakly.
    @objc weak var target: AnyObject? {
        get { pickerItem.target }
        set { pickerItem.target = newValue }
    }

    /// The message sent when the choice changes.
    @objc var action: Selector? {
        get { pickerItem.action }
        set { pickerItem.action = newValue }
    }

    /// Whether the picker can be used; yes unless set.
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { pickerItem.enabled }
        @objc(setEnabled:) set {
            pickerItem.enabled = newValue
            refreshControl()
        }
    }

    /// Makes one option usable or not; an option that is not there is left
    /// alone.
    @objc(setEnabled:atIndex:) func setEnabled(_ enabled: Bool, at index: Int) {
        guard index >= 0, index < pickerItem.options.count else { return }
        pickerItem.options[index].enabled = enabled
        refreshControl()
    }

    /// Whether an option can be chosen; no for one that is not there.
    @objc(isEnabledAtIndex:) func isEnabled(at index: Int) -> Bool {
        guard index >= 0, index < pickerItem.options.count else { return false }
        return pickerItem.options[index].enabled
    }

    /// The palette name; nil sets it back to empty.
    @objc public override var customizationLabel: String {
        get { pickerItem.customizationLabel }
        set { pickerItem.customizationLabel = newValue }
    }
}
#endif
