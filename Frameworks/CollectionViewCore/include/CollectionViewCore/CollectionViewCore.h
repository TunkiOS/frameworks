#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

// The collection classes AppKit and UIKit share: the parts a compositional
// layout is described with, and the snapshot of a diffable data source.
// Programs see them through those two frameworks' headers, which declare
// them with each framework's own types; these headers are what this
// framework's implementation is written against, and no program includes
// them. Enumerations and option sets are given by their numbers.

#import <CollectionViewCore/NSCollectionLayout.h>
#import <CollectionViewCore/NSDiffableDataSourceSnapshot.h>
