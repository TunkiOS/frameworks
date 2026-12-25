import Foundation
import ObjectiveC
import CollectionViewCore

/// The classes this framework holds for AppKit and UIKit.
let heldClasses = [
    "NSCollectionLayoutAnchor", "NSCollectionLayoutBoundarySupplementaryItem", "NSCollectionLayoutDecorationItem", "NSCollectionLayoutDimension",
    "NSCollectionLayoutEdgeSpacing", "NSCollectionLayoutGroup", "NSCollectionLayoutGroupCustomItem", "NSCollectionLayoutItem",
    "NSCollectionLayoutSection", "NSCollectionLayoutSize", "NSCollectionLayoutSpacing", "NSCollectionLayoutSupplementaryItem",
    "NSDiffableDataSourceSnapshot", "UICollectionLayoutSectionOrthogonalScrollingProperties",
]

/// Each class is found by name, and the image it comes from is a CollectionViewCore, as the system's does
/// (see UIFoundation's SystemSharedClassImages.m for the system's).
func runSharedClassImageTests() {
    for name in heldClasses {
        guard let type = NSClassFromString(name), let image = class_getImageName(type).map({ String(cString: $0) }) else {
            check(false, "\(name) is a class of the process")
            continue
        }
        check(image.hasSuffix("/CollectionViewCore.framework/CollectionViewCore") || image.hasSuffix("/CollectionViewCore.framework/Versions/A/CollectionViewCore"),
              "\(name) comes from CollectionViewCore, not \(image)")
    }
}
