import Foundation
import UIKit

// Members a subclass, or the mutable traits protocol, declares again or adds in
// Objective-C. Expected values were recorded from the system's UIKit on Mac
// Catalyst 27.0; the same program runs against it.

/// A trait collection made through the Objective-C `traitCollectionWithTraits:`, whose block is
/// given the `UIMutableTraits` object itself.
@available(iOS 26.0, *)
private func collection(_ mutations: @escaping @convention(block) (NSObject) -> Void) -> UITraitCollection {
    typealias Make = @convention(c) (AnyClass, Selector, @convention(block) (NSObject) -> Void) -> UITraitCollection
    let selector = NSSelectorFromString("traitCollectionWithTraits:")
    let make = unsafeBitCast(class_getMethodImplementation(object_getClass(UITraitCollection.self), selector), to: Make.self)
    return make(UITraitCollection.self, selector, mutations)
}

@available(iOS 26.0, *)
private func runMutableBarTraitTests() {
    var answers: [Bool] = [], defaults: [Int] = [], readBack: [Int] = []
    let made = collection { traits in
        answers = ["setTabAccessoryEnvironment:", "tabAccessoryEnvironment",
                   "setSplitViewControllerLayoutEnvironment:", "splitViewControllerLayoutEnvironment"]
            .map { traits.responds(to: NSSelectorFromString($0)) }
        defaults = ["tabAccessoryEnvironment", "splitViewControllerLayoutEnvironment"].map { (traits.value(forKey: $0) as? Int) ?? -1 }
        traits.setValue(UITabAccessory.Environment.regular.rawValue, forKey: "tabAccessoryEnvironment")
        traits.setValue(UISplitViewController.LayoutEnvironment.expanded.rawValue, forKey: "splitViewControllerLayoutEnvironment")
        readBack = ["tabAccessoryEnvironment", "splitViewControllerLayoutEnvironment"].map { (traits.value(forKey: $0) as? Int) ?? -1 }
    }
    check(answers == [true, true, true, true], "the mutable traits read and write the bar environments: \(answers)")
    check(defaults == [0, 0], "both start unspecified: \(defaults)")
    check(readBack == [2, 1], "and keep what is set: \(readBack)")
    check(made.tabAccessoryEnvironment == .regular && made.splitViewControllerLayoutEnvironment == .expanded,
          "the collection made has them")
}

@MainActor private func runRedeclaredViewMemberTests() {
    let bar = UISearchBar(frame: CGRect(x: 0, y: 0, width: 300, height: 44))
    check(bar.inputAssistantItem === bar.searchTextField.inputAssistantItem, "a search bar shares its field's assistant item")
    check(bar.inputAssistantItem === bar.inputAssistantItem, "the same one each time")
    bar.tintColor = .red
    check(bar.tintColor == .red && bar.searchTextField.tintColor == .red, "a search bar's tint reaches its field")
    bar.tintColor = nil
    check(bar.tintColor != nil, "and nil returns to the inherited tint")

    let label = UILabel()
    check(!label.isUserInteractionEnabled, "a label takes no touches at first")
    label.isUserInteractionEnabled = true
    check(label.isUserInteractionEnabled, "until it is allowed to")

    final class PickerDelegate: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate, UIVideoEditorControllerDelegate {}
    let delegate = PickerDelegate()
    let picker = UIImagePickerController()
    picker.delegate = delegate
    check(picker.delegate === delegate, "an image picker keeps its delegate")
    let editor = UIVideoEditorController()
    editor.delegate = delegate
    check(editor.delegate === delegate, "a video editor keeps its delegate")
}

func runRedeclaredMemberTests() {
    if #available(iOS 26.0, *) { runMutableBarTraitTests() }
    MainActor.assumeIsolated { runRedeclaredViewMemberTests() }
}
