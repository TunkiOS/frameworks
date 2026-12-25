// The formatting panel's values as the iPhoneOS SDK declares them, and its absence from Mac Catalyst. A
// style's key, title and attributes and the two user-info keys of UIApplication.CategoryDefaultError are
// constants: assigning to one is refused as to a `let`, not as to a property with a getter alone. The
// descriptor's values are read and written. On Mac Catalyst the SDK makes the panel, its component
// classes, their types and keys, and a text view's configuration of it unavailable, and so do this
// repository's headers. Type-checked against the SDK's UIKit and this repository's.
import UIKit

#if targetEnvironment(macCatalyst)
// Swift names the panel's types inside the panel's class, so it reports the class for each of them, and a
// key as well.
func textFormattingLeftOutOfMacCatalyst() {
    _ = UITextFormattingViewController.self // expected-catalyst-error {{'UITextFormattingViewController' is unavailable in Mac Catalyst}}
    _ = UITextFormattingViewController.Component.self // expected-catalyst-error {{'UITextFormattingViewController' is unavailable in Mac Catalyst}}
    _ = UITextFormattingViewController.ComponentKey.fontSize // expected-catalyst-error {{'UITextFormattingViewController' is unavailable in Mac Catalyst}} expected-catalyst-error {{'fontSize' is unavailable in Mac Catalyst}}
}

@MainActor func textFormattingConfigurationLeftOutOfMacCatalyst(_ view: UITextView) {
    _ = view.textFormattingConfiguration // expected-catalyst-error {{'textFormattingConfiguration' is unavailable in Mac Catalyst}}
}
#else
@available(iOS 18.2, *)
func textFormattingConstants() {
    var style = UITextFormattingViewController.FormattingStyle(styleKey: "title", title: "Title", attributes: AttributeContainer())
    let key: String = style.styleKey
    let title: LocalizedStringResource = style.title
    let attributes: AttributeContainer = style.attributes
    _ = (key, title, attributes)
    style.styleKey = "body" // expected-ios-error {{cannot assign to property: 'styleKey' is a 'let' constant}}
    style.title = "Body" // expected-ios-error {{cannot assign to property: 'title' is a 'let' constant}}
    style.attributes = AttributeContainer() // expected-ios-error {{cannot assign to property: 'attributes' is a 'let' constant}}
    let retry: String = UIApplication.CategoryDefaultError.retryAvailableDateErrorKey
    let last: String = UIApplication.CategoryDefaultError.statusLastProvidedDateErrorKey
    _ = (retry, last)
    UIApplication.CategoryDefaultError.retryAvailableDateErrorKey = "" // expected-ios-error {{cannot assign to property: 'retryAvailableDateErrorKey' is a 'let' constant}}
    UIApplication.CategoryDefaultError.statusLastProvidedDateErrorKey = "" // expected-ios-error {{cannot assign to property: 'statusLastProvidedDateErrorKey' is a 'let' constant}}
}

@available(iOS 18.0, *)
func textFormattingDescriptorValues() {
    var descriptor = UITextFormattingViewController.FormattingDescriptor()
    descriptor.fonts = [UIFont.systemFont(ofSize: 12)]
    descriptor.textColors = [UIColor.red]
    descriptor.lineHeight = 14
    descriptor.underlinePresent = true
    descriptor.strikethroughPresent = true
    descriptor.textAlignments = [.left, .center]
    descriptor.textLists = [.disc]
    descriptor.highlights = [.default]
    descriptor.formattingStyleKey = "title"
    let fonts: [UIFont] = descriptor.fonts
    let colors: [UIColor] = descriptor.textColors
    let height: Double? = descriptor.lineHeight
    let flags: (Bool, Bool) = (descriptor.underlinePresent, descriptor.strikethroughPresent)
    let alignments: Set<UITextFormattingViewController.TextAlignment> = descriptor.textAlignments
    let lists: Set<UITextFormattingViewController.TextList> = descriptor.textLists
    let highlights: Set<UITextFormattingViewController.Highlight> = descriptor.highlights
    let styleKey: String? = descriptor.formattingStyleKey
    _ = (fonts, colors, height, flags, alignments, lists, highlights, styleKey)
}
#endif
