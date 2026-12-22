// The reasons UIKit's nib and storyboard loading raises with. Programs
// see them in crash reports and in exceptions they catch.

/// The exception reasons of nibs, storyboards and segues.
///
/// QUIRK: the wording of each is the system's; observed by making each
/// fail on Mac Catalyst 27.0, pinned by `nibMessages`.
public enum NibMessages {
    /// A nib that was not found was instantiated (NSInternalInconsistencyException).
    public static func missingNib(name: String, bundle: String) -> String {
        "Could not load NIB in bundle: '\(bundle)' with name '\(name)'"
    }

    /// No storyboard of the name (NSInvalidArgumentException).
    public static func missingStoryboard(name: String, bundle: String) -> String {
        "Could not find a storyboard named '\(name)' in bundle \(bundle)"
    }

    /// No controller of the identifier in a storyboard (NSInvalidArgumentException).
    public static func missingController(storyboard: String, identifier: String) -> String {
        "Storyboard (\(storyboard)) doesn't contain a view controller with identifier '\(identifier)'"
    }

    /// No segue of the identifier from a controller (NSInvalidArgumentException).
    public static func missingSegue(receiver: String, identifier: String) -> String {
        "Receiver (\(receiver)) has no segue with identifier '\(identifier)'"
    }

    /// A segue with no handler and no -perform of its own was performed
    /// (NSInternalInconsistencyException).
    public static func unperformableSegue(identifier: String?) -> String {
        "Could not perform segue with identifier '\(identifier ?? "(null)")'. A segue must either have a performHandler or it must override -perform."
    }

    /// A storyboard's creator block returned a controller it did not
    /// decode (NSInternalInconsistencyException).
    public static let undecodedController = "Custom instantiated view controller must call -[super initWithCoder:]"
}
