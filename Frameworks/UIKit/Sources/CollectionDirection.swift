import UIKitPrivate
import Foundation
import CoreGraphics

// A collection view whose content runs from right to left. Its layout may leave that to the view, which then counts from its
// right edge; a flow layout turns its own frames around instead, unless it asks for the same.

extension UICollectionView {
    /// Whether the layout's frames are counted from the right edge.
    ///
    /// QUIRK: they are where the layout flips in the opposite direction to the one it was written for; a compositional
    /// layout always does, although it says it does not. Observed on Mac Catalyst 27.0, pinned by runMirroredCollectionTests.
    @nonobjc var countsFromRight: Bool {
        let layout = collectionViewLayout
        guard layout is UICollectionViewCompositionalLayout || layout.layoutState.flips else { return false }
        return effectiveUserInterfaceLayoutDirection != layout.layoutState.direction
    }

    /// Has the layer count from its right edge when the layout's frames do.
    ///
    /// QUIRK: the frames, the content offset and the bounds of the system's view read as in a view that runs from left to
    /// right, and only what is shown, and what is converted to other views, is turned around: its layer has the property
    /// `flipsHorizontalAxis` set, which the runtime lists and no header declares. Observed on Mac Catalyst 27.0, pinned by
    /// runMirroredCollectionTests.
    @nonobjc func turnCoordinates() {
        let turned = countsFromRight
        guard collection.countsFromRight != turned else { return }
        collection.countsFromRight = turned
        layer.setValue(turned, forKey: "flipsHorizontalAxis")
        for view in collection.shownElements { turn(view) }
    }

    /// Mirrors an element within itself when the view is mirrored, so that it reads as ever in its mirrored place.
    ///
    /// QUIRK: other views put into the collection view are left mirrored, as the system leaves them. The system also keeps the
    /// view turned when its direction goes back to left to right, with its cells unturned and so showing mirrored text; here
    /// both go back. Observed on Mac Catalyst 27.0, pinned by runMirroredCollectionTests.
    @nonobjc func turn(_ element: UIView) {
        let turned = collection.countsFromRight
        if element.layer.value(forKey: "flipsHorizontalAxis") as? Bool != turned { element.layer.setValue(turned, forKey: "flipsHorizontalAxis") }
    }

    /// Shows the right end of a flow layout that runs across from right to left and turned its own frames around, as the view
    /// is laid out for the first time.
    @nonobjc func startAtLeadingEdge() {
        guard !collection.hasStarted, bounds.width > 0, contentSize.width > 0 else { return }
        collection.hasStarted = true
        guard let layout = collectionViewLayout as? UICollectionViewFlowLayout, layout.flow.mirrors, layout.flow.scrollDirection == .horizontal
        else { return }
        contentOffset.x = contentSize.width + adjustedContentInset.right - bounds.width
    }
}
