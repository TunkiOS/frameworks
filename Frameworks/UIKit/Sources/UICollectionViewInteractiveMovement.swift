import UIKitPrivate
import Foundation
import CoreGraphics

/// An item the user is moving.
struct CollectionMovement {
    var original: RowPath
    var current: RowPath
    var position: CGPoint
}

/// A change of layout the caller moves along.
final class CollectionTransition {
    let transitionLayout: UICollectionViewTransitionLayout
    let completion: UICollectionView.LayoutInteractiveTransitionCompletion?

    init(transitionLayout: UICollectionViewTransitionLayout, completion: UICollectionView.LayoutInteractiveTransitionCompletion?) {
        self.transitionLayout = transitionLayout
        self.completion = completion
    }
}

@objc(UICollectionViewInteractiveMovement) @implementation
extension UICollectionView {
    /// Starts a move when the data source moves items, allows this one, and no move is under way.
    @objc(beginInteractiveMovementForItemAtIndexPath:) func beginInteractiveMovementForItem(at indexPath: IndexPath) -> Bool {
        guard collection.movement == nil, let dataSource, dataSource.responds(to: #selector(UICollectionViewDataSource.collectionView(_:moveItemAt:to:))),
              indexPath.count >= 2, indexPath[0] < numberOfSections, indexPath[1] < numberOfItems(inSection: indexPath[0]),
              dataSource.collectionView?(self, canMoveItemAt: indexPath) ?? true
        else { return false }
        let path = RowPath(indexPath)
        let center = collectionViewLayout.layoutAttributesForItem(at: indexPath)?.center ?? .zero
        collection.movement = CollectionMovement(original: path, current: path, position: center)
        setNeedsLayout()
        return true
    }

    /// Moves the item to the point and, when the layout puts another place under it, to that place.
    @objc(updateInteractiveMovementTargetPosition:) func updateInteractiveMovementTargetPosition(_ targetPosition: CGPoint) {
        guard var movement = collection.movement else { return }
        let layout = collectionViewLayout
        let previous = movement.current
        let previousPosition = movement.position
        movement.position = targetPosition
        if var target = layout.targetIndexPath(forInteractivelyMovingItem: IndexPath(previous), withPosition: targetPosition) {
            if let delegate = collectionDelegate {
                if let asked = delegate.collectionView?(self, targetIndexPathForMoveOfItemFromOriginalIndexPath: IndexPath(movement.original),
                                                        atCurrentIndexPath: IndexPath(previous), toProposedIndexPath: target) {
                    target = asked
                } else if let asked = delegate.collectionView?(self, targetIndexPathForMoveFromItemAt: IndexPath(previous), toProposedIndexPath: target) {
                    target = asked
                }
            }
            movement.current = RowPath(target)
        }
        collection.movement = movement
        layout.invalidateLayout(with: layout.invalidationContext(forInteractivelyMovingItems: [IndexPath(movement.current)], withTargetPosition: targetPosition,
                                                                 previousIndexPaths: [IndexPath(previous)], previousPosition: previousPosition))
    }

    /// Tells the data source of the move, then shows the items again.
    @objc func endInteractiveMovement() {
        guard let movement = collection.movement else { return }
        collection.movement = nil
        let from = IndexPath(movement.original), to = IndexPath(movement.current)
        if from != to { dataSource?.collectionView?(self, moveItemAt: from, to: to) }
        let layout = collectionViewLayout
        layout.invalidateLayout(with: layout.invalidationContextForEndingInteractiveMovementOfItems(toFinalIndexPaths: [to], previousIndexPaths: [from],
                                                                                                   movementCancelled: false))
        reloadData()
    }

    /// Puts the item back where it was.
    @objc func cancelInteractiveMovement() {
        guard let movement = collection.movement else { return }
        collection.movement = nil
        let from = IndexPath(movement.original)
        let layout = collectionViewLayout
        layout.invalidateLayout(with: layout.invalidationContextForEndingInteractiveMovementOfItems(toFinalIndexPaths: [from], previousIndexPaths: [from],
                                                                                                   movementCancelled: true))
    }
}

@objc(UICollectionViewInteractiveTransition) @implementation
extension UICollectionView {
    /// Puts a transition layout, the delegate's or a plain one, between the layout and the new one.
    @objc(startInteractiveTransitionToCollectionViewLayout:completion:)
    func startInteractiveTransition(to layout: UICollectionViewLayout,
                                    completion: UICollectionView.LayoutInteractiveTransitionCompletion?) -> UICollectionViewTransitionLayout {
        let old = collectionViewLayout
        let transitionLayout = collectionDelegate?.collectionView?(self, transitionLayoutForOldLayout: old, newLayout: layout)
            ?? UICollectionViewTransitionLayout(currentLayout: old, nextLayout: layout)
        collection.interactiveTransition = CollectionTransition(transitionLayout: transitionLayout, completion: completion)
        old.prepareForTransition(to: layout)
        layout.prepareForTransition(from: old)
        adopt(transitionLayout)
        return transitionLayout
    }

    /// Takes the new layout and calls the completion with YES, YES.
    @objc func finishInteractiveTransition() {
        guard let transition = collection.interactiveTransition else { return }
        collection.interactiveTransition = nil
        endTransition(transition, on: transition.transitionLayout.nextLayout)
        transition.completion?(true, true)
    }

    /// Goes back to the old layout and calls the completion with NO, YES.
    @objc func cancelInteractiveTransition() {
        guard let transition = collection.interactiveTransition else { return }
        collection.interactiveTransition = nil
        endTransition(transition, on: transition.transitionLayout.currentLayout)
        transition.completion?(false, true)
    }
}

extension UICollectionView {
    @nonobjc func endTransition(_ transition: CollectionTransition, on layout: UICollectionViewLayout) {
        transition.transitionLayout.layoutState.collectionView = nil
        adopt(layout)
        layoutIfNeeded()
        transition.transitionLayout.currentLayout.finalizeLayoutTransition()
        transition.transitionLayout.nextLayout.finalizeLayoutTransition()
    }
}

@objc(UICollectionViewNibs) @implementation
extension UICollectionView {
    /// Registers the nib cells are loaded from; it takes the place of a registered class.
    @objc(registerNib:forCellWithReuseIdentifier:) func register(_ nib: UINib?, forCellWithReuseIdentifier identifier: String) {
        collection.cellNibs[identifier] = nib
        if nib != nil { collection.cellClasses[identifier] = nil }
    }

    /// Registers the nib supplementary views are loaded from; it takes the place of a registered class.
    @objc(registerNib:forSupplementaryViewOfKind:withReuseIdentifier:)
    func register(_ nib: UINib?, forSupplementaryViewOfKind kind: String, withReuseIdentifier identifier: String) {
        let key = ReuseKey(kind: kind, identifier: identifier)
        collection.supplementaryNibs[key] = nib
        if nib != nil { collection.supplementaryClasses[key] = nil }
    }
}

@objc(UICollectionViewPresentationValues) @implementation
extension UICollectionView {
    /// The same section: no change is waiting to be shown.
    @objc(presentationSectionIndexForDataSourceSectionIndex:) func presentationSectionIndex(forDataSourceSectionIndex dataSourceSection: Int) -> Int {
        dataSourceSection
    }

    /// The same section.
    @objc(dataSourceSectionIndexForPresentationSectionIndex:) func dataSourceSectionIndex(forPresentationSectionIndex presentationSection: Int) -> Int {
        presentationSection
    }

    /// The same index path.
    @objc(presentationIndexPathForDataSourceIndexPath:) func presentationIndexPath(forDataSourceIndexPath dataSourceIndexPath: IndexPath?) -> IndexPath? {
        dataSourceIndexPath
    }

    /// The same index path.
    @objc(dataSourceIndexPathForPresentationIndexPath:) func dataSourceIndexPath(forPresentationIndexPath presentationIndexPath: IndexPath?) -> IndexPath? {
        presentationIndexPath
    }

    /// Runs the block at once.
    @objc(performUsingPresentationValues:) func performUsingPresentationValues(_ actionsToTranslate: () -> Void) {
        actionsToTranslate()
    }
}
