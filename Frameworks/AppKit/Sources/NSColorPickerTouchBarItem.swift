#if os(macOS)
import Foundation

/// The colours a picker offers until it is given a list of its own.
/// QUIRK: the system's pickers on macOS 27.0.1 shared a list named
/// "ApplePopoverTopBar" of these twelve colours, by these keys; pinned by
/// TouchBarItemTests.
private let standardPickerColors: NSColorList = {
    let list = NSColorList(name: "ApplePopoverTopBar")
    let colors: [(String, NSColor)] = [
        ("Red", .red), ("Orange", .orange), ("Yellow", .yellow), ("Green", .green), ("Cyan", .cyan),
        ("Blue", .blue), ("Magenta", .magenta), ("Purple", .purple), ("Brown", .brown), ("White", .white),
        ("Grey", .gray), ("Black", .black),
    ]
    for (key, color) in colors { list.setColor(color, forKey: key) }
    return list
}()

/// What the picker's button shows.
private enum ColorPickerButtonKind: Int {
    /// A swatch of the colour.
    case fill = 0
    /// A letter, for text.
    case font = 1
    /// A pen stroke.
    case stroke = 2
    /// An image of the program's.
    case image = 3
}

private final class ColorPickerTouchBarItemState {
    // QUIRK: a new picker's colour is black in the generic gray space on
    // macOS 27.0.1; pinned by TouchBarItemTests.
    var color = NSColor(genericGamma22White: 0, alpha: 1)
    var showsAlpha = true
    var allowedColorSpaces: [NSColorSpace]?
    var colorList: NSColorList?
    var customizationLabel: String?
    weak var target: AnyObject?
    var action: Selector?
    var enabled = true
    var kind = ColorPickerButtonKind.fill
    var image: NSImage?
    var button: NSButton?
    var relay: TouchBarActionRelay?
}

@objc @implementation
extension NSColorPickerTouchBarItem {
    @nonobjc private var picker = ColorPickerTouchBarItemState()

    /// The button that opens the strip of colours, made the first time it
    /// is asked for.
    @objc public override var view: NSView? { pickerButton }

    @nonobjc private final var pickerButton: NSButton {
        if let button = picker.button { return button }
        let relay = TouchBarActionRelay(item: self) { (nil, nil) }
        let button = NSButton.button(image: buttonImage ?? NSImage(size: .zero), target: relay,
                                     action: #selector(TouchBarActionRelay.send(_:)))
        button.isEnabled = picker.enabled
        picker.relay = relay
        picker.button = button
        return button
    }

    /// The image the button shows for its kind.
    @nonobjc private final var buttonImage: NSImage? {
        switch picker.kind {
        case .fill: return NSImage.imageNamed(NSImage.Name("NSTouchBarColorPickerFill"))
        case .font: return NSImage.imageNamed(NSImage.Name("NSTouchBarColorPickerFont"))
        case .stroke: return NSImage.imageNamed(NSImage.Name("NSTouchBarColorPickerStroke"))
        case .image: return picker.image
        }
    }

    /// The colour picked; black unless set. Setting it does not send the
    /// action, which tells only of the user's picks.
    @objc var color: NSColor {
        get { picker.color }
        set { picker.color = newValue.copy() as? NSColor ?? newValue }
    }

    /// Whether transparency is offered; yes unless set.
    @objc var showsAlpha: Bool {
        get { picker.showsAlpha }
        set { picker.showsAlpha = newValue }
    }

    /// The colour spaces allowed; any unless set.
    @objc var allowedColorSpaces: [NSColorSpace]? {
        get { picker.allowedColorSpaces }
        set { picker.allowedColorSpaces = newValue }
    }

    /// The colours offered: the standard list unless set, and again when
    /// set to nil.
    @objc var colorList: NSColorList! {
        get { picker.colorList ?? standardPickerColors }
        set { picker.colorList = newValue }
    }

    /// The palette name: "Color Picker" unless set, and again when set to
    /// nil, which arrives here as an empty name.
    @objc public override var customizationLabel: String {
        get { picker.customizationLabel ?? "Color Picker" }
        set { picker.customizationLabel = newValue.isEmpty ? nil : newValue }
    }

    /// The object the action goes to; held weakly.
    @objc weak var target: AnyObject? {
        get { picker.target }
        set { picker.target = newValue }
    }

    /// The message sent when the user picks a colour.
    @objc var action: Selector? {
        get { picker.action }
        set { picker.action = newValue }
    }

    /// Whether the picker can be used; yes unless set.
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { picker.enabled }
        @objc(setEnabled:) set {
            picker.enabled = newValue
            picker.button?.isEnabled = newValue
        }
    }
}

extension NSColorPickerTouchBarItem {
    /// Sets what the button shows, for the factories of
    /// TouchBarItemFactories.m.
    @objc(_setButtonKind:image:) func _setButtonKind(_ kind: Int, image: NSImage?) {
        picker.kind = ColorPickerButtonKind(rawValue: kind) ?? .fill
        picker.image = image
        picker.button?.image = buttonImage
    }
}
#endif
