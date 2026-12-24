import UIKit

// The SDK marks the string constants it declares inside main-actor classes as
// nonisolated, so code away from the main actor reads them without awaiting
// it.

/// A settings URL string and two user-info keys, each a constant of a class
/// on the main actor: the application, the responder and the text field.
///
/// The file is also typechecked in the Swift 6 language mode, where this
/// nonisolated asynchronous function compiles only if none of the constants
/// is isolated to the main actor. It has to be asynchronous for that: in one
/// that is not, Swift only warns about a main-actor constant of an imported
/// class. Notification names are left out, since Swift says nothing about
/// them with or without the SDK's mark.
nonisolated func constantsAwayFromMainActor() async -> [String] {
    [UIApplication.openSettingsURLString, UIResponder.keyboardFrameEndUserInfoKey,
     UITextField.didEndEditingReasonUserInfoKey]
}
