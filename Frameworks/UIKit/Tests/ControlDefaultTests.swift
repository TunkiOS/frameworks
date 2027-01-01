import Foundation
import UIKit

// What controls, lists and labels start with. The values were recorded on Mac Catalyst 27.0, in an application with a
// window, by asking objects made there with init.

@MainActor
func runControlDefaultTests() {
    testOpaqueAndClipping()
    testSizes()
    testAlignment()
    testMargins()
    testLargeContent()
    testSliderKeys()
    testOtherDefaults()
}

@MainActor
private func testOpaqueAndClipping() {
    for view in [UIButton(), UIProgressView(), UISlider(), UITextField(), UISearchTextField(), UISegmentedControl()] as [UIView] {
        check(!view.isOpaque && !view.layer.isOpaque, "\(type(of: view)) shows what is behind it")
        view.isOpaque = true
        check(view.isOpaque, "\(type(of: view)) can be made opaque")
    }
    check(UISegmentedControl().clipsToBounds && UISegmentedControl(items: ["A"]).clipsToBounds && UIPickerView().clipsToBounds, "segments and wheels are clipped")
    check(UIPickerView().backgroundColor == .clear, "a picker's background is clear")
    check(UIPageControl().autoresizingMask == .flexibleWidth && UIRefreshControl().autoresizingMask == .flexibleWidth, "page and refresh controls follow the width around them")
    let around = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100)), pages = UIPageControl(frame: CGRect(x: 0, y: 0, width: 100, height: 20))
    around.addSubview(pages)
    around.frame.size.width = 150
    check(pages.frame.width == 150, "and are resized with it")
}

@MainActor
private func testSizes() {
    let picker = UIPickerView(frame: CGRect(x: 0, y: 0, width: 100, height: 50))
    check(picker.intrinsicContentSize == CGSize(width: 320, height: 216) && picker.sizeThatFits(.zero) == CGSize(width: 320, height: 216), "a picker asks for 320 by 216")
    let well = UIColorWell()
    check(well.intrinsicContentSize == CGSize(width: 48, height: 24) && well.sizeThatFits(CGSize(width: 500, height: 500)) == CGSize(width: 48, height: 24), "a color well for 48 by 24")
    check(well.contentHuggingPriority(for: .horizontal) == .defaultHigh && well.contentHuggingPriority(for: .vertical) == .defaultHigh, "and keeps to it")
    let search = UISearchTextField()
    check(search.intrinsicContentSize.width == UIView.noIntrinsicMetric && search.intrinsicContentSize.height > 0, "a search field has no width of its own")
    search.text = "something long"
    check(search.intrinsicContentSize.width == UIView.noIntrinsicMetric, "whatever it holds")
}

@MainActor
private func testAlignment() {
    let segments = UISegmentedControl(items: ["A", "B"]).alignmentRectInsets, toggle = UISwitch().alignmentRectInsets
    check(segments == UIEdgeInsets(top: 0, left: 0, bottom: 1, right: 0), "segments are aligned without their last point: \(segments)")
    check(toggle == UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 2), "a switch without its last two: \(toggle)")
    for field in [UITextField(), UISearchTextField()] {
        check(field.contentHorizontalAlignment == .left && field.effectiveContentHorizontalAlignment == .left, "a field's content is on the left")
        check(readBack(field)?.contentHorizontalAlignment == .left, "also in one read back")
        field.contentHorizontalAlignment = .right
        check(readBack(field)?.contentHorizontalAlignment == .right, "a field keeps another place")
    }
    check(UIControl().contentHorizontalAlignment == .center && UIButton().contentHorizontalAlignment == .center, "other controls' in the center")
    let button = UIButton(type: .system)
    button.setTitle("T", for: .normal)
    check(button.forFirstBaselineLayout === button.titleLabel && button.forLastBaselineLayout === button.titleLabel, "a button lines up by its title")
    let picture = UIButton(type: .custom)
    picture.setImage(UIImage(systemName: "star"), for: .normal)
    check(picture.forFirstBaselineLayout === picture.imageView, "one with only an image by that")
    let empty = UIButton()
    check(empty.forFirstBaselineLayout === empty.titleLabel, "an empty one by its title")
    _ = empty.imageView
    check(empty.forFirstBaselineLayout === empty.imageView, "or by its image view once that was asked for")
    let configured = UIButton(configuration: .plain())
    check(configured.forFirstBaselineLayout === configured, "one with a configuration by itself")
}

@MainActor
private func testMargins() {
    let stack = UIStackView()
    check(stack.layoutMargins == .zero && stack.directionalLayoutMargins == .zero, "a stack view has no margins")
    stack.layoutMargins = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    check(stack.layoutMargins == UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4), "until it is given some")
    let relative = UIStackView(arrangedSubviews: [UIView()])
    relative.frame = CGRect(x: 0, y: 0, width: 100, height: 40)
    relative.isLayoutMarginsRelativeArrangement = true
    relative.layoutIfNeeded()
    check(relative.arrangedSubviews[0].frame == CGRect(x: 0, y: 0, width: 100, height: 40), "arranging by the margins of a new one leaves none: \(relative.arrangedSubviews[0].frame)")
    let calendar = UICalendarView()
    check(calendar.layoutMargins == UIEdgeInsets(top: 16, left: 8, bottom: 16, right: 8) && calendar.preservesSuperviewLayoutMargins, "a calendar's margins")
    check(UIDatePicker().preservesSuperviewLayoutMargins && !UIView().preservesSuperviewLayoutMargins && !UICollectionViewCell().preservesSuperviewLayoutMargins, "which views keep to the margins around them")

    let outer = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    outer.layoutMargins = UIEdgeInsets(top: 40, left: 40, bottom: 40, right: 40)
    outer.insetsLayoutMarginsFromSafeArea = false
    func guide(_ view: UIView) -> CGRect {
        outer.addSubview(view)
        view.frame = outer.bounds
        // The system makes the guide first as it would be without the margins around the view.
        _ = view.layoutMarginsGuide
        view.layoutIfNeeded()
        return view.layoutMarginsGuide.layoutFrame
    }
    let cells: [(UIView, UIView)] = [UITableViewCell(), UITableViewCell()].map { ($0, $0.contentView) } + [UICollectionViewListCell()].map { ($0, $0.contentView) }
        + [UITableViewHeaderFooterView(reuseIdentifier: nil)].map { ($0, $0.contentView) }
    for (cell, content) in cells {
        check(cell.preservesSuperviewLayoutMargins && content.preservesSuperviewLayoutMargins, "\(type(of: cell)) and its content keep to the margins around it")
    }
    check(guide(UICollectionViewListCell()) == CGRect(x: 40, y: 8, width: 220, height: 284), "on the left and the right only: \(guide(UICollectionViewListCell()))")
    let whole = UIView()
    whole.preservesSuperviewLayoutMargins = true
    check(guide(whole) == CGRect(x: 40, y: 40, width: 220, height: 220), "a view told to keep to them does on every side: \(guide(whole))")
    let cell = UITableViewCell()
    cell.preservesSuperviewLayoutMargins = false
    check(!cell.preservesSuperviewLayoutMargins, "a cell can be told not to")
    let copy = readBack(UICollectionViewListCell())
    check(copy?.preservesSuperviewLayoutMargins == true && copy.map(guide) == CGRect(x: 40, y: 8, width: 220, height: 284), "a cell read back keeps to the same sides")
}

@MainActor
private func testLargeContent() {
    let image = UIImage(systemName: "star")!
    let button = UIButton(type: .system)
    check(button.scalesLargeContentImage && UIImageView().scalesLargeContentImage && !UILabel().scalesLargeContentImage, "buttons and image views scale the large image")
    button.scalesLargeContentImage = false
    check(!button.scalesLargeContentImage, "unless told not to")
    button.setTitle("Title", for: .normal)
    button.setImage(image, for: .normal)
    check(button.largeContentTitle == "Title" && button.largeContentImage === image, "a button's large content is what it shows")
    let other = UIImage(systemName: "heart")!
    var configuration = UIButton.Configuration.plain()
    configuration.title = "T"
    configuration.image = other
    let configured = UIButton(configuration: configuration)
    check(configured.largeContentTitle == "T" && configured.largeContentImage == other, "a configured button's is its configuration's")
    configured.setTitle("S", for: .normal)
    configured.setImage(image, for: .normal)
    check(configured.largeContentTitle == "T" && configured.largeContentImage == other, "before the title and image of its state")
    configured.configuration = nil
    check(configured.largeContentTitle == "S" && configured.largeContentImage === image, "which are left without one")
    configuration.attributedTitle = AttributedString("A")
    configured.configuration = configuration
    check(configured.largeContentTitle == "A", "an attributed title counts")
    let attributed = UIButton(type: .custom)
    attributed.setAttributedTitle(NSAttributedString(string: "B"), for: .normal)
    check(attributed.largeContentTitle == "B", "a state's as well")
    check(UIImageView(image: image).largeContentImage === image && UIImageView(image: image).largeContentTitle == nil, "and an image view's")
    let label = UILabel(), field = UITextField(), text = UITextView()
    check(label.largeContentTitle == nil && field.largeContentTitle == nil && text.largeContentTitle == "", "no text, no title, but for a text view's empty one")
    label.text = "L"
    field.text = "F"
    text.text = "V"
    check(label.largeContentTitle == "L" && field.largeContentTitle == "F" && text.largeContentTitle == "V", "a text is its own title")
    label.largeContentTitle = "Other"
    check(label.largeContentTitle == "Other", "unless another is set")
}

@MainActor
private func testSliderKeys() {
    final class Listener: NSObject {
        var heard = 0
        @objc func hear() { heard += 1 }
    }
    let slider = UISlider(), listener = Listener()
    slider.maximumValue = 50
    slider.addTarget(listener, action: #selector(Listener.hear), for: .valueChanged)
    let inputs: [String?] = [UIKeyCommand.inputRightArrow, UIKeyCommand.inputLeftArrow, UIKeyCommand.inputUpArrow, UIKeyCommand.inputDownArrow]
    check(slider.keyCommands?.map(\.input) == inputs, "a slider has the arrow keys")
    let values = (slider.keyCommands ?? []).map { command -> Float in
        slider.value = 20
        slider.perform(command.action, with: command)
        return slider.value
    }
    check(values == [22.5, 17.5, 22.5, 17.5] && listener.heard == 4, "each moves it a twentieth: \(values)")
    slider.value = 50
    if let right = slider.keyCommands?.first { slider.perform(right.action, with: right) }
    check(slider.value == 50 && listener.heard == 4, "but not past the end")
}

@MainActor
private func testOtherDefaults() {
    check(UISlider().isSymbolAnimationEnabled && UITextField().isSymbolAnimationEnabled && !UIButton().isSymbolAnimationEnabled, "which controls animate symbols")
    check(readBack(UISlider())?.isSymbolAnimationEnabled == true && readBack(UITextField())?.isSymbolAnimationEnabled == true, "also when read back")
    check(UISearchTextField().adjustsFontForContentSizeCategory && !UITextField().adjustsFontForContentSizeCategory, "a search field's font follows the person's size")
    let toggle = UISwitch()
    check(toggle.tintColor == nil, "a switch has no tint")
    toggle.tintColor = .red
    check(toggle.tintColor == .red && readBack(toggle)?.tintColor == .red, "until it is given one")
    toggle.tintColor = nil
    check(toggle.tintColor == nil, "and again when that is taken away")
    let inside = UIView()
    toggle.addSubview(inside)
    check(inside.tintColor != nil, "a view in it has one all the same")

    let label = UILabel()
    check(label.contentMode == .left && label.lineBreakStrategy == .standard, "a label's content stays on the left, with the standard line breaks")
    check(readBack(label)?.lineBreakStrategy == .standard && readBack(label)?.contentMode == .left, "also when read back")
    label.lineBreakStrategy = []
    check(readBack(label)?.lineBreakStrategy == [], "a label without a strategy keeps none")

    check(UITableView().numberOfSections == 1 && UITableView().numberOfRows(inSection: 0) == 0, "a table without a data source has one empty section")
    let made = madeWithInit(UITableViewRowAction.self)
    check(made.backgroundColor == nil, "a row action made without a style has no color")
    check(UITableViewRowAction(style: .default, title: nil) { _, _ in }.backgroundColor == .systemRed
          && UITableViewRowAction(style: .normal, title: nil) { _, _ in }.backgroundColor == .systemGray3, "one with a style has its color")
    let paste = UIPasteControl(configuration: UIPasteControl.Configuration())
    check(paste.allControlEvents == [] && paste.allTargets.isEmpty, "a paste control has no target of its own")

    let web = (NSClassFromString("UIWebView") as? UIView.Type)?.init(frame: .zero)
    check(web?.isTransparentFocusItem == false, "a web view is not transparent to focus")

    let formatting = UITextView().value(forKey: "textFormattingConfiguration") as? NSObject
    check(formatting != nil, "a text view has a formatting configuration")
    let plain = UITextView()
    plain.setValue(nil, forKey: "textFormattingConfiguration")
    check(plain.value(forKey: "textFormattingConfiguration") == nil, "which can be taken away")
}
