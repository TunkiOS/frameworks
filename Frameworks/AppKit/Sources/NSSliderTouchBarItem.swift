#if os(macOS)
import Foundation

/// The view of a slider item: the label, then the slider between its
/// accessories, side by side.
private final class SliderTouchBarItemView: NSView, NSUserInterfaceCompression {
    /// The label's field, when the item has a label.
    let labelField = NSTextField.label(string: "")

    /// Shrinks in none of the ways asked: the parts keep their sizes.
    func compress(withPrioritizedCompressionOptions prioritizedOptions: [NSUserInterfaceCompressionOptions]) {}

    /// The label's width and the slider's narrowest, with the accessories'
    /// room, side by side.
    func minimumSize(withPrioritizedCompressionOptions prioritizedOptions: [NSUserInterfaceCompressionOptions]) -> NSSize {
        var width = item?.minimumSliderWidth ?? 0
        if let item {
            if !labelField.stringValue.isEmpty { width += labelField.intrinsicContentSize.width }
            if item.minimumValueAccessory != nil { width += item.valueAccessoryWidth.rawValue }
            if item.maximumValueAccessory != nil { width += item.valueAccessoryWidth.rawValue }
        }
        return NSSize(width: width, height: 30)
    }

    /// None: nothing is shrunk.
    var activeCompressionOptions: NSUserInterfaceCompressionOptions { NSUserInterfaceCompressionOptions() }

    /// The item the view shows.
    weak var item: NSSliderTouchBarItem?
}

private final class SliderTouchBarItemState {
    var slider = NSSlider(frame: .zero)
    // QUIRK: on macOS 27.0.1 a new slider item's slider was at least 64
    // points wide and at most the largest single-precision float; pinned by
    // TouchBarItemTests.
    var minimumSliderWidth: CGFloat = 64
    var maximumSliderWidth = CGFloat(Float.greatestFiniteMagnitude)
    var label: String?
    var minimumValueAccessory: NSSliderAccessory?
    var maximumValueAccessory: NSSliderAccessory?
    var valueAccessoryWidth = NSSliderAccessory.Width(rawValue: 36)
    weak var target: AnyObject?
    var action: Selector?
    var customizationLabel = ""
    var view: SliderTouchBarItemView?
    var relay: TouchBarActionRelay?
}

@objc @implementation
extension NSSliderTouchBarItem {
    @nonobjc private var sliderItem = SliderTouchBarItemState()

    /// The view holding the label and slider, made the first time it is
    /// asked for.
    @objc public override var view: NSView & NSUserInterfaceCompression { itemView }

    @nonobjc private final var itemView: SliderTouchBarItemView {
        if let view = sliderItem.view { return view }
        let view = SliderTouchBarItemView(frame: .zero)
        view.item = self
        view.addSubview(view.labelField)
        sliderItem.view = view
        attach(sliderItem.slider)
        refreshLabel()
        return view
    }

    /// Makes the slider send its changes as the item's action, and puts it
    /// in the view.
    @nonobjc private final func attach(_ slider: NSSlider) {
        if sliderItem.relay == nil {
            sliderItem.relay = TouchBarActionRelay(item: self) { [weak self] in (self?.sliderItem.target, self?.sliderItem.action) }
        }
        slider.target = sliderItem.relay
        slider.action = #selector(TouchBarActionRelay.send(_:))
        if let view = sliderItem.view, slider.superview !== view { view.addSubview(slider) }
    }

    /// Shows the label, when there is one, before the slider.
    @nonobjc private final func refreshLabel() {
        guard let view = sliderItem.view else { return }
        view.labelField.stringValue = sliderItem.label ?? ""
        view.labelField.isHidden = sliderItem.label == nil
    }

    /// The slider shown; a slider from 0 to 1 unless set.
    @objc var slider: NSSlider {
        get {
            if sliderItem.relay == nil { attach(sliderItem.slider) }
            return sliderItem.slider
        }
        set {
            sliderItem.slider.removeFromSuperview()
            sliderItem.slider = newValue
            attach(newValue)
        }
    }

    /// The slider's value.
    @objc var doubleValue: Double {
        get { sliderItem.slider.doubleValue }
        set { sliderItem.slider.doubleValue = newValue }
    }

    /// The narrowest the slider gets; 64 unless set.
    @objc var minimumSliderWidth: CGFloat {
        get { sliderItem.minimumSliderWidth }
        set { sliderItem.minimumSliderWidth = newValue }
    }

    /// The widest the slider gets; without limit unless set.
    @objc var maximumSliderWidth: CGFloat {
        get { sliderItem.maximumSliderWidth }
        set { sliderItem.maximumSliderWidth = newValue }
    }

    /// The words before the slider; none unless set.
    @objc var label: String? {
        get { sliderItem.label }
        set {
            sliderItem.label = newValue
            refreshLabel()
        }
    }

    /// The accessory at the low end; none unless set.
    @objc var minimumValueAccessory: NSSliderAccessory? {
        get { sliderItem.minimumValueAccessory }
        set { sliderItem.minimumValueAccessory = newValue }
    }

    /// The accessory at the high end; none unless set.
    @objc var maximumValueAccessory: NSSliderAccessory? {
        get { sliderItem.maximumValueAccessory }
        set { sliderItem.maximumValueAccessory = newValue }
    }

    /// The room given to each accessory; the default width unless set.
    @objc var valueAccessoryWidth: NSSliderAccessory.Width {
        get { sliderItem.valueAccessoryWidth }
        set { sliderItem.valueAccessoryWidth = newValue }
    }

    /// The object the action goes to; held weakly.
    @objc weak var target: AnyObject? {
        get { sliderItem.target }
        set {
            sliderItem.target = newValue
            if sliderItem.relay == nil { attach(sliderItem.slider) }
        }
    }

    /// The message sent when the slider moves.
    @objc var action: Selector? {
        get { sliderItem.action }
        set {
            sliderItem.action = newValue
            if sliderItem.relay == nil { attach(sliderItem.slider) }
        }
    }

    /// The palette name; nil sets it back to empty.
    @objc public override var customizationLabel: String {
        get { sliderItem.customizationLabel }
        set { sliderItem.customizationLabel = newValue }
    }
}
#endif
