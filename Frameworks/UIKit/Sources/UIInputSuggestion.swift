import Foundation

// Suggestions are made by the system's keyboard, which is not here; a bare
// suggestion holds nothing, and a photo search suggestion has no values.

@objc @implementation
extension UIInputSuggestion {
}

@objc @implementation
extension UISmartReplySuggestion {
    @nonobjc final var reply: String?

    @objc var smartReply: String! { reply }
}

@objc @implementation
@available(iOS 27.0, *)
@available(macCatalyst, unavailable)
extension UIPhotoSearchSuggestion {
    @objc var whoValues: [String] { [] }
    @objc var whatValues: [String] { [] }
    @objc var whereValues: [String] { [] }
    @objc var whenValues: [String] { [] }
}
