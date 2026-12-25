import Foundation
import UIKit

// The formatting panel on a platform whose SDK leaves it out. The SDK makes UITextFormattingViewController,
// its component, configuration, style and descriptor classes and a text view's configuration of the panel
// unavailable on Mac Catalyst, yet the library has them there: the classes are found by name and a text
// view answers the property's selectors. Recorded from the system's UIKit on Mac Catalyst 27.0, where this
// passes as it does against ours. Everything is reached by name, since the headers do not offer it there.
@MainActor func runTextFormattingAvailabilityTests() {
    let names = [
        "UITextFormattingViewController", "UITextFormattingViewControllerComponent",
        "UITextFormattingViewControllerComponentGroup", "UITextFormattingViewControllerConfiguration",
        "UITextFormattingViewControllerFormattingDescriptor", "UITextFormattingViewControllerFormattingStyle",
        "UITextFormattingViewControllerChangeValue",
    ]
    for name in names {
        check(NSClassFromString(name) != nil, "\(name) is in the library whatever the headers say")
    }
    check(UITextView.instancesRespond(to: NSSelectorFromString("textFormattingConfiguration")), "a text view answers textFormattingConfiguration")
    check(UITextView.instancesRespond(to: NSSelectorFromString("setTextFormattingConfiguration:")), "a text view answers setTextFormattingConfiguration:")

    runTextFormattingDescriptorTests()

    guard let configurationClass = NSClassFromString("UITextFormattingViewControllerConfiguration") as? NSObject.Type else { return }
    let view = UITextView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    let configuration = configurationClass.init()
    view.setValue(configuration, forKey: "textFormattingConfiguration")
    let kept = view.value(forKey: "textFormattingConfiguration") as? NSObject
    check(kept.map { type(of: $0) == configurationClass } == true, "a text view keeps the configuration it is given")
    view.setValue(nil, forKey: "textFormattingConfiguration")
    check(view.value(forKey: "textFormattingConfiguration") == nil, "a text view's configuration can be taken away")
}

// The Objective-C descriptor the Swift FormattingDescriptor is converted from and to. A new one has no list
// of fonts or colors (nil, not an empty list), a line height of 0 and empty sets; it keeps an empty list
// and a negative line height as given; and a copy is another object with every value. Recorded from the
// system's UIKit on Mac Catalyst 27.0. The Swift conversions themselves are not run here: the Swift type is
// unavailable on Mac Catalyst.
@MainActor func runTextFormattingDescriptorTests() {
    guard let descriptorClass = NSClassFromString("UITextFormattingViewControllerFormattingDescriptor") as? NSObject.Type else { return }
    let descriptor = descriptorClass.init()
    check(descriptor.value(forKey: "fonts") == nil, "a new descriptor has no list of fonts")
    check(descriptor.value(forKey: "textColors") == nil, "a new descriptor has no list of colors")
    check(descriptor.value(forKey: "lineHeight") as? Double == 0, "a new descriptor's line height is 0")
    check(descriptor.value(forKey: "underlinePresent") as? Bool == false, "a new descriptor has no underline")
    check(descriptor.value(forKey: "strikethroughPresent") as? Bool == false, "a new descriptor has no strikethrough")
    for key in ["textAlignments", "textLists", "highlights"] {
        check((descriptor.value(forKey: key) as? Set<String>)?.isEmpty == true, "a new descriptor's \(key) is an empty set")
    }
    check(descriptor.value(forKey: "formattingStyleKey") == nil, "a new descriptor has no style key")

    let font = UIFont.systemFont(ofSize: 12)
    descriptor.setValue([font], forKey: "fonts")
    descriptor.setValue([UIColor.red], forKey: "textColors")
    descriptor.setValue(14.0, forKey: "lineHeight")
    descriptor.setValue(true, forKey: "underlinePresent")
    descriptor.setValue(true, forKey: "strikethroughPresent")
    descriptor.setValue(Set(["UITextFormattingViewControllerTextAlignmentLeft", "UITextFormattingViewControllerTextAlignmentCenter"]), forKey: "textAlignments")
    descriptor.setValue(Set(["UITextFormattingViewControllerTextListDisc"]), forKey: "textLists")
    descriptor.setValue(Set(["UITextFormattingViewControllerHighlightDefault"]), forKey: "highlights")
    descriptor.setValue("title", forKey: "formattingStyleKey")
    guard let copy = descriptor.copy() as? NSObject else {
        check(false, "a descriptor can be copied")
        return
    }
    check(copy !== descriptor && type(of: copy) == descriptorClass, "a descriptor's copy is another descriptor")
    check(copy.value(forKey: "fonts") as? [UIFont] == [font], "a copy keeps the fonts")
    check(copy.value(forKey: "textColors") as? [UIColor] == [UIColor.red], "a copy keeps the colors")
    check(copy.value(forKey: "lineHeight") as? Double == 14, "a copy keeps the line height")
    check(copy.value(forKey: "underlinePresent") as? Bool == true, "a copy keeps the underline")
    check(copy.value(forKey: "strikethroughPresent") as? Bool == true, "a copy keeps the strikethrough")
    check(copy.value(forKey: "textAlignments") as? Set<String> == ["UITextFormattingViewControllerTextAlignmentLeft", "UITextFormattingViewControllerTextAlignmentCenter"], "a copy keeps the alignments")
    check(copy.value(forKey: "textLists") as? Set<String> == ["UITextFormattingViewControllerTextListDisc"], "a copy keeps the lists")
    check(copy.value(forKey: "highlights") as? Set<String> == ["UITextFormattingViewControllerHighlightDefault"], "a copy keeps the highlights")
    check(copy.value(forKey: "formattingStyleKey") as? String == "title", "a copy keeps the style key")

    descriptor.setValue([UIFont](), forKey: "fonts")
    check((descriptor.value(forKey: "fonts") as? [UIFont])?.isEmpty == true, "an empty list of fonts stays an empty list")
    descriptor.setValue(-3.0, forKey: "lineHeight")
    check(descriptor.value(forKey: "lineHeight") as? Double == -3, "a negative line height is kept as given")
    check(copy.value(forKey: "lineHeight") as? Double == 14, "a copy does not follow the descriptor it was made from")
}
