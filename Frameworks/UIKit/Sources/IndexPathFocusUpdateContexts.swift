import Foundation

// The focus update contexts a table or collection view hands its delegate,
// which add the index paths of the rows or items focus moves between to the
// items of a plain context. Both paths are nil until the view that makes the
// context fills them in.

@objc @implementation
extension UITableViewFocusUpdateContext {
    /// Raises: only the view makes its contexts.
    /// QUIRK: NSInternalInconsistencyException; observed on Mac Catalyst 27.0, pinned by runMadeRaiseTests.
    @objc override init() {
        super.init()
        if !(self is any MadeByOwner) {
            raiseForInit("UITableViewFocusUpdateContext", .internalInconsistencyException, use: "the context a table view gives its delegate")
        }
    }

    @nonobjc final var previousPath: NSIndexPath?
    @nonobjc final var nextPath: NSIndexPath?

    /// The index path of the row that held focus; nil when focus was elsewhere.
    @objc var previouslyFocusedIndexPath: IndexPath? { previousPath as IndexPath? }
    /// The index path of the row that is to hold focus; nil when focus moves elsewhere.
    @objc var nextFocusedIndexPath: IndexPath? { nextPath as IndexPath? }
}

@objc @implementation
extension UICollectionViewFocusUpdateContext {
    /// Raises: only the view makes its contexts.
    /// QUIRK: NSInternalInconsistencyException; observed on Mac Catalyst 27.0, pinned by runMadeRaiseTests.
    @objc override init() {
        super.init()
        if !(self is any MadeByOwner) {
            raiseForInit("UICollectionViewFocusUpdateContext", .internalInconsistencyException, use: "the context a collection view gives its delegate")
        }
    }

    @nonobjc final var previousPath: NSIndexPath?
    @nonobjc final var nextPath: NSIndexPath?

    /// The index path of the item that held focus; nil when focus was elsewhere.
    @objc var previouslyFocusedIndexPath: IndexPath? { previousPath as IndexPath? }
    /// The index path of the item that is to hold focus; nil when focus moves elsewhere.
    @objc var nextFocusedIndexPath: IndexPath? { nextPath as IndexPath? }
}

/// Makes the contexts of table views.
final class OwnedTableFocusContext: UITableViewFocusUpdateContext, MadeByOwner {
    /// A context with nothing in it, for the view to fill in.
    static func make() -> UITableViewFocusUpdateContext { handOver(OwnedTableFocusContext(), as: UITableViewFocusUpdateContext.self) }
}

/// Makes the contexts of collection views.
final class OwnedCollectionFocusContext: UICollectionViewFocusUpdateContext, MadeByOwner {
    /// A context with nothing in it, for the view to fill in.
    static func make() -> UICollectionViewFocusUpdateContext { handOver(OwnedCollectionFocusContext(), as: UICollectionViewFocusUpdateContext.self) }
}
