import Foundation
import UIKit

// Controls, labels and image views written to and read from an archive. The
// keys and which values are written were recorded from the system's UIKit on
// Mac Catalyst 27.0 by archiving each class with NSKeyedArchiver; the coders
// below keep what is written and answer from a table, so that colors and
// images are passed along without being archived themselves.

/// A keyed coder that keeps what is written to it.
private final class ControlRecordingCoder: NSCoder {
    var values: [String: Any] = [:]
    override var allowsKeyedCoding: Bool { true }
    override func encode(_ object: Any?, forKey key: String) { values[key] = object }
    override func encodeConditionalObject(_ object: Any?, forKey key: String) { values[key] = object }
    override func encode(_ value: Bool, forKey key: String) { values[key] = value }
    override func encode(_ value: Int, forKey key: String) { values[key] = value }
    override func encode(_ value: Int32, forKey key: String) { values[key] = Int(value) }
    override func encode(_ value: Int64, forKey key: String) { values[key] = Int(value) }
    override func encode(_ value: Float, forKey key: String) { values[key] = Double(value) }
    override func encode(_ value: Double, forKey key: String) { values[key] = value }
}

/// A keyed coder that answers from a table.
private final class ControlTableCoder: NSCoder {
    var values: [String: Any]
    init(_ values: [String: Any]) { self.values = values }
    override var allowsKeyedCoding: Bool { true }
    override func containsValue(forKey key: String) -> Bool { values[key] != nil }
    override func decodeObject(forKey key: String) -> Any? { values[key] }
    override func __decodeObject(ofClasses classes: Set<AnyHashable>?, forKey key: String) -> Any? { values[key] }
    override func decodeBool(forKey key: String) -> Bool { (values[key] as? Bool) ?? false }
    override func decodeInteger(forKey key: String) -> Int { (values[key] as? Int) ?? 0 }
    override func decodeInt32(forKey key: String) -> Int32 { Int32((values[key] as? Int) ?? 0) }
    override func decodeInt64(forKey key: String) -> Int64 { Int64((values[key] as? Int) ?? 0) }
    override func decodeFloat(forKey key: String) -> Float { Float((values[key] as? Double) ?? 0) }
    override func decodeDouble(forKey key: String) -> Double { (values[key] as? Double) ?? 0 }
    override func decodeBytes(forKey key: String, returnedLength lengthp: UnsafeMutablePointer<Int>?) -> UnsafePointer<UInt8>? {
        lengthp?.pointee = 0
        return nil
    }
    override var systemVersion: UInt32 { 2000 }
    override func version(forClassName className: String) -> Int { 0 }
}

private func written(_ view: UIView) -> [String: Any] {
    let coder = ControlRecordingCoder()
    view.encode(with: coder)
    return coder.values
}

private func number(_ values: [String: Any], _ key: String) -> Double? {
    (values[key] as? NSNumber)?.doubleValue
}

func runControlArchivingTests() {
    // Controls.
    let control = UIControl()
    control.isEnabled = false
    control.isSelected = true
    control.contentHorizontalAlignment = .left
    control.contentVerticalAlignment = .top
    let controlValues = written(control)
    check(controlValues["UIDisabled"] as? Bool == true && controlValues["UISelected"] as? Bool == true, "a control writes its state")
    check(number(controlValues, "UIContentHorizontalAlignment") == 1 && number(controlValues, "UIContentVerticalAlignment") == 1
          && number(controlValues, "UIContentVerticalAlignment2") == 1, "a control writes its alignments, the vertical one twice")
    let plainControl = written(UIControl())
    check(plainControl["UIDisabled"] == nil && plainControl["UISelected"] == nil && plainControl["UIContentHorizontalAlignment"] == nil,
          "a plain control leaves its state and alignments out")
    if let read = UIControl(coder: ControlTableCoder(["UIDisabled": true, "UIContentHorizontalAlignment": 4, "UIContentVerticalAlignment2": 3])) {
        check(!read.isEnabled && read.contentHorizontalAlignment == .leading && read.contentVerticalAlignment == .fill, "a control read back")
    } else { check(false, "a control from a table") }

    // Buttons.
    let system = written(UIButton(type: .system))
    check(number(system, "UIButtonType") == 1, "a system button writes its type")
    let custom = UIButton(type: .custom)
    custom.setTitle("T", for: .normal)
    custom.setTitle("H", for: .highlighted)
    custom.contentEdgeInsets = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    custom.adjustsImageWhenHighlighted = false
    let customValues = written(custom)
    check(customValues["UIButtonType"] == nil, "a custom button leaves its type out")
    check(customValues["UIAdjustsImageWhenHighlighted"] == nil && customValues["UIAdjustsImageWhenDisabled"] as? Bool == true,
          "the image adjustments are written when they are on")
    check(customValues["UIContentEdgeInsets"] != nil, "the content insets are written")
    let content = customValues["UIButtonStatefulContent"] as? NSDictionary
    check(content?.count == 2 && content?[NSNumber(value: 0)] != nil && content?[NSNumber(value: 1)] != nil, "a value for each state that has one")
    let flags = UIButton(type: .custom)
    flags.role = .destructive
    flags.changesSelectionAsPrimaryAction = true
    flags.showsTouchWhenHighlighted = true
    flags.reversesTitleShadowWhenHighlighted = true
    let flagValues = written(flags)
    check(number(flagValues, "UIButtonRole") == 3 && flagValues["UIButtonChangesSelectionAsPrimaryAction"] as? Bool == true
          && flagValues["UIShowsTouchWhenHighlighted"] as? Bool == true && flagValues["UIReversesTitleShadowWhenHighlighted"] as? Bool == true,
          "a button's flags")
    let archived = try? NSKeyedArchiver.archivedData(withRootObject: custom, requiringSecureCoding: false)
    if let archived, let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: archived) {
        unarchiver.requiresSecureCoding = false
        let back = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? UIButton
        check(back?.title(for: .normal) == "T" && back?.title(for: .highlighted) == "H" && back?.buttonType == .custom
              && back?.adjustsImageWhenHighlighted == false && back?.adjustsImageWhenDisabled == true
              && back?.contentEdgeInsets == UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4), "a button through an archive")
    } else { check(false, "a button archive") }

    // Switches, sliders and steppers.
    let toggle = UISwitch()
    toggle.isOn = true
    let switchValues = written(toggle)
    check(switchValues["UISwitchOn"] as? Bool == true && switchValues["UISwitchEnabled"] as? Bool == true, "a switch writes whether it is on")
    if let read = UISwitch(coder: ControlTableCoder(["UISwitchOn": true, "UISwitchEnabled": true])) {
        check(read.isOn && read.isEnabled, "a switch read back")
    } else { check(false, "a switch from a table") }
    check(UISwitch(coder: ControlTableCoder(["UISwitchOn": true]))?.isEnabled == false, "a switch without its enabled key is disabled")

    let slider = UISlider()
    slider.minimumValue = 1
    slider.maximumValue = 9
    slider.value = 3
    slider.isContinuous = false
    let sliderValues = written(slider)
    check(number(sliderValues, "UIMinValue") == 1 && number(sliderValues, "UIMaxValue") == 9 && number(sliderValues, "UIValue") == 3
          && sliderValues["UIContinuous"] as? Bool == false && number(sliderValues, "UIBehavioralStyle") == 0, "a slider writes its range")
    if let read = UISlider(coder: ControlTableCoder(["UIMinValue": 1.0, "UIMaxValue": 9.0, "UIValue": 3.0])) {
        check(read.minimumValue == 1 && read.maximumValue == 9 && read.value == 3 && read.isContinuous, "a slider read back")
    } else { check(false, "a slider from a table") }

    let stepper = UIStepper()
    stepper.value = 2
    stepper.stepValue = 2
    stepper.maximumValue = 50
    stepper.wraps = true
    stepper.autorepeat = false
    let stepperValues = written(stepper)
    check(number(stepperValues, "UIValue") == 2 && number(stepperValues, "UIStepValue") == 2 && number(stepperValues, "UIMaximumValue") == 50
          && stepperValues["UIWraps"] as? Bool == true && stepperValues["UIAutorepeat"] as? Bool == false
          && stepperValues["UIMinimumValue"] == nil, "a stepper writes what is not its default")
    if let read = UIStepper(coder: ControlTableCoder(["UIMaximumValue": 50.0, "UIStepValue": 2.0, "UIValue": 4.0, "UIWraps": true])) {
        check(read.maximumValue == 50 && read.stepValue == 2 && read.value == 4 && read.wraps && read.autorepeat, "a stepper read back")
    } else { check(false, "a stepper from a table") }

    // Segmented controls, through a whole archive.
    let segmented = UISegmentedControl(items: ["a", "b"])
    segmented.selectedSegmentIndex = 1
    segmented.isMomentary = true
    segmented.setWidth(40, forSegmentAt: 0)
    let segmentedValues = written(segmented)
    check((segmentedValues["UISegments"] as? NSArray)?.count == 2 && number(segmentedValues, "UISelectedSegmentIndex") == 1
          && segmentedValues["UIMomentary"] as? Bool == true, "a segmented control writes its segments")
    if let data = try? NSKeyedArchiver.archivedData(withRootObject: segmented, requiringSecureCoding: false),
       let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: data) {
        unarchiver.requiresSecureCoding = false
        let back = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? UISegmentedControl
        check(back?.numberOfSegments == 2 && back?.titleForSegment(at: 1) == "b" && back?.selectedSegmentIndex == 1
              && back?.isMomentary == true && back?.widthForSegment(at: 0) == 40, "a segmented control through an archive")
    } else { check(false, "a segmented control archive") }

    // Page controls, progress views, pickers and refresh controls.
    let pages = UIPageControl()
    pages.numberOfPages = 4
    pages.currentPage = 2
    pages.hidesForSinglePage = true
    let pageValues = written(pages)
    check(number(pageValues, "UINumberOfPages") == 4 && number(pageValues, "UICurrentPage") == 2
          && pageValues["UIHideForSinglePage"] as? Bool == true, "a page control writes its pages")
    if let read = UIPageControl(coder: ControlTableCoder(["UINumberOfPages": 4, "UICurrentPage": 2])) {
        check(read.numberOfPages == 4 && read.currentPage == 2 && !read.hidesForSinglePage, "a page control read back")
    } else { check(false, "a page control from a table") }

    let progress = UIProgressView(progressViewStyle: .bar)
    progress.progress = 0.25
    let progressValues = written(progress)
    check(number(progressValues, "UIProgress") == 0.25 && number(progressValues, "UIProgressViewStyle") == 1, "a progress view writes its progress")
    if let read = UIProgressView(coder: ControlTableCoder(["UIProgress": 0.5, "UIProgressViewStyle": 1])) {
        check(read.progress == 0.5 && read.progressViewStyle == .bar, "a progress view read back")
    } else { check(false, "a progress view from a table") }

    let picker = UIPickerView()
    picker.showsSelectionIndicator = true
    let pickerValues = written(picker)
    check(pickerValues["UIAllowSelectingCells"] as? Bool == true && pickerValues["UIShowsSelectionBar"] as? Bool == true, "a picker writes its selection bar")

    let datePicker = UIDatePicker()
    datePicker.datePickerMode = .date
    datePicker.minuteInterval = 5
    let dateValues = written(datePicker)
    check(number(dateValues, "UIDatePickerMode") == 1 && number(dateValues, "UIMinuteInterval") == 5 && dateValues["UIDate"] is Date,
          "a date picker writes its mode, interval and date")
    let when = Date(timeIntervalSinceReferenceDate: 800_000_000)
    if let read = UIDatePicker(coder: ControlTableCoder(["UIDatePickerMode": 1, "UIMinuteInterval": 10, "UIDate": when])) {
        check(read.datePickerMode == .date && read.minuteInterval == 10 && abs(read.date.timeIntervalSince(when)) < 600, "a date picker read back")
    } else { check(false, "a date picker from a table") }

    let indicator = UIActivityIndicatorView(style: .large)
    indicator.hidesWhenStopped = false
    let indicatorValues = written(indicator)
    check(number(indicatorValues, "UIActivityIndicatorViewStyle-Modern") == 101 && number(indicatorValues, "UIActivityIndicatorViewStyle") == 0
          && indicatorValues["UIHidesWhenStopped"] as? Bool == false && indicatorValues["UIColor"] == nil, "an indicator writes its style twice")
    let readIndicator = UIActivityIndicatorView(coder: ControlTableCoder(["UIActivityIndicatorViewStyle-Modern": 101, "UIActivityIndicatorViewStyle": 0]))
    check(readIndicator.style == .large && readIndicator.hidesWhenStopped, "an indicator read back")

    // Labels and image views.
    let label = UILabel()
    label.text = "Hi"
    label.numberOfLines = 3
    label.textAlignment = .center
    label.isEnabled = false
    label.minimumScaleFactor = 0.5
    label.adjustsFontSizeToFitWidth = true
    label.preferredMaxLayoutWidth = 100
    let labelValues = written(label)
    check(labelValues["UIText"] as? String == "Hi" && number(labelValues, "UINumberOfLines") == 3 && number(labelValues, "UITextAlignment") == 1
          && labelValues["UIEnabled"] as? Bool == false && number(labelValues, "UIMinimumScaleFactor") == 0.5
          && labelValues["UIAdjustsFontSizeToFit"] as? Bool == true && number(labelValues, "UIPreferredMaxLayoutWidth") == 100,
          "a label writes its text and layout")
    check(labelValues["UIFont"] is UIFont && labelValues["UITextColor"] is UIColor && labelValues["UIShadowOffset"] != nil,
          "a label always writes its font, color and shadow offset")
    check(number(written(UILabel()), "UITextAlignment") == 4 && written(UILabel())["UINumberOfLines"] == nil, "a plain label")
    let font = UIFont.systemFont(ofSize: 20)
    if let read = UILabel(coder: ControlTableCoder(["UIText": "Read", "UIFont": font, "UINumberOfLines": 0, "UITextAlignment": 2, "UIEnabled": false])) {
        check(read.text == "Read" && read.font.pointSize == 20 && read.numberOfLines == 0 && read.textAlignment == .right && !read.isEnabled,
              "a label read back")
    } else { check(false, "a label from a table") }

    let imageView = UIImageView()
    imageView.isHighlighted = true
    imageView.animationDuration = 2
    imageView.animationRepeatCount = 3
    let imageValues = written(imageView)
    check(number(imageValues, "UIHighlighted") == 1 && number(imageValues, "UIAnimationDuration") == 2
          && number(imageValues, "UIAnimationRepeatCount") == 3, "an image view writes its state and animation")
    if let read = UIImageView(coder: ControlTableCoder(["UIHighlighted": true, "UIAnimationRepeatCount": 2])) {
        check(read.isHighlighted && read.animationRepeatCount == 2 && read.image == nil, "an image view read back")
    } else { check(false, "an image view from a table") }
}
