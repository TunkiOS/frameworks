import Foundation
import UIKitPrivate
import CoreGraphics

// Controls, labels and image views in an archive, on top of a view's own
// values. The keys, and which values are written and when, were recorded
// from the system's UIKit on Mac Catalyst 27.0 by archiving each class with
// NSKeyedArchiver; a flag is written only when it is set, and a value only
// when it is not the default. Tests/ControlArchivingTests.swift pins them.

extension NSCoder {
    /// The object of a key, when it is of the type.
    @nonobjc func decoded<T>(_ key: String, as type: T.Type = T.self) -> T? { decodeObject(forKey: key) as? T }

    /// The integer of a key, or the default when the key is missing.
    @nonobjc func decodedInteger(_ key: String, default value: Int) -> Int {
        containsValue(forKey: key) ? decodeInteger(forKey: key) : value
    }

    /// The number of a key, or the default when the key is missing.
    @nonobjc func decodedFloat(_ key: String, default value: Float) -> Float {
        containsValue(forKey: key) ? decodeFloat(forKey: key) : value
    }

    /// The number of a key, or the default when the key is missing.
    @nonobjc func decodedDouble(_ key: String, default value: Double) -> Double {
        containsValue(forKey: key) ? decodeDouble(forKey: key) : value
    }

    /// The flag of a key, or the default when the key is missing.
    @nonobjc func decodedBool(_ key: String, default value: Bool) -> Bool {
        containsValue(forKey: key) ? decodeBool(forKey: key) : value
    }

    /// Writes a flag only when it is set.
    @nonobjc func encodeFlag(_ flag: Bool, forKey key: String) {
        if flag { encode(true, forKey: key) }
    }

    /// Writes an object only when there is one.
    @nonobjc func encodeIfPresent(_ object: Any?, forKey key: String) {
        if let object { encode(object, forKey: key) }
    }
}

// MARK: UIControl

extension UIControl {
    /// Reads the alignments and the state.
    @nonobjc func decodeControl(from coder: NSCoder) {
        if let alignment = UIControl.ContentHorizontalAlignment(rawValue: coder.decodeInteger(forKey: "UIContentHorizontalAlignment")) {
            contentHorizontalAlignment = alignment
        }
        // QUIRK: the vertical alignment is written under two keys with the same value; the second is read
        // when it is there. Observed by archiving controls on Mac Catalyst 27.0, pinned by runControlArchivingTests.
        let vertical = coder.containsValue(forKey: "UIContentVerticalAlignment2") ? "UIContentVerticalAlignment2" : "UIContentVerticalAlignment"
        if let alignment = UIControl.ContentVerticalAlignment(rawValue: coder.decodeInteger(forKey: vertical)) {
            contentVerticalAlignment = alignment
        }
        isEnabled = !coder.decodeBool(forKey: "UIDisabled")
        isSelected = coder.decodeBool(forKey: "UISelected")
        isHighlighted = coder.decodeBool(forKey: "UIHighlighted") || coder.decodeDouble(forKey: "UIHighlighted") != 0
    }

    /// Writes the alignments and the state.
    @nonobjc func encodeControl(to coder: NSCoder) {
        if contentHorizontalAlignment != .center { coder.encode(contentHorizontalAlignment.rawValue, forKey: "UIContentHorizontalAlignment") }
        if contentVerticalAlignment != .center {
            coder.encode(contentVerticalAlignment.rawValue, forKey: "UIContentVerticalAlignment")
            coder.encode(contentVerticalAlignment.rawValue, forKey: "UIContentVerticalAlignment2")
        }
        coder.encodeFlag(!isEnabled, forKey: "UIDisabled")
        coder.encodeFlag(isSelected, forKey: "UISelected")
        // QUIRK: an image view writes its highlighted flag as a number, not as a flag; observed by archiving
        // image views on Mac Catalyst 27.0, pinned by runControlArchivingTests.
        if isHighlighted { coder.encode(Float(1), forKey: "UIHighlighted") }
    }
}

// MARK: UIButton

/// One state's values in a button's archive, under the class name the system's archives give them.
@objc(UIButtonContent) final class ButtonArchivedContent: NSObject, NSCoding {
    var title: String?
    var attributedTitle: NSAttributedString?
    var titleColor: UIColor?
    var shadowColor: UIColor?
    var image: UIImage?
    var backgroundImage: UIImage?
    var symbolConfiguration: UIImage.SymbolConfiguration?

    override init() { super.init() }

    init?(coder: NSCoder) {
        title = coder.decoded("UITitle")
        attributedTitle = coder.decoded("UIAttributedTitle")
        titleColor = coder.decoded("UITitleColor")
        shadowColor = coder.decoded("UIShadowColor")
        image = coder.decoded("UIImage")
        backgroundImage = coder.decoded("UIBackgroundImage")
        symbolConfiguration = coder.decoded("UIImageSymbolConfiguration")
        super.init()
    }

    func encode(with coder: NSCoder) {
        coder.encodeIfPresent(title, forKey: "UITitle")
        coder.encodeIfPresent(attributedTitle, forKey: "UIAttributedTitle")
        coder.encodeIfPresent(titleColor, forKey: "UITitleColor")
        coder.encodeIfPresent(shadowColor, forKey: "UIShadowColor")
        coder.encodeIfPresent(image, forKey: "UIImage")
        coder.encodeIfPresent(backgroundImage, forKey: "UIBackgroundImage")
        coder.encodeIfPresent(symbolConfiguration, forKey: "UIImageSymbolConfiguration")
    }

    var isEmpty: Bool {
        title == nil && attributedTitle == nil && titleColor == nil && shadowColor == nil && image == nil
            && backgroundImage == nil && symbolConfiguration == nil
    }
}

extension UIButton {
    /// The states a button keeps values for in an archive.
    @nonobjc static let archivedStates: [UIControl.State] = [
        .normal, .highlighted, .disabled, .selected, [.selected, .highlighted], [.selected, .disabled], .focused,
    ]

    /// Reads the kind, configuration, per-state values, insets and flags.
    @nonobjc func decodeButton(from coder: NSCoder) {
        typealias Record = ButtonRecord
        let type = UIButton.ButtonType(rawValue: coder.decodeInteger(forKey: "UIButtonType")) ?? .custom
        if type != .custom { _compatSetButtonType(type) }
        if let configuration = coder.decoded("UIButtonConfiguration", as: __UIButtonConfiguration.self) {
            buttonRecord.configuration = configuration
        }
        if let content = coder.decoded("UIButtonStatefulContent", as: NSDictionary.self) {
            for case let (state as NSNumber, values as ButtonArchivedContent) in content {
                let state = UIControl.State(rawValue: state.uintValue)
                if let title = values.title { buttonRecord.titles.set(title, for: state.rawValue) }
                if let title = values.attributedTitle { buttonRecord.attributedTitles.set(title, for: state.rawValue) }
                if let color = values.titleColor { buttonRecord.titleColors.set(color, for: state.rawValue) }
                if let color = values.shadowColor { buttonRecord.shadowColors.set(color, for: state.rawValue) }
                if let image = values.image { buttonRecord.images.set(image, for: state.rawValue) }
                if let image = values.backgroundImage { buttonRecord.backgroundImages.set(image, for: state.rawValue) }
                if let configuration = values.symbolConfiguration {
                    buttonRecord.content.symbolConfigurations.set(configuration, for: state.rawValue)
                }
            }
        }
        if coder.containsValue(forKey: "UIContentEdgeInsets") { buttonRecord.contentInsets = coder.decodeUIEdgeInsets(forKey: "UIContentEdgeInsets") }
        if coder.containsValue(forKey: "UITitleEdgeInsets") { buttonRecord.titleInsets = coder.decodeUIEdgeInsets(forKey: "UITitleEdgeInsets") }
        if coder.containsValue(forKey: "UIImageEdgeInsets") { buttonRecord.imageInsets = coder.decodeUIEdgeInsets(forKey: "UIImageEdgeInsets") }
        buttonRecord.adjustsWhenHighlighted = coder.decodeBool(forKey: "UIAdjustsImageWhenHighlighted")
        buttonRecord.adjustsWhenDisabled = coder.decodeBool(forKey: "UIAdjustsImageWhenDisabled")
        buttonRecord.adjustsImageSize = coder.decodeBool(forKey: "UIAdjustsImageSizeForAccessibilityContentSizeCategory")
        buttonRecord.showsTouch = coder.decodeBool(forKey: "UIShowsTouchWhenHighlighted")
        buttonRecord.reversesShadow = coder.decodeBool(forKey: "UIReversesTitleShadowWhenHighlighted")
        buttonRecord.changesSelection = coder.decodeBool(forKey: "UIButtonChangesSelectionAsPrimaryAction")
        buttonRecord.pointerInteraction = coder.decodeBool(forKey: "UIPointerInteractionEnabled")
        buttonRecord.role = UIButton.Role(rawValue: coder.decodeInteger(forKey: "UIButtonRole")) ?? .normal
        if let font = coder.decoded("UIFont", as: UIFont.self) { buttonRecord.font = font }
        if coder.containsValue(forKey: "UILineBreakMode"),
           let mode = NSLineBreakMode(rawValue: coder.decodeInteger(forKey: "UILineBreakMode")) {
            buttonRecord.lineBreakMode = mode
        }
        if coder.containsValue(forKey: "UITitleShadowOffset") { buttonRecord.shadowOffset = coder.decodeCGSize(forKey: "UITitleShadowOffset") }
        // The labels and image view written with the button come back as its subviews; take them up again.
        buttonRecord.content.titleLabel = coder.decoded("UITitleLabel")
        buttonRecord.content.imageView = coder.decoded("UIImageView")
        buttonRecord.content.subtitleLabel = coder.decoded("UISubtitleLabel")
    }

    /// Writes the kind, configuration, per-state values, insets and flags.
    @nonobjc func encodeButton(to coder: NSCoder) {
        if buttonRecord.type != .custom { coder.encode(buttonRecord.type.rawValue, forKey: "UIButtonType") }
        coder.encodeIfPresent(buttonRecord.configuration, forKey: "UIButtonConfiguration")
        let content = NSMutableDictionary()
        for state in UIButton.archivedStates {
            let values = ButtonArchivedContent()
            let raw = state.rawValue
            values.title = buttonRecord.titles.exact(raw)
            values.attributedTitle = buttonRecord.attributedTitles.exact(raw)
            values.titleColor = buttonRecord.titleColors.exact(raw)
            values.shadowColor = buttonRecord.shadowColors.exact(raw)
            values.image = buttonRecord.images.exact(raw)
            values.backgroundImage = buttonRecord.backgroundImages.exact(raw)
            values.symbolConfiguration = buttonRecord.content.symbolConfigurations.exact(raw)
            if !values.isEmpty { content[NSNumber(value: raw)] = values }
        }
        if content.count > 0 { coder.encode(content, forKey: "UIButtonStatefulContent") }
        if !insetsEqual(buttonRecord.contentInsets, UIEdgeInsets()) { coder.encode(__NSStringFromUIEdgeInsets(buttonRecord.contentInsets), forKey: "UIContentEdgeInsets") }
        if !insetsEqual(buttonRecord.titleInsets, UIEdgeInsets()) { coder.encode(__NSStringFromUIEdgeInsets(buttonRecord.titleInsets), forKey: "UITitleEdgeInsets") }
        if !insetsEqual(buttonRecord.imageInsets, UIEdgeInsets()) { coder.encode(__NSStringFromUIEdgeInsets(buttonRecord.imageInsets), forKey: "UIImageEdgeInsets") }
        coder.encodeFlag(buttonRecord.adjustsWhenHighlighted, forKey: "UIAdjustsImageWhenHighlighted")
        coder.encodeFlag(buttonRecord.adjustsWhenDisabled, forKey: "UIAdjustsImageWhenDisabled")
        coder.encodeFlag(buttonRecord.adjustsImageSize, forKey: "UIAdjustsImageSizeForAccessibilityContentSizeCategory")
        coder.encodeFlag(buttonRecord.showsTouch, forKey: "UIShowsTouchWhenHighlighted")
        coder.encodeFlag(buttonRecord.reversesShadow, forKey: "UIReversesTitleShadowWhenHighlighted")
        coder.encodeFlag(buttonRecord.changesSelection, forKey: "UIButtonChangesSelectionAsPrimaryAction")
        coder.encodeFlag(buttonRecord.pointerInteraction, forKey: "UIPointerInteractionEnabled")
        if buttonRecord.role != .normal { coder.encode(buttonRecord.role.rawValue, forKey: "UIButtonRole") }
        if let font = buttonRecord.content.titleLabel?.font ?? buttonRecord.font { coder.encode(font, forKey: "UIFont") }
        if buttonRecord.content.titleLabel != nil || buttonRecord.lineBreakMode != .byTruncatingMiddle {
            coder.encode(buttonRecord.lineBreakMode.rawValue, forKey: "UILineBreakMode")
        }
        if buttonRecord.shadowOffset != .zero { coder.encode(__NSStringFromCGSize(buttonRecord.shadowOffset), forKey: "UITitleShadowOffset") }
        coder.encodeIfPresent(buttonRecord.content.titleLabel, forKey: "UITitleLabel")
        coder.encodeIfPresent(buttonRecord.content.imageView, forKey: "UIImageView")
        coder.encodeIfPresent(buttonRecord.content.subtitleLabel, forKey: "UISubtitleLabel")
    }
}

// MARK: UISwitch, UISlider, UIStepper

extension UISwitch {
    /// Reads whether it is on, and its colors and images.
    @nonobjc func decodeSwitch(from coder: NSCoder) {
        switchRecord.on = coder.decodeBool(forKey: "UISwitchOn")
        // QUIRK: a switch is enabled only when its own enabled key says so, whatever UIControl's key says;
        // observed by decoding switches from a table on Mac Catalyst 27.0, pinned by runControlArchivingTests.
        isEnabled = coder.decodeBool(forKey: "UISwitchEnabled")
        onTintColor = coder.decoded("UISwitchOnTintColor")
        thumbTintColor = coder.decoded("UISwitchThumbTintColor")
        if let tint = coder.decoded("UISwitchTintColor", as: UIColor.self) { tintColor = tint }
        onImage = coder.decoded("UISwitchOnImage")
        offImage = coder.decoded("UISwitchOffImage")
        preferredStyle = UISwitch.Style(rawValue: coder.decodeInteger(forKey: "UISwitchStyle")) ?? .automatic
    }

    /// Writes whether it is on, and its colors and images.
    @nonobjc func encodeSwitch(to coder: NSCoder) {
        coder.encodeFlag(isOn, forKey: "UISwitchOn")
        // QUIRK: a switch writes its enabled flag under its own key as well as UIControl's; observed by
        // archiving switches on Mac Catalyst 27.0, pinned by runControlArchivingTests.
        coder.encode(isEnabled, forKey: "UISwitchEnabled")
        coder.encodeIfPresent(onTintColor, forKey: "UISwitchOnTintColor")
        coder.encodeIfPresent(thumbTintColor, forKey: "UISwitchThumbTintColor")
        coder.encodeIfPresent(onImage, forKey: "UISwitchOnImage")
        coder.encodeIfPresent(offImage, forKey: "UISwitchOffImage")
        if preferredStyle != .automatic { coder.encode(preferredStyle.rawValue, forKey: "UISwitchStyle") }
    }
}

extension UISlider {
    /// Reads the range, the value, the images and the colors.
    @nonobjc func decodeSlider(from coder: NSCoder) {
        minimumValue = coder.decodedFloat("UIMinValue", default: 0)
        maximumValue = coder.decodedFloat("UIMaxValue", default: 1)
        value = coder.decodedFloat("UIValue", default: 0)
        isContinuous = coder.decodedBool("UIContinuous", default: true)
        minimumValueImage = coder.decoded("UIMinimumValueImage")
        maximumValueImage = coder.decoded("UIMaximumValueImage")
        minimumTrackTintColor = coder.decoded("UIMinimumTintColor")
        maximumTrackTintColor = coder.decoded("UIMaximumTintColor")
    }

    /// Writes the range, the value, the images and the colors.
    @nonobjc func encodeSlider(to coder: NSCoder) {
        if value != 0 { coder.encode(value, forKey: "UIValue") }
        if minimumValue != 0 { coder.encode(minimumValue, forKey: "UIMinValue") }
        if maximumValue != 1 { coder.encode(maximumValue, forKey: "UIMaxValue") }
        if !isContinuous { coder.encode(false, forKey: "UIContinuous") }
        coder.encode(preferredBehavioralStyle.rawValue, forKey: "UIBehavioralStyle")
        coder.encodeIfPresent(minimumValueImage, forKey: "UIMinimumValueImage")
        coder.encodeIfPresent(maximumValueImage, forKey: "UIMaximumValueImage")
        coder.encodeIfPresent(minimumTrackTintColor, forKey: "UIMinimumTintColor")
        coder.encodeIfPresent(maximumTrackTintColor, forKey: "UIMaximumTintColor")
    }
}

extension UIStepper {
    /// Reads the range, the step, the value and the flags.
    @nonobjc func decodeStepper(from coder: NSCoder) {
        maximumValue = coder.decodedDouble("UIMaximumValue", default: 100)
        minimumValue = coder.decodedDouble("UIMinimumValue", default: 0)
        stepValue = coder.decodedDouble("UIStepValue", default: 1)
        value = coder.decodedDouble("UIValue", default: 0)
        wraps = coder.decodeBool(forKey: "UIWraps")
        autorepeat = coder.decodedBool("UIAutorepeat", default: true)
        isContinuous = coder.decodedBool("UIContinuous", default: true)
    }

    /// Writes the range, the step, the value and the flags.
    @nonobjc func encodeStepper(to coder: NSCoder) {
        if value != 0 { coder.encode(value, forKey: "UIValue") }
        if minimumValue != 0 { coder.encode(minimumValue, forKey: "UIMinimumValue") }
        if maximumValue != 100 { coder.encode(maximumValue, forKey: "UIMaximumValue") }
        if stepValue != 1 { coder.encode(stepValue, forKey: "UIStepValue") }
        coder.encodeFlag(wraps, forKey: "UIWraps")
        if !autorepeat { coder.encode(false, forKey: "UIAutorepeat") }
        if !isContinuous { coder.encode(false, forKey: "UIContinuous") }
    }
}

// MARK: UISegmentedControl

/// One segment in a segmented control's archive, under the class name the system's archives give it:
/// a view, which is read only for its values and then taken out of the control's subviews.
@objc(UISegment) final class SegmentArchivedContent: UIView {
    var info: AnyObject?
    var width: CGFloat = 0
    var offset = CGSize.zero
    var enabled = true

    override init(frame: CGRect) { super.init(frame: frame) }

    required init?(coder: NSCoder) {
        info = coder.decodeObject(forKey: "UISegmentInfo") as AnyObject?
        width = CGFloat(coder.decodeDouble(forKey: "UISegmentWidth"))
        offset = coder.containsValue(forKey: "UISegmentContentOffset") ? coder.decodeCGSize(forKey: "UISegmentContentOffset") : .zero
        enabled = !coder.decodeBool(forKey: "UIUserInteractionDisabled")
        super.init(frame: .zero)
    }

    override func encode(with coder: NSCoder) {
        if let info { coder.encode(info, forKey: "UISegmentInfo") }
        if width != 0 { coder.encode(Double(width), forKey: "UISegmentWidth") }
        if offset != .zero { coder.encode(__NSStringFromCGSize(offset), forKey: "UISegmentContentOffset") }
        coder.encodeFlag(!enabled, forKey: "UIUserInteractionDisabled")
    }
}

extension UISegmentedControl {
    /// Reads the segments, the selection and the flags.
    @nonobjc func decodeSegmentedControl(from coder: NSCoder) {
        // The system writes its segments, and the views that hold them, as subviews too; none of them is kept.
        for view in subviews where view is SegmentArchivedContent || view.tag == -2031 || view.tag == -2032 {
            view.removeFromSuperview()
        }
        for case let segment as SegmentArchivedContent in coder.decoded("UISegments", as: NSArray.self) ?? [] {
            let index = numberOfSegments
            if let image = segment.info as? UIImage {
                insertSegment(with: image, at: index, animated: false)
            } else {
                insertSegment(withTitle: segment.info as? String, at: index, animated: false)
            }
            if segment.width != 0 { setWidth(segment.width, forSegmentAt: index) }
            if segment.offset != .zero { setContentOffset(segment.offset, forSegmentAt: index) }
            if !segment.enabled { setEnabled(false, forSegmentAt: index) }
        }
        selectedSegmentIndex = coder.decodedInteger("UISelectedSegmentIndex", default: -1)
        isMomentary = coder.decodeBool(forKey: "UIMomentary")
        apportionsSegmentWidthsByContent = coder.decodeBool(forKey: "UIUseProportionalWidthSegments")
        selectedSegmentTintColor = coder.decoded("UISegmentedControlSelectedSegmentTintColor")
    }

    /// Writes the segments, the selection and the flags.
    @nonobjc func encodeSegmentedControl(to coder: NSCoder) {
        let segments = (0..<numberOfSegments).map { index -> SegmentArchivedContent in
            let segment = SegmentArchivedContent(frame: .zero)
            segment.info = imageForSegment(at: index) ?? titleForSegment(at: index) as AnyObject?
            segment.width = widthForSegment(at: index)
            segment.offset = contentOffsetForSegment(at: index)
            segment.enabled = isEnabledForSegment(at: index)
            return segment
        }
        coder.encode(segments, forKey: "UISegments")
        coder.encode(selectedSegmentIndex, forKey: "UISelectedSegmentIndex")
        coder.encodeFlag(isMomentary, forKey: "UIMomentary")
        coder.encodeFlag(apportionsSegmentWidthsByContent, forKey: "UIUseProportionalWidthSegments")
        coder.encodeIfPresent(selectedSegmentTintColor, forKey: "UISegmentedControlSelectedSegmentTintColor")
    }
}

// MARK: UIPageControl, UIProgressView, UIActivityIndicatorView

extension UIPageControl {
    /// Reads the pages and the colors.
    @nonobjc func decodePageControl(from coder: NSCoder) {
        numberOfPages = coder.decodeInteger(forKey: "UINumberOfPages")
        currentPage = coder.decodeInteger(forKey: "UICurrentPage")
        hidesForSinglePage = coder.decodeBool(forKey: "UIHideForSinglePage")
        pageIndicatorTintColor = coder.decoded("UIPageIndicatorTintColor")
        currentPageIndicatorTintColor = coder.decoded("UICurrentPageIndicatorTintColor")
    }

    /// Writes the pages and the colors.
    @nonobjc func encodePageControl(to coder: NSCoder) {
        coder.encode(numberOfPages, forKey: "UINumberOfPages")
        coder.encode(currentPage, forKey: "UICurrentPage")
        coder.encodeFlag(hidesForSinglePage, forKey: "UIHideForSinglePage")
        coder.encodeIfPresent(pageIndicatorTintColor, forKey: "UIPageIndicatorTintColor")
        coder.encodeIfPresent(currentPageIndicatorTintColor, forKey: "UICurrentPageIndicatorTintColor")
    }
}

extension UIProgressView {
    /// Reads the style, the progress and the images.
    @nonobjc func decodeProgressView(from coder: NSCoder) {
        progressViewStyle = UIProgressView.Style(rawValue: coder.decodeInteger(forKey: "UIProgressViewStyle")) ?? .default
        progress = coder.decodeFloat(forKey: "UIProgress")
        progressImage = coder.decoded("UIProgressProgressImage")
        trackImage = coder.decoded("UIProgressTrackImage")
    }

    /// Writes the style, the progress and the images.
    @nonobjc func encodeProgressView(to coder: NSCoder) {
        if progressViewStyle != .default { coder.encode(progressViewStyle.rawValue, forKey: "UIProgressViewStyle") }
        if progress != 0 { coder.encode(progress, forKey: "UIProgress") }
        coder.encodeIfPresent(progressImage, forKey: "UIProgressProgressImage")
        coder.encodeIfPresent(trackImage, forKey: "UIProgressTrackImage")
    }
}

extension UIActivityIndicatorView {
    /// Reads the style, the color and whether it hides and spins.
    @nonobjc func decodeActivityIndicator(from coder: NSCoder) {
        // QUIRK: the current styles are written under their own key, and the old one beside them; the
        // current key is read when it is there. Observed by archiving indicators on Mac Catalyst 27.0,
        // pinned by runControlArchivingTests.
        let key = coder.containsValue(forKey: "UIActivityIndicatorViewStyle-Modern") ? "UIActivityIndicatorViewStyle-Modern" : "UIActivityIndicatorViewStyle"
        style = UIActivityIndicatorView.Style(rawValue: coder.decodeInteger(forKey: key)) ?? .medium
        // An archive without the view's bounds gives an indicator of its style's size.
        if !coder.containsValue(forKey: "UIBounds") { bounds.size = ActivityIndicatorRecord.size(for: style) }
        hidesWhenStopped = coder.decodedBool("UIHidesWhenStopped", default: true)
        if let color = coder.decoded("UIColor", as: UIColor.self) { self.color = color }
        if coder.decodeBool(forKey: "UIAnimating") { startAnimating() }
    }

    /// Writes the style, the color and whether it hides and spins.
    @nonobjc func encodeActivityIndicator(to coder: NSCoder) {
        let modern = style == .medium || style == .large
        coder.encode(modern ? (style == .large ? 0 : 1) : style.rawValue, forKey: "UIActivityIndicatorViewStyle")
        if modern { coder.encode(style.rawValue, forKey: "UIActivityIndicatorViewStyle-Modern") }
        if !hidesWhenStopped { coder.encode(false, forKey: "UIHidesWhenStopped") }
        coder.encodeIfPresent(indicatorRecord.color, forKey: "UIColor")
        coder.encodeFlag(isAnimating, forKey: "UIAnimating")
    }
}

// MARK: UIDatePicker, UIPickerView, UIRefreshControl

extension UIDatePicker {
    /// Reads the mode, the date, the interval and the calendar settings.
    @nonobjc func decodeDatePicker(from coder: NSCoder) {
        if let mode = UIDatePicker.Mode(rawValue: coder.decodedInteger("UIDatePickerMode", default: UIDatePicker.Mode.dateAndTime.rawValue)) {
            datePickerMode = mode
        }
        if let style = UIDatePickerStyle(rawValue: coder.decodeInteger(forKey: "UIPickerStyle")) { preferredDatePickerStyle = style }
        locale = coder.decoded("UILocale")
        if let calendar = coder.decoded("UICalendar", as: Calendar.self) { self.calendar = calendar }
        timeZone = coder.decoded("UITimeZone")
        minuteInterval = coder.decodedInteger("UIMinuteInterval", default: 1)
        if coder.containsValue(forKey: "UICountDownDuration") { countDownDuration = coder.decodeDouble(forKey: "UICountDownDuration") }
        minimumDate = coder.decoded("UIMinimumDate")
        maximumDate = coder.decoded("UIMaximumDate")
        if let date = coder.decoded("UIDate", as: Date.self) { self.date = date }
    }

    /// Writes the mode, the date, the interval and the calendar settings.
    @nonobjc func encodeDatePicker(to coder: NSCoder) {
        coder.encode(datePickerMode.rawValue, forKey: "UIDatePickerMode")
        if preferredDatePickerStyle != .automatic { coder.encode(preferredDatePickerStyle.rawValue, forKey: "UIPickerStyle") }
        coder.encodeIfPresent(locale, forKey: "UILocale")
        coder.encodeIfPresent(pickerRecord.calendar, forKey: "UICalendar")
        coder.encodeIfPresent(timeZone, forKey: "UITimeZone")
        if minuteInterval != 1 { coder.encode(minuteInterval, forKey: "UIMinuteInterval") }
        if datePickerMode == .countDownTimer { coder.encode(countDownDuration, forKey: "UICountDownDuration") }
        coder.encode(date, forKey: "UIDate")
        coder.encodeIfPresent(minimumDate, forKey: "UIMinimumDate")
        coder.encodeIfPresent(maximumDate, forKey: "UIMaximumDate")
    }
}

extension UIPickerView {
    /// Reads whether the selection bar shows.
    @nonobjc func decodePickerView(from coder: NSCoder) {
        showsSelectionIndicator = coder.decodeBool(forKey: "UIShowsSelectionBar")
    }

    /// Writes whether the selection bar shows.
    @nonobjc func encodePickerView(to coder: NSCoder) {
        coder.encode(true, forKey: "UIAllowSelectingCells")
        coder.encodeFlag(showsSelectionIndicator, forKey: "UIShowsSelectionBar")
    }
}

extension UIRefreshControl {
    /// Reads the title.
    @nonobjc func decodeRefreshControl(from coder: NSCoder) {
        attributedTitle = coder.decoded("UIAttributedTitle")
    }

    /// Writes the title.
    @nonobjc func encodeRefreshControl(to coder: NSCoder) {
        coder.encodeIfPresent(attributedTitle, forKey: "UIAttributedTitle")
    }
}

// MARK: UILabel, UIImageView

extension UILabel {
    /// Reads the text, its font, colors, layout and fitting.
    @nonobjc func decodeLabel(from coder: NSCoder) {
        if let font = coder.decoded("UIFont", as: UIFont.self) { self.font = font }
        if let color = coder.decoded("UITextColor", as: UIColor.self) { textColor = color }
        if let attributed = coder.decoded("UIAttributedText", as: NSAttributedString.self) {
            attributedText = attributed
        } else {
            text = coder.decoded("UIText")
        }
        shadowColor = coder.decoded("UIShadowColor")
        if coder.containsValue(forKey: "UIShadowOffset") { shadowOffset = coder.decodeCGSize(forKey: "UIShadowOffset") }
        highlightedTextColor = coder.decoded("UIHighlightedColor")
        // The archive numbers alignments in iOS order on every ABI; see AlignmentArchive.
        // QUIRK: a label whose archive has no UITextAlignment is left aligned, not natural as a new label
        // is; observed by removing the key from a label's archive and unarchiving it on Mac Catalyst 27.0
        // (arm64 and x86_64), pinned by runAlignmentNumberingTests.
        textAlignment = NSTextAlignment(AlignmentArchive.viewAlignment(coder.decodedInteger("UITextAlignment", default: TextAlignmentName.left.iOSNumber)))
        numberOfLines = coder.decodedInteger("UINumberOfLines", default: 1)
        lineBreakMode = NSLineBreakMode(rawValue: coder.decodedInteger("UILineBreakMode", default: NSLineBreakMode.byTruncatingTail.rawValue)) ?? .byTruncatingTail
        // QUIRK: a missing strategy is the standard one, and none is written as 0; observed on Mac Catalyst 27.0,
        // pinned by runControlDefaultTests.
        lineBreakStrategy = coder.containsValue(forKey: "UILineBreakStrategy")
            ? NSParagraphStyle.LineBreakStrategy(rawValue: UInt(truncatingIfNeeded: coder.decodeInteger(forKey: "UILineBreakStrategy"))) : .standard
        isEnabled = coder.decodedBool("UIEnabled", default: true)
        adjustsFontSizeToFitWidth = coder.decodeBool(forKey: "UIAdjustsFontSizeToFit")
        minimumScaleFactor = CGFloat(coder.decodeDouble(forKey: "UIMinimumScaleFactor"))
        if let baseline = UIBaselineAdjustment(rawValue: coder.decodeInteger(forKey: "UIBaselineAdjustment")) { baselineAdjustment = baseline }
        allowsDefaultTighteningForTruncation = coder.decodeBool(forKey: "UIAllowsDefaultTighteningForTruncation")
        preferredMaxLayoutWidth = CGFloat(coder.decodeDouble(forKey: "UIPreferredMaxLayoutWidth"))
        showsExpansionTextWhenTruncated = coder.decodeBool(forKey: "UIShowsExpansionTextWhenTruncated")
        adjustsFontForContentSizeCategory = coder.decodeBool(forKey: "UIAdjustsFontForContentSizeCategory")
    }

    /// Writes the text, its font, colors, layout and fitting.
    @nonobjc func encodeLabel(to coder: NSCoder) {
        coder.encodeIfPresent(text, forKey: "UIText")
        if let attributed = attributedText, attributed.length > 0, hasAttributesBeyondTheLabel(attributed) {
            coder.encode(attributed, forKey: "UIAttributedText")
        }
        coder.encode(font, forKey: "UIFont")
        coder.encode(textColor, forKey: "UITextColor")
        coder.encodeIfPresent(shadowColor, forKey: "UIShadowColor")
        coder.encode(__NSStringFromCGSize(shadowOffset), forKey: "UIShadowOffset")
        coder.encodeIfPresent(highlightedTextColor, forKey: "UIHighlightedColor")
        coder.encode(textAlignment.viewArchiveNumber, forKey: "UITextAlignment")
        if numberOfLines != 1 { coder.encode(numberOfLines, forKey: "UINumberOfLines") }
        if lineBreakMode != .byTruncatingTail { coder.encode(lineBreakMode.rawValue, forKey: "UILineBreakMode") }
        if lineBreakStrategy != .standard { coder.encode(Int(lineBreakStrategy.rawValue), forKey: "UILineBreakStrategy") }
        if !isEnabled { coder.encode(false, forKey: "UIEnabled") }
        coder.encodeFlag(adjustsFontSizeToFitWidth, forKey: "UIAdjustsFontSizeToFit")
        if minimumScaleFactor != 0 { coder.encode(Double(minimumScaleFactor), forKey: "UIMinimumScaleFactor") }
        if baselineAdjustment != .alignBaselines { coder.encode(baselineAdjustment.rawValue, forKey: "UIBaselineAdjustment") }
        coder.encodeFlag(allowsDefaultTighteningForTruncation, forKey: "UIAllowsDefaultTighteningForTruncation")
        if preferredMaxLayoutWidth != 0 { coder.encode(Double(preferredMaxLayoutWidth), forKey: "UIPreferredMaxLayoutWidth") }
        coder.encodeFlag(showsExpansionTextWhenTruncated, forKey: "UIShowsExpansionTextWhenTruncated")
        coder.encodeFlag(adjustsFontForContentSizeCategory, forKey: "UIAdjustsFontForContentSizeCategory")
    }

    /// Whether attributed text carries attributes other than the label's font and color, so it needs writing apart.
    @nonobjc private func hasAttributesBeyondTheLabel(_ text: NSAttributedString) -> Bool {
        var beyond = false
        text.enumerateAttributes(in: NSRange(location: 0, length: text.length)) { attributes, _, stop in
            for key in attributes.keys where key != .font && key != .foregroundColor && key != .paragraphStyle {
                beyond = true
                stop.pointee = true
            }
        }
        return beyond
    }
}

extension UIImageView {
    /// Reads the images, the animation and the symbol configuration.
    @nonobjc func decodeImageView(from coder: NSCoder) {
        image = coder.decoded("UIImage")
        highlightedImage = coder.decoded("UIHighlightedImage")
        animationImages = coder.decoded("UIAnimationImages")
        highlightedAnimationImages = coder.decoded("UIHighlightedAnimationImages")
        animationDuration = coder.decodeDouble(forKey: "UIAnimationDuration")
        animationRepeatCount = coder.decodeInteger(forKey: "UIAnimationRepeatCount")
        preferredSymbolConfiguration = coder.decoded("UIPreferredSymbolConfiguration")
        isHighlighted = coder.decodeBool(forKey: "UIHighlighted")
        imageRecord.adjustsImageSize = coder.decodeBool(forKey: "UIAdjustsImageSizeForAccessibilityContentSizeCategory")
    }

    /// Writes the images, the animation and the symbol configuration.
    @nonobjc func encodeImageView(to coder: NSCoder) {
        coder.encodeIfPresent(image, forKey: "UIImage")
        coder.encodeIfPresent(highlightedImage, forKey: "UIHighlightedImage")
        coder.encodeIfPresent(animationImages, forKey: "UIAnimationImages")
        coder.encodeIfPresent(highlightedAnimationImages, forKey: "UIHighlightedAnimationImages")
        if animationDuration != 0 { coder.encode(animationDuration, forKey: "UIAnimationDuration") }
        if animationRepeatCount != 0 { coder.encode(animationRepeatCount, forKey: "UIAnimationRepeatCount") }
        coder.encodeIfPresent(preferredSymbolConfiguration, forKey: "UIPreferredSymbolConfiguration")
        coder.encodeFlag(isHighlighted, forKey: "UIHighlighted")
        coder.encodeFlag(imageRecord.adjustsImageSize, forKey: "UIAdjustsImageSizeForAccessibilityContentSizeCategory")
    }
}
