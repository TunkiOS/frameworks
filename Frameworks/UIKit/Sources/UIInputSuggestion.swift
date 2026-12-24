import Foundation

// A photo search suggestion is made by the system's keyboard, which is not
// here, so it has no values. Its superclasses are in UIInputSuggestion.m.

@objc @implementation
@available(iOS 27.0, *)
@available(macCatalyst, unavailable)
extension UIPhotoSearchSuggestion {
    @objc var whoValues: [String] { [] }
    @objc var whatValues: [String] { [] }
    @objc var whereValues: [String] { [] }
    @objc var whenValues: [String] { [] }
}
