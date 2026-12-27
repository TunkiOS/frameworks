import Foundation

// The focus update contexts a table or collection view hands its delegate,
// which add the index paths of the rows or items focus moves between to the
// items of a plain context. Both paths are nil until the view that makes the
// context fills them in.

@objc @implementation
extension UITableViewFocusUpdateContext {
    @nonobjc final var previousPath: NSIndexPath?
    @nonobjc final var nextPath: NSIndexPath?

    /// The index path of the row that held focus; nil when focus was elsewhere.
    @objc var previouslyFocusedIndexPath: IndexPath? { previousPath as IndexPath? }
    /// The index path of the row that is to hold focus; nil when focus moves elsewhere.
    @objc var nextFocusedIndexPath: IndexPath? { nextPath as IndexPath? }
}

@objc @implementation
extension UICollectionViewFocusUpdateContext {
    @nonobjc final var previousPath: NSIndexPath?
    @nonobjc final var nextPath: NSIndexPath?

    /// The index path of the item that held focus; nil when focus was elsewhere.
    @objc var previouslyFocusedIndexPath: IndexPath? { previousPath as IndexPath? }
    /// The index path of the item that is to hold focus; nil when focus moves elsewhere.
    @objc var nextFocusedIndexPath: IndexPath? { nextPath as IndexPath? }
}
