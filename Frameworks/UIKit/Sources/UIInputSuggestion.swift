import Foundation

// Suggestions are made by the system's keyboard, which is not here; a bare
// suggestion holds nothing.

@objc @implementation
extension UIInputSuggestion {
}

@objc @implementation
extension UISmartReplySuggestion {
    @nonobjc final var reply: String?

    @objc var smartReply: String! { reply }
}
