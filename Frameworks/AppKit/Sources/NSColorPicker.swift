#if os(macOS)
import Foundation

// The color panel's picker base class. A subclass gives its view through
// provideNewView:; the base keeps the panel and answers with defaults.

@objc @implementation
extension NSColorPicker {
    private var pickerPanel: NSColorPanel?

    /// Makes a picker for the panel.
    @objc(initWithPickerMask:colorPanel:) public required init?(pickerMask mask: UInt, colorPanel owningColorPanel: NSColorPanel) {
        pickerPanel = owningColorPanel
        super.init()
    }

    /// The panel.
    @objc var colorPanel: NSColorPanel { pickerPanel! }

    /// The image named after the class in the class's bundle, or an empty image when there is none.
    @objc var provideNewButtonImage: NSImage {
        Bundle(for: Swift.type(of: self)).image(forResource: NSImage.Name(NSStringFromClass(Swift.type(of: self)))) ?? NSImage(size: .zero)
    }
    /// Puts the image on the button cell.
    @objc(insertNewButtonImage:in:) func insertNewButtonImage(_ newButtonImage: NSImage, in buttonCell: NSButtonCell) {
        buttonCell.image = newButtonImage
    }
    /// Nothing to do.
    @objc(viewSizeChanged:) func viewSizeChanged(_ sender: Any?) {}
    /// Nothing to do.
    @objc(attachColorList:) func attach(_ colorList: NSColorList) {}
    /// Nothing to do.
    @objc(detachColorList:) func detach(_ colorList: NSColorList) {}
    /// Nothing to do.
    @objc(setMode:) func setMode(_ mode: NSColorPanel.Mode) {}
    /// The class name.
    /// QUIRK: a subclass's own name, as NSStringFromClass gives it; observed on macOS 27.0.1 through NSColorPicker.buttonToolTip, pinned by ListControlTests.
    @objc var buttonToolTip: String { NSStringFromClass(Swift.type(of: self)) }
    /// The size of the view provideNewView: gives; a picker that does not answer provideNewView: raises.
    @objc var minContentSize: NSSize {
        let view = perform(Selector(("provideNewView:")), with: false)?.takeUnretainedValue() as? NSView
        return view?.frame.size ?? .zero
    }
    /// Nothing to do when the panel shows or hides its opacity control.
    @objc(alphaControlAddedOrRemoved:) func alphaControlAddedOrRemoved(_ sender: Any?) {}
}
#endif
