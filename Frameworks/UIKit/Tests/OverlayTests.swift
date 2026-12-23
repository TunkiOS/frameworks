import Foundation
import UIKit

// UIKit's Swift API. Expected values were recorded from the system's library
// on Mac Catalyst (Darwin 27.0); the same program runs against it.

private func json<T: Encodable>(_ value: T) -> String {
    String(decoding: try! JSONEncoder().encode(value), as: UTF8.self)
}

private func runOverlayGeometryTests() {
    let insets = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    let boxed = insets as NSValue
    check(String(cString: boxed.objCType) == "{UIEdgeInsets=dddd}", "insets box with their encoding")
    check(boxed as? UIEdgeInsets == insets, "and come back out")
    check(String(cString: (NSDirectionalEdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4) as NSValue).objCType)
          == "{NSDirectionalEdgeInsets=dddd}", "directional insets box")
    check(String(cString: (UIOffset(horizontal: 1, vertical: 2) as NSValue).objCType) == "{UIOffset=dd}", "offsets box")
    check(NSValue(range: NSRange(location: 0, length: 1)) as? UIEdgeInsets == nil, "a box of another type does not bridge")
    check(json(insets) == "[1,2,3,4]", "insets encode as a list")
    check(json(NSDirectionalEdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4)) == "[1,2,3,4]", "directional insets too")
    check(json(UIOffset(horizontal: 1, vertical: 2)) == "[1,2]" && json(UIFloatRange(minimum: 1, maximum: 2)) == "[1,2]",
          "offsets and ranges too")
    check(try! JSONDecoder().decode(UIEdgeInsets.self, from: Data("[1,2,3,4]".utf8)) == insets, "and decode")
    check(UIFloatRange(minimum: .nan, maximum: 1) != UIFloatRange(minimum: .nan, maximum: 1), "NaN ranges are unequal")
}

private struct OverlayCountTrait: UITraitDefinition { static let defaultValue = 5 }
private struct OverlayNamedTrait: UITraitDefinition {
    static let defaultValue: String? = nil
    static let name = "Named"
}

private func traitRecord<T: UITraitDefinition>(_ trait: T.Type) -> String {
    "\(T.name)|\(T.identifier)|\(T.affectsColorAppearance)|\(T._defaultValueRepresentsUnspecified)|\(T._isPrivate)"
}

@available(iOS 17.0, *)
private func runOverlayTraitTests() {
    check(traitRecord(UITraitUserInterfaceStyle.self) == "UserInterfaceStyle|UITraitUserInterfaceStyle|true|true|false",
          "the interface style trait")
    check(UITraitUserInterfaceStyle.defaultValue == .unspecified, "defaults to unspecified")
    check(traitRecord(UITraitDisplayScale.self) == "DisplayScale|UITraitDisplayScale|false|true|false"
          && UITraitDisplayScale.defaultValue == 0, "the display scale trait")
    check(traitRecord(UITraitLayoutDirection.self) == "LayoutDirection|UITraitLayoutDirection|false|true|false"
          && UITraitLayoutDirection.defaultValue.rawValue == -1, "the layout direction trait")
    check(UITraitPreferredContentSizeCategory.defaultValue.rawValue == "_UICTContentSizeCategoryUnspecified",
          "content size defaults to unspecified")
    check(traitRecord(UITraitUserInterfaceIdiom.self) == "UserInterfaceIdiom|UITraitUserInterfaceIdiom|true|true|false",
          "the idiom trait")
    check(traitRecord(UITraitTypesettingLanguage.self) == "TypesettingLanguage|UITraitTypesettingLanguage|false|true|false"
          && UITraitTypesettingLanguage.defaultValue == nil, "the typesetting language trait")
    check(traitRecord(OverlayCountTrait.self) == "OverlayCountTrait||false|false|false", "a trait of our own")
    check(traitRecord(OverlayNamedTrait.self) == "Named||false|true|false", "a named, optional trait of our own")
    check(UITraitTypesettingLanguage._customRawValue(for: Locale.Language(identifier: "zh-Hans-CN")) == "zh",
          "a language stores as its code")
    check(UITraitTypesettingLanguage._customRawValue(for: nil) == nil, "no language stores as nothing")
    check(UITraitTypesettingLanguage._value(from: "en-US") == .some(Locale.Language(identifier: "en-US")),
          "a code reads back as a language")
    check(UITraitTypesettingLanguage._value(from: nil) == nil, "nothing reads back as no value")
}

@available(iOS 17.0, *)
@MainActor private func runOverlayTraitOverrideTests() {
    let view = UIView()
    var overrides = view.traitOverrides
    check(!overrides.contains(UITraitUserInterfaceStyle.self), "a new view overrides nothing")
    check(overrides.description.hasSuffix("no overrides>"), "and says so")
    overrides.userInterfaceStyle = .dark
    check(overrides.contains(UITraitUserInterfaceStyle.self) && overrides.userInterfaceStyle == .dark, "an override is kept")
    overrides.remove(UITraitUserInterfaceStyle.self)
    check(!overrides.contains(UITraitUserInterfaceStyle.self), "and removed")
    overrides.userInterfaceStyle = .unspecified
    check(overrides.contains(UITraitUserInterfaceStyle.self), "an unspecified value is still an override")
    overrides.remove(OverlayCountTrait.self)
    overrides[OverlayCountTrait.self] = 10
    check(overrides[OverlayCountTrait.self] == 10 && !overrides.contains(OverlayNamedTrait.self), "a trait of our own")
    check(Array(overrides.customMirror.children).isEmpty, "the mirror has no children")
    view.traitOverrides = overrides
    check(view.traitOverrides[OverlayCountTrait.self] == 10, "the view keeps what it is given")
    let copy = view.traitOverrides
    view.traitOverrides.remove(OverlayCountTrait.self)
    check(copy.contains(OverlayCountTrait.self) && !view.traitOverrides.contains(OverlayCountTrait.self),
          "overrides are a value")
}

@available(iOS 26.0, *)
@MainActor private func runOverlayMessageTests() {
    let screen = UIScreen.main
    let frame = CGRect(x: 1, y: 2, width: 3, height: 4)
    check(UIResponder.KeyboardWillShowMessage.name.rawValue == "UIKeyboardWillShowNotification", "a message's name")
    check(UIAccessibility.VoiceOverStatusDidChangeMessage.name.rawValue == "UIAccessibilityVoiceOverTouchStatusChanged",
          "names follow the notifications, old ones included")
    let keyboard = UIResponder.KeyboardWillShowMessage(beginFrame: frame, endFrame: frame, animationDuration: 0.25,
                                                       animationCurve: .easeIn, isLocal: true, screen: screen)
    let posted = UIResponder.KeyboardWillShowMessage.makeNotification(keyboard)
    check(posted.name == UIResponder.KeyboardWillShowMessage.name && posted.object as? UIScreen === screen,
          "a keyboard notification is about the screen")
    check(posted.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect == frame
          && posted.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double == 0.25
          && posted.userInfo?[UIResponder.keyboardIsLocalUserInfoKey] as? Bool == true, "and carries the fields")
    check(posted.userInfo?[UIResponder.keyboardAnimationCurveUserInfoKey] is UIView.AnimationCurve,
          "the curve is written as the enumeration")
    check(UIResponder.KeyboardWillShowMessage.makeMessage(posted) == nil, "which is not read back")
    var info: [AnyHashable: Any] = [
        UIResponder.keyboardFrameBeginUserInfoKey: frame,
        UIResponder.keyboardFrameEndUserInfoKey: frame,
        UIResponder.keyboardAnimationDurationUserInfoKey: NSNumber(value: 0.25),
        UIResponder.keyboardAnimationCurveUserInfoKey: NSNumber(value: 7),
        UIResponder.keyboardIsLocalUserInfoKey: NSNumber(value: true),
    ]
    let read = UIResponder.KeyboardWillShowMessage.makeMessage(
        Notification(name: UIResponder.keyboardWillShowNotification, object: screen, userInfo: info))
    check(read?.endFrame == frame && read?.animationCurve.rawValue == 7 && read?.isLocal == true,
          "a keyboard notification as the system posts it is read")
    check(UIResponder.KeyboardWillShowMessage.makeMessage(
        Notification(name: UIResponder.keyboardDidShowNotification, object: screen, userInfo: info)) != nil,
          "whatever its name")
    check(UIResponder.KeyboardWillShowMessage.makeMessage(
        Notification(name: UIResponder.keyboardWillShowNotification, object: nil, userInfo: info)) == nil,
          "but not without the screen")
    info[UIResponder.keyboardIsLocalUserInfoKey] = nil
    check(UIResponder.KeyboardWillShowMessage.makeMessage(
        Notification(name: UIResponder.keyboardWillShowNotification, object: screen, userInfo: info)) == nil,
          "nor with a field missing")

    let field = UITextField()
    check(UITextField.TextDidChangeMessage.makeMessage(Notification(name: UITextField.textDidChangeNotification, object: field))?
            .textField === field, "a text field message reads its field")
    check(UITextField.TextDidChangeMessage.makeMessage(Notification(name: UITextField.textDidChangeNotification, object: UIView())) == nil,
          "and wants a text field")
    let changed = UITextField.TextDidChangeMessage.makeNotification(.init(textField: field))
    check(changed.object as? UITextField === field && changed.userInfo == nil, "is written about the field alone")
    let ended = UITextField.TextDidEndEditingMessage.makeNotification(.init(reason: .committed, textField: field))
    check(UITextField.TextDidEndEditingMessage.makeMessage(ended)?.reason == .committed, "an end reason goes both ways")
    check(UITextField.TextDidEndEditingMessage.makeMessage(
        Notification(name: UITextField.textDidEndEditingNotification, object: field, userInfo: [:]))?.reason == nil,
          "and may be missing")

    check(UIPasteboard.ChangedMessage.makeMessage(Notification(name: UIPasteboard.changedNotification, object: nil, userInfo: [
        UIPasteboard.changedTypesAddedUserInfoKey: ["a"], UIPasteboard.changedTypesRemovedUserInfoKey: [String]()]))?
            .typesAdded == ["a"], "pasteboard changes")
    check(UIPasteboard.ChangedMessage.makeMessage(Notification(name: UIPasteboard.changedNotification, object: nil, userInfo: [
        UIPasteboard.changedTypesAddedUserInfoKey: ["a"]])) == nil, "need both lists")

    let focused = UIAccessibility.ElementFocusedMessage.makeMessage(Notification(name: UIAccessibility.elementFocusedNotification, object: nil))
    check(focused?.element is NSNull, "a focus message with no element holds NSNull")
    let announced = UIAccessibility.AnnouncementDidFinishMessage.makeNotification(.init(announcement: "hi", wasSuccessful: true))
    check(UIAccessibility.AnnouncementDidFinishMessage.makeMessage(announced)?.announcement == "hi", "announcements go both ways")

    let size = UIContentSizeCategory.DidChangeMessage.makeNotification(.init(contentSize: "L", screen: screen))
    check(size.object as? UIScreen === screen && size.userInfo?[UIContentSizeCategory.newValueUserInfoKey] as? String == "L",
          "a content size change")
    check(UIApplication.DidBecomeActiveMessage.makeMessage(Notification(name: UIApplication.willTerminateNotification)) != nil,
          "a message with no fields reads any notification")
    let active = UIApplication.DidBecomeActiveMessage.makeNotification(UIApplication.DidBecomeActiveMessage())
    check(active.name == UIApplication.didBecomeActiveNotification && active.object == nil && active.userInfo == nil,
          "and writes a bare one")
}

private func runOverlayValueTests() {
    var path = IndexPath(row: 3, section: 2)
    check(Array(path) == [2, 3] && path.row == 3 && path.item == 3 && path.section == 2, "a row's path is section, row")
    path.row = 9
    path.section = 5
    check(Array(path) == [5, 9], "and its parts can be set")
    check(Array(IndexPath(item: 4, section: 7)) == [7, 4], "an item's path is section, item")
    check(UILayoutPriority(750) + 1 == UILayoutPriority(751), "priorities add their raw values")
    check(UILayoutPriority(10) - UILayoutPriority(4) == 6 && UILayoutPriority(1) < UILayoutPriority(2),
          "subtract and compare by them")
    var level = UIWindow.Level(rawValue: 0)
    level += 5
    level -= 2
    check(level.rawValue == 3 && (3 + UIWindow.Level(rawValue: 2000)).rawValue == 2003, "window levels too")
}

@available(iOS 26.0, *)
@MainActor private func runOverlayBadgeTests() {
    check(UIBarButtonItem.Badge.count(3).stringValue == "3" && UIBarButtonItem.Badge.string("x").stringValue == "x"
          && UIBarButtonItem.Badge.indicator().stringValue == nil, "a badge's text")
    check(UIBarButtonItem.Badge.count(1500).stringValue == 1500.formatted(), "counts are formatted for the locale")
    let plain = UIBarButtonItem.Badge.count(3)
    check(plain.foregroundColor == nil && plain.backgroundColor == nil && plain.font == nil, "badges start with the system's style")
    check(plain == .count(3) && plain != .string("3") && UIBarButtonItem.Badge.indicator() != .string(""),
          "badges are equal when they show the same thing")
    var red = UIBarButtonItem.Badge.count(1)
    red.foregroundColor = .red
    var alsoRed = UIBarButtonItem.Badge.count(1)
    alsoRed.foregroundColor = UIColor(red: 1, green: 0, blue: 0, alpha: 1)
    check(red != .count(1) && red == alsoRed, "in equal colors")
}

private func rgba(_ color: UIColor?) -> [CGFloat] {
    guard let color else { return [] }
    var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
    color.getRed(&r, green: &g, blue: &b, alpha: &a)
    return [r, g, b, a].map { ($0 * 1000).rounded() / 1000 }
}

/// A trait collection for configuration states, which only carry it. The
/// collection is allocated and not initialized: the initializer is not written
/// here yet, and the states never ask it for a trait.
private let placeholderTraits: UITraitCollection = {
    let allocated = (UITraitCollection.self as AnyObject).perform(NSSelectorFromString("alloc"))!
    return allocated.takeRetainedValue() as! UITraitCollection
}()

@available(iOS 18.0, *)
private func runOverlayListContentTests() {
    let cell = UIListContentConfiguration.cell()
    check(cell.directionalLayoutMargins == NSDirectionalEdgeInsets(top: 15, leading: 16, bottom: 15, trailing: 8)
          && cell.imageToTextPadding == 16 && cell.textToSecondaryTextVerticalPadding == 4
          && !cell.prefersSideBySideTextAndSecondaryText && cell.alpha == 1, "a cell's layout")
    check(cell.textProperties.font.pointSize == 17 && cell.secondaryTextProperties.font.pointSize == 15, "a cell's fonts")
    check(rgba(cell.textProperties.color) == [0, 0, 0, 0.847] && rgba(cell.secondaryTextProperties.color) == [0, 0, 0, 0.498],
          "a cell's colors")
    check(cell.textProperties.numberOfLines == 0 && cell.textProperties.lineBreakMode == .byTruncatingTail
          && cell.textProperties.adjustsFontForContentSizeCategory && cell.textProperties.alignment == .natural,
          "a cell's text layout")
    check(UIListContentConfiguration.subtitleCell().textToSecondaryTextVerticalPadding == 0, "a subtitle cell stacks closer")
    check(UIListContentConfiguration.valueCell().prefersSideBySideTextAndSecondaryText
          && UIListContentConfiguration.valueCell().secondaryTextProperties.font.pointSize == 17, "a value cell")
    let header = UIListContentConfiguration.header()
    check(header.directionalLayoutMargins == NSDirectionalEdgeInsets(top: 10, leading: 8, bottom: 10, trailing: 8)
          && header.textProperties.font.pointSize == 17 && rgba(header.textProperties.color) == [0, 0, 0, 0.498]
          && !header.textProperties.showsExpansionTextWhenTruncated, "a header")
    let footer = UIListContentConfiguration.footer()
    check(footer.directionalLayoutMargins == NSDirectionalEdgeInsets(top: 8, leading: 8, bottom: 6, trailing: 8)
          && footer.textProperties.font.pointSize == 13, "a footer")
    let sidebar = UIListContentConfiguration.accompaniedSidebarCell()
    check(sidebar.imageToTextPadding == 10 && sidebar.textProperties.numberOfLines == 1
          && sidebar.textProperties.adjustsFontSizeToFitWidth && sidebar.textProperties.minimumScaleFactor == 0.9
          && sidebar.secondaryTextProperties.font.pointSize == 13, "a sidebar cell")
    check(UIListContentConfiguration.accompaniedSidebarSubtitleCell().directionalLayoutMargins.top == 4, "a sidebar subtitle cell")
    check(UIListContentConfiguration.ImageProperties.standardDimension == -.greatestFiniteMagnitude, "the standard image dimension")
    check(cell.imageProperties.tintColor == nil && cell.imageProperties.cornerRadius == 0 && cell.imageProperties.maximumSize == .zero,
          "an image's defaults")

    var named = cell
    named.text = "a"
    check(named != cell && named.text == "a" && cell.text == nil, "configurations are values")
    named.attributedText = NSAttributedString(string: "b")
    check(named.text == nil, "an attributed text replaces the text")
    named.text = "c"
    check(named.attributedText == nil, "and the other way round")
    var red = cell
    red.textProperties.color = .red
    check(red != cell, "colors count in equality")

    var state = UICellConfigurationState(traitCollection: placeholderTraits)
    check(cell.updated(for: state) == cell, "a plain state changes nothing")
    state.isSelected = true
    state.isHighlighted = true
    check(cell.updated(for: state) == cell, "nor does selection")
    state = UICellConfigurationState(traitCollection: placeholderTraits)
    state.isDisabled = true
    let disabled = cell.updated(for: state)
    check(rgba(disabled.textProperties.color) == [0, 0, 0, 0.259] && rgba(disabled.secondaryTextProperties.color) == [0, 0, 0, 0.098]
          && rgba(disabled.imageProperties.tintColor) == [0, 0, 0, 0.259], "a disabled cell dims its colors")
    check(rgba(red.updated(for: state).textProperties.color) == [1, 0, 0, 1], "but not colors the program set")
    check(rgba(header.updated(for: state).imageProperties.tintColor) == [0, 0, 0, 0.259]
          && header.updated(for: state).textProperties == header.textProperties, "a disabled header dims its image")
    check(sidebar.updated(for: state).alpha == 0.5, "a disabled sidebar row fades")
}

@available(iOS 15.0, *)
private func runOverlayConfigurationStateTests() {
    var state = UICellConfigurationState(traitCollection: placeholderTraits)
    check(!state.isDisabled && !state.isSelected && !state.isEditing && !state.isPinned
          && state.cellDragState == .none && state.cellDropState == .none, "a new cell state sets nothing")
    let key = UIConfigurationStateCustomKey("custom")
    check(state[key] == nil, "nor any custom value")
    state[key] = 3
    check(state[key] == AnyHashable(3), "custom values are kept")
    var other = UICellConfigurationState(traitCollection: placeholderTraits)
    check(state != other, "and count in equality")
    other[key] = 3
    check(state == other, "states with the same values are equal")
    var view = UIViewConfigurationState(traitCollection: placeholderTraits)
    view.isFocused = true
    check(view.isFocused && view != UIViewConfigurationState(traitCollection: placeholderTraits), "view states")
}

@available(iOS 18.0, *)
private func runOverlayBackgroundTests() {
    let clear = UIBackgroundConfiguration.clear()
    check(rgba(clear.backgroundColor) == [0, 0, 0, 0] && clear.cornerRadius == 0 && rgba(clear.strokeColor) == [0, 0, 0, 0]
          && clear.strokeWidth == 0 && clear.backgroundColorTransformer == nil && clear.customView == nil
          && clear.imageContentMode == .scaleToFill && clear.edgesAddingLayoutMarginsToBackgroundInsets.rawValue == 0,
          "a clear background")
    check(clear.shadowProperties.opacity == 0 && rgba(clear.shadowProperties.color) == [0, 0, 0, 1]
          && clear.shadowProperties.path == nil, "no shadow to start with")
    check(rgba(UIBackgroundConfiguration.listCell().backgroundColor) == [1, 1, 1, 1], "a list cell is white")
    check(rgba(UIBackgroundConfiguration.listHeader().backgroundColor) == [0, 0, 0, 0], "a list header is clear")
    let sidebar = UIBackgroundConfiguration.listAccompaniedSidebarCell()
    check(sidebar.cornerRadius == 26 && rgba(sidebar.backgroundColor) == [0, 0, 0, 0], "a sidebar cell is clear and rounded")
    check(UIBackgroundConfiguration.listGroupedHeaderFooter().cornerRadius == 26, "a grouped header is rounded")
    check(UIBackgroundConfiguration.clear() == .clear() && UIBackgroundConfiguration.clear() != .listHeader(), "styles count in equality")

    var changed = UIBackgroundConfiguration.listCell()
    let original = changed
    changed.cornerRadius = 5
    check(original.cornerRadius == 0 && changed.cornerRadius == 5 && changed != original, "backgrounds are values")
    var tinted = UIBackgroundConfiguration.clear()
    tinted.backgroundColor = nil
    check(rgba(tinted.resolvedBackgroundColor(for: .red)) == [1, 0, 0, 1], "no color resolves to the tint")
    tinted.backgroundColorTransformer = UIConfigurationColorTransformer { $0.withAlphaComponent(0.5) }
    check(rgba(tinted.resolvedBackgroundColor(for: .red)) == [1, 0, 0, 0.5], "a transformer changes the color")
    let copy = tinted
    check(copy == tinted, "a copied transformer is the same")
    var other = tinted
    other.backgroundColorTransformer = UIConfigurationColorTransformer { $0 }
    check(other != tinted, "a new transformer is not")

    func state(_ change: (inout UICellConfigurationState) -> Void) -> UICellConfigurationState {
        var state = UICellConfigurationState(traitCollection: placeholderTraits)
        change(&state)
        return state
    }
    let cell = UIBackgroundConfiguration.listCell()
    check(cell.updated(for: state { _ in }) == cell, "a plain state changes nothing")
    check(cell.updated(for: state { $0.isHighlighted = true }) == cell && cell.updated(for: state { $0.isDisabled = true }) == cell,
          "nor do highlighting and disabling a cell")
    check(rgba(cell.updated(for: state { $0.isSelected = true }).backgroundColor) == [0.863, 0.863, 0.863, 1], "a selected cell is gray")
    check(rgba(UIBackgroundConfiguration.listGroupedCell().updated(for: state { $0.isSelected = true }).backgroundColor) == [1, 1, 1, 1],
          "but a grouped one stays white")
    let swiped = cell.updated(for: state { $0.isSwiped = true })
    check(rgba(swiped.backgroundColor) == [0.898, 0.898, 0.918, 1] && swiped.cornerRadius == 26, "a swiped cell")
    check(swiped.updated(for: state { _ in }) == cell, "updates start from the style")
    let focused = cell.updated(for: state { $0.isFocused = true; $0.isSelected = true })
    check(focused.backgroundColor == nil && rgba(focused.resolvedBackgroundColor(for: .red)) == [1, 0, 0, 0.12], "focus shows the tint faintly")
    check(focused == cell.updated(for: state { $0.isFocused = true }), "focus wins over selection")
    check(rgba(cell.updated(for: state { $0.isReordering = true }).backgroundColor) == [1, 1, 1, 0.8], "a cell being moved")
    var red = cell
    red.backgroundColor = .red
    red.cornerRadius = 4
    let redSwiped = red.updated(for: state { $0.isSwiped = true; $0.isSelected = true })
    check(rgba(redSwiped.backgroundColor) == [1, 0, 0, 1] && redSwiped.cornerRadius == 4, "values the program set stay")

    let selectedSidebar = sidebar.updated(for: state { $0.isSelected = true })
    check(rgba(selectedSidebar.backgroundColor) == [0.455, 0.455, 0.502, 0.08], "a selected sidebar cell")
    check(rgba(sidebar.updated(for: state { $0.isSelected = true; $0.isDisabled = true }).resolvedBackgroundColor(for: .blue))
          == [0.455, 0.455, 0.502, 0.04], "a disabled sidebar cell halves its opacity")
    check(rgba(sidebar.updated(for: state { $0.isSelected = true; $0.isHighlighted = true }).resolvedBackgroundColor(for: .blue))
          == [0.455, 0.455, 0.502, 0.024], "a highlighted one keeps 30%")
    let selectedFocused = sidebar.updated(for: state { $0.isSelected = true; $0.isFocused = true })
    check(selectedFocused.backgroundColor == nil && selectedFocused.backgroundColorTransformer == nil, "a selected, focused one shows the tint")
    let header = UIBackgroundConfiguration.listHeader()
    check(header.updated(for: state { $0.isSelected = true; $0.isFocused = true; $0.isSwiped = true }) == header, "headers never change")
    check(UIBackgroundConfiguration.listGroupedHeaderFooter().updated(for: state { $0.isFocused = true }).backgroundColor == nil,
          "except a grouped one, under focus")
}

@available(iOS 16.0, *)
private final class OverlayRenameDelegate: UINavigationItemRenameDelegate {
    func navigationItem(_: UINavigationItem, didEndRenamingWith title: String) {}
}

@available(iOS 16.0, *)
@MainActor private func runOverlayRenameDelegateTests() {
    let item = UINavigationItem(title: "Document")
    check(item.renameDelegate == nil, "a navigation item has no rename delegate")
    let delegate = OverlayRenameDelegate()
    item.renameDelegate = delegate
    check(item.renameDelegate === delegate, "the rename delegate is kept")
    item.renameDelegate = nil
    check(item.renameDelegate == nil, "and can be cleared")
}

// Members UIKit exports but its interface leaves out, reached by their symbols.
extension UIListContentConfiguration {
    @_silgen_name("$s5UIKit26UIListContentConfigurationV14_minimumHeight3for12CoreGraphics7CGFloatVSo17UITraitCollectionC_tF")
    fileprivate func exportedMinimumHeight(for traitCollection: UITraitCollection) -> CGFloat
}
extension UICollectionLayoutListConfiguration {
    fileprivate var exportedCornerRadius: CGFloat? {
        @_silgen_name("$s5UIKit35UICollectionLayoutListConfigurationV13_cornerRadius12CoreGraphics7CGFloatVSgvg") get
        @_silgen_name("$s5UIKit35UICollectionLayoutListConfigurationV13_cornerRadius12CoreGraphics7CGFloatVSgvs") set
    }
    fileprivate var exportedCompactSectionSpacing: Bool {
        @_silgen_name("$s5UIKit35UICollectionLayoutListConfigurationV25_hasCompactSectionSpacingSbvg") get
        @_silgen_name("$s5UIKit35UICollectionLayoutListConfigurationV25_hasCompactSectionSpacingSbvs") set
    }
    fileprivate var exportedWillBeginSwipingHandler: (() -> Void)? {
        @_silgen_name("$s5UIKit35UICollectionLayoutListConfigurationV24_willBeginSwipingHandleryycSgvg") get
        @_silgen_name("$s5UIKit35UICollectionLayoutListConfigurationV24_willBeginSwipingHandleryycSgvs") set
    }
    fileprivate var exportedDidEndSwipingHandler: (() -> Void)? {
        @_silgen_name("$s5UIKit35UICollectionLayoutListConfigurationV21_didEndSwipingHandleryycSgvg") get
        @_silgen_name("$s5UIKit35UICollectionLayoutListConfigurationV21_didEndSwipingHandleryycSgvs") set
    }
}

// Recorded on Mac Catalyst 27.0 by calling the system's members with chosen values.
@available(iOS 18.0, *)
@MainActor private func runOverlayMinimumHeightTests() {
    let idioms: [UIUserInterfaceIdiom] = [.phone, .mac, .tv, .carPlay, .pad, .unspecified]
    func heights(_ configuration: UIListContentConfiguration) -> [CGFloat] {
        idioms.map { configuration.exportedMinimumHeight(for: UITraitCollection(userInterfaceIdiom: $0)) }
    }
    #if targetEnvironment(macCatalyst)
    let cell: [CGFloat] = [52, 24, 22, 44, 40.04, 40.04], sidebar: [CGFloat] = [44, 24, 22, 44, 33.88, 33.88]
    #else
    let cell: [CGFloat] = [52, 24, 22, 44, 52, 52], sidebar: [CGFloat] = [44, 24, 22, 44, 44, 44]
    #endif
    for (name, configuration) in [("cell", UIListContentConfiguration.cell()), ("subtitle cell", .subtitleCell()), ("value cell", .valueCell())] {
        check(heights(configuration).elementsEqual(cell) { abs($0 - $1) < 0.001 }, "a \(name) keeps a row's height: \(heights(configuration))")
    }
    for (name, configuration) in [("sidebar cell", UIListContentConfiguration.sidebarCell()), ("sidebar subtitle cell", .sidebarSubtitleCell()),
                                  ("accompanied sidebar cell", .accompaniedSidebarCell()), ("sidebar header", .sidebarHeader())] {
        check(heights(configuration).elementsEqual(sidebar) { abs($0 - $1) < 0.001 }, "a \(name) keeps a sidebar row's height: \(heights(configuration))")
    }
    for (name, configuration) in [("header", UIListContentConfiguration.header()), ("footer", .footer()), ("plain header", .plainHeader()),
                                  ("grouped footer", .groupedFooter()), ("prominent header", .prominentInsetGroupedHeader())] {
        check(heights(configuration).allSatisfy { $0 == 0 }, "a \(name) keeps no height")
    }
    var full = UIListContentConfiguration.cell()
    full.text = String(repeating: "Long text ", count: 40)
    full.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 40, leading: 40, bottom: 40, trailing: 40)
    let large = UITraitCollection(traitsFrom: [UITraitCollection(userInterfaceIdiom: .phone),
                                               UITraitCollection(preferredContentSizeCategory: .accessibilityExtraExtraExtraLarge)])
    check(full.exportedMinimumHeight(for: large) == 52, "neither content, margins nor text size change it")
}

@available(iOS 18.0, *)
private func runOverlayListConfigurationPrivateTests() {
    for appearance in [UICollectionLayoutListConfiguration.Appearance.plain, .grouped, .insetGrouped, .sidebar, .sidebarPlain] {
        let fresh = UICollectionLayoutListConfiguration(appearance: appearance)
        check(fresh.exportedCornerRadius == nil && !fresh.exportedCompactSectionSpacing
              && fresh.exportedWillBeginSwipingHandler == nil && fresh.exportedDidEndSwipingHandler == nil,
              "a list configuration starts with no corner radius, spacing or swipe handlers (\(appearance))")
    }
    var list = UICollectionLayoutListConfiguration(appearance: .insetGrouped)
    for value: CGFloat in [5, 0, .infinity] {
        list.exportedCornerRadius = value
        check(list.exportedCornerRadius == value, "a corner radius of \(value) is kept")
    }
    list.exportedCornerRadius = .nan
    check(list.exportedCornerRadius?.isNaN == true, "so is a NaN corner radius")
    list.exportedCornerRadius = -3
    check(list.exportedCornerRadius == nil, "a negative corner radius clears it")
    list.exportedCornerRadius = 4
    list.exportedCornerRadius = nil
    check(list.exportedCornerRadius == nil, "nil clears it")
    list.exportedCompactSectionSpacing = true
    check(list.exportedCompactSectionSpacing, "compact section spacing is kept")

    var calls: [String] = []
    list.exportedWillBeginSwipingHandler = { calls.append("begin") }
    list.exportedDidEndSwipingHandler = { calls.append("end") }
    list.exportedWillBeginSwipingHandler?()
    list.exportedDidEndSwipingHandler?()
    check(calls == ["begin", "end"], "the swipe handlers are kept and can be called")

    list.exportedCornerRadius = 4
    var copy = list
    copy.exportedCornerRadius = 9
    copy.exportedCompactSectionSpacing = false
    copy.exportedWillBeginSwipingHandler = nil
    check(list.exportedCornerRadius == 4 && list.exportedCompactSectionSpacing && list.exportedWillBeginSwipingHandler != nil
          && copy.exportedCornerRadius == 9 && !copy.exportedCompactSectionSpacing && copy.exportedWillBeginSwipingHandler == nil,
          "a copy changes on its own")
}

func runOverlayTests() {
    runOverlayGeometryTests()
    runOverlayValueTests()
    if #available(iOS 18.0, *) {
        runOverlayListContentTests()
        runOverlayConfigurationStateTests()
        runOverlayBackgroundTests()
        MainActor.assumeIsolated { runOverlayRenameDelegateTests() }
        MainActor.assumeIsolated { runOverlayMinimumHeightTests() }
        runOverlayListConfigurationPrivateTests()
    }
    if #available(iOS 17.0, *) {
        runOverlayTraitTests()
        MainActor.assumeIsolated { runOverlayTraitOverrideTests() }
    }
    if #available(iOS 26.0, *) {
        MainActor.assumeIsolated {
            runOverlayMessageTests()
            runOverlayBadgeTests()
        }
    }
}
