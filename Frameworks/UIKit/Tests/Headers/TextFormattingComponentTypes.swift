// The types of a formatting panel component, as the iPhoneOS SDK declares them: its key is a
// UITextFormattingViewController.ComponentKey, whose constants have short names, and its size a
// UITextFormattingViewController.ComponentSize. The SDK leaves all of them out of Mac Catalyst, so this is
// type-checked for iOS and its simulator alone, against the SDK's UIKit and this repository's.
import UIKit

#if !targetEnvironment(macCatalyst)
@available(iOS 18.0, *)
func textFormattingComponentTypes() {
    let component = UITextFormattingViewController.Component(componentKey: .fontSize, preferredSize: .mini)
    let key: UITextFormattingViewController.ComponentKey = component.componentKey
    let size: UITextFormattingViewController.ComponentSize = component.preferredSize
    _ = (key, size)
    _ = UITextFormattingViewController.Component.component(.textColor, .large)
    let keys: [UITextFormattingViewController.ComponentKey] = [
        .formattingStyles, .fontAttributes, .fontPicker, .fontSize, .fontPointSize, .textAlignment,
        .textAlignmentAndJustification, .textIndentation, .lineHeight, .listStyles, .textColor, .highlight,
        .highlightPicker,
    ]
    let sizes: [UITextFormattingViewController.ComponentSize] = [.automatic, .mini, .small, .regular, .large, .extraLarge]
    _ = (keys, sizes)
    _ = UITextFormattingViewController.ComponentKey.fontSizeComponentKey // expected-ios-error {{type 'UITextFormattingViewController.ComponentKey' has no member 'fontSizeComponentKey'}}
}
#endif
