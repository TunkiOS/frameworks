import Foundation
import UIKit

// The focus update contexts of tables and collection views. The system makes
// them only while focus moves (making one alone raises on Mac Catalyst 27.0),
// so these check what both UIKits share without one: the classes and the
// index path getters.

func runIndexPathFocusUpdateContextTests() {
    for context in [UITableViewFocusUpdateContext.self, UICollectionViewFocusUpdateContext.self] as [AnyClass] {
        check(context.superclass() == UIFocusUpdateContext.self, "\(context) is a kind of focus update context")
        for name in ["previouslyFocusedIndexPath", "nextFocusedIndexPath", "previouslyFocusedItem", "nextFocusedItem", "focusHeading"] {
            check(context.instancesRespond(to: NSSelectorFromString(name)), "\(context) answers \(name)")
        }
        check(!context.instancesRespond(to: NSSelectorFromString("setNextFocusedIndexPath:")), "\(context)'s index paths are read-only")
    }
}
