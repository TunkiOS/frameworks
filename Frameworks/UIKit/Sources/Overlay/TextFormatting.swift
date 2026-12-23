import Foundation

/// Conversions between the Swift and Objective-C forms of the formatting panel's values.
@available(iOS 18.0, *)
@available(macCatalyst, unavailable)
internal enum _TextFormattingBridge {
    /// The attributes of a container as attributed string attributes.
    static func dictionary(of container: AttributeContainer) -> [NSAttributedString.Key: Any] {
        let string = NSAttributedString(AttributedString(" ", attributes: container))
        return string.attributes(at: 0, effectiveRange: nil)
    }

    /// Attributed string attributes as a container of the attributes Foundation knows.
    static func container(of attributes: [NSAttributedString.Key: Any]) -> AttributeContainer {
        let string = AttributedString(NSAttributedString(string: " ", attributes: attributes))
        return string.runs.first?.attributes ?? AttributeContainer()
    }

    /// The Objective-C form of a style.
    static func object(of style: UITextFormattingViewController.FormattingStyle) -> __UITextFormattingViewControllerFormattingStyle {
        __UITextFormattingViewControllerFormattingStyle(styleKey: style.styleKey, title: String(localized: style.title), attributes: dictionary(of: style.attributes))
    }

    /// The Swift form of a style.
    static func style(of object: __UITextFormattingViewControllerFormattingStyle) -> UITextFormattingViewController.FormattingStyle {
        UITextFormattingViewController.FormattingStyle(styleKey: object.styleKey, title: LocalizedStringResource(String.LocalizationValue(object.title)), attributes: object.attributes)
    }
}
