import Foundation
import CoreGraphics

@objc @implementation
extension UIDropProposal {
    @nonobjc final var proposedOperation: UIDropOperation = .cancel
    @nonobjc final var preciseValue = false

    /// A proposal of an operation, not precise, keeping the preview's full size.
    @objc(initWithDropOperation:) init(operation: UIDropOperation) {
        proposedOperation = operation
        super.init()
    }

    /// The operation.
    @objc var operation: UIDropOperation { proposedOperation }

    /// The getter of `precise`, under the name the header gives it.
    @objc(isPrecise) final func preciseGetter() -> Bool { preciseValue }

    /// Whether the drop needs a precise point; NO by default.
    @objc(precise) var isPrecise: Bool {
        get { preciseValue }
        set { preciseValue = newValue }
    }

    /// Whether the preview keeps its full size over the target.
    /// QUIRK: YES by default; observed reading a new UIDropProposal on Mac Catalyst 27, pinned by
    /// runDropProposalTests.
    @objc var prefersFullSizePreview = true

    /// A new proposal with the same values, of the same class.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = makeCopy()
        copy.isPrecise = isPrecise
        copy.prefersFullSizePreview = prefersFullSizePreview
        return copy
    }
}

extension UIDropProposal {
    /// A proposal of the same class and operation.
    /// QUIRK: a copy of a collection or table view proposal has no intent; observed copying proposals
    /// on Mac Catalyst 27, pinned by runDropProposalTests.
    @nonobjc func makeCopy() -> UIDropProposal {
        if self is UICollectionViewDropProposal { return UICollectionViewDropProposal(operation: operation) }
        if self is UITableViewDropProposal { return UITableViewDropProposal(operation: operation) }
        return UIDropProposal(operation: operation)
    }
}

@objc @implementation
extension UICollectionViewDropProposal {
    @nonobjc final var proposedIntent: UICollectionViewDropProposal.Intent = .unspecified

    /// A proposal of an operation and an intent.
    @objc(initWithDropOperation:intent:) init(operation: UIDropOperation, intent: UICollectionViewDropProposal.Intent) {
        proposedIntent = intent
        super.init(operation: operation)
    }

    /// A proposal of an operation, with no intent yet.
    @objc(initWithDropOperation:) override init(operation: UIDropOperation) {
        super.init(operation: operation)
    }

    /// Where the drop goes.
    @objc var intent: UICollectionViewDropProposal.Intent { proposedIntent }
}

@objc @implementation
extension UITableViewDropProposal {
    @nonobjc final var proposedIntent: UITableViewDropProposal.Intent = .unspecified

    /// A proposal of an operation and an intent.
    @objc(initWithDropOperation:intent:) init(operation: UIDropOperation, intent: UITableViewDropProposal.Intent) {
        proposedIntent = intent
        super.init(operation: operation)
    }

    /// A proposal of an operation, with no intent yet.
    @objc(initWithDropOperation:) override init(operation: UIDropOperation) {
        super.init(operation: operation)
    }

    /// Where the drop goes.
    @objc var intent: UITableViewDropProposal.Intent { proposedIntent }
}

@objc @implementation
extension UICollectionViewPlaceholder {
    @nonobjc final let insertionIndexPath: NSIndexPath
    @nonobjc final let reuseIdentifier: String

    /// A placeholder at an index path, made from cells of a reuse identifier.
    @objc(initWithInsertionIndexPath:reuseIdentifier:) init(insertionIndexPath: IndexPath, reuseIdentifier: String) {
        self.insertionIndexPath = insertionIndexPath as NSIndexPath
        self.reuseIdentifier = reuseIdentifier
        super.init()
    }

    /// A block that sets the cell up; nil by default.
    @objc var cellUpdateHandler: ((UICollectionViewCell) -> Void)?
}

@objc @implementation
extension UICollectionViewDropPlaceholder {
    /// A block that gives the drop preview's parameters; nil by default.
    @objc var previewParametersProvider: ((UICollectionViewCell) -> UIDragPreviewParameters?)?
}

@objc @implementation
extension UITableViewPlaceholder {
    @nonobjc final let insertionIndexPath: NSIndexPath
    @nonobjc final let reuseIdentifier: String
    @nonobjc final let rowHeight: CGFloat

    /// A placeholder at an index path, made from cells of a reuse identifier, of a height.
    @objc(initWithInsertionIndexPath:reuseIdentifier:rowHeight:) init(insertionIndexPath: IndexPath, reuseIdentifier: String, rowHeight: CGFloat) {
        self.insertionIndexPath = insertionIndexPath as NSIndexPath
        self.reuseIdentifier = reuseIdentifier
        self.rowHeight = rowHeight
        super.init()
    }

    /// A block that sets the cell up; nil by default.
    @objc var cellUpdateHandler: ((UITableViewCell) -> Void)?
}

@objc @implementation
extension UITableViewDropPlaceholder {
    /// A block that gives the drop preview's parameters; nil by default.
    @objc var previewParametersProvider: ((UITableViewCell) -> UIDragPreviewParameters?)?
}
