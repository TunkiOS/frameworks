# CollectionViewCore

The collection classes AppKit and UIKit share, in one framework under both.
On the system neither AppKit's nor UIKit's own binary has the classes a
compositional layout is described with, or the snapshot of a diffable data
source: they are CollectionViewCore's, a private framework that AppKit and
UIKitCore re-export. This framework is that layer here, beside
[UIFoundation](../UIFoundation/README.md), so that a process with this
repository's AppKit and UIKit both loaded holds one implementation of each
class.

It is a clean-room implementation in Objective-C (`Sources`), with headers
of its own (`include/CollectionViewCore`): the snapshot is a generic class,
which an implementation in Swift cannot declare, and the layout classes are
values with nothing to compute. CollectionViewCore has no public header and
no documentation. What is taken from the system is its name, its install
name (`/System/Library/PrivateFrameworks/CollectionViewCore.framework/Versions/A/CollectionViewCore`)
and the classes it exports, read from the SDK's `.tbd` stubs; the classes
themselves are public API of AppKit and UIKit, written from their
documentation, the SDK's headers and observation through that public API.

## What is in it

| Class | Notes |
|---|---|
| `NSCollectionLayoutDimension`, `NSCollectionLayoutSize` | the five kinds of dimension, equality by value |
| `NSCollectionLayoutSpacing`, `NSCollectionLayoutEdgeSpacing`, `NSCollectionLayoutAnchor` | fixed and flexible spacing, sides that may be nil, anchors with an offset in points or as a fraction |
| `NSCollectionLayoutItem`, `NSCollectionLayoutGroupCustomItem` | size, insets, edge spacing, supplementary items |
| `NSCollectionLayoutGroup` | rows, columns, counted and repeated items, custom groups, spacing between items, a description in text |
| `NSCollectionLayoutSupplementaryItem`, `NSCollectionLayoutBoundarySupplementaryItem`, `NSCollectionLayoutDecorationItem` | anchors, alignment and offset, pinning, backgrounds |
| `NSCollectionLayoutSection` | insets and what they are measured from, spacing, scrolling across, boundary items, backgrounds, the handler for visible items |
| `UICollectionLayoutSectionOrthogonalScrollingProperties` | the rate of slowing down and the bounce of a section that scrolls across |
| `NSDiffableDataSourceSnapshot` | sections and items by identifier, inserting, moving and deleting, the marks of what to reload and reconfigure |

These hold what a layout or a data source is told; laying out and applying
are AppKit's and UIKit's (`NSCollectionViewCompositionalLayout`,
`UICollectionViewCompositionalLayout` and the diffable data sources), over
each one's own model.

The same program tests this framework and the system's
(`Scripts/test-shared-framework.sh CollectionViewCore`, as a macOS and as a
Mac Catalyst program, the system's reached through AppKit and through
UIKit), so every behavior the tests pin is one the system has on macOS 27.0
and Mac Catalyst 27.0. The classes behaved the same on both. Among what the
tests pin: every object is equal to another by its values, an item to
anything of its own level (a plain item finds a group or a boundary item of
its size equal, which do not find it equal back); items, groups and sections
copy what they are given where the system does (a size, edge spacing, a
group's items, a section's backgrounds) and keep the object where it does
(supplementary and boundary items); a snapshot moves an item it already has
instead of refusing it, raises `NSInternalInconsistencyException` for
anything named twice or missing, and keeps its marks when what they name is
deleted.

## How AppKit and UIKit use it

Both list it in `Dependencies` and `Reexports`, as they do UIFoundation.
Neither imports this framework's headers. Each declares the classes in its
own public headers, with its own enumerations, and this framework's headers
declare the union of their members with plain integers, so all three agree
on every selector and type encoding (`Scripts/check-shared-class-headers.py`
compares them). AppKit's headers do not declare what the SDK gives UIKit
alone (the estimate siblings share, repeated items, what insets are measured
from, the scrolling properties, reconfiguring); the classes have it for both.

What a framework needs beyond the public members goes through selectors
named `_compat…`, declared in its own header:

- `-[NSCollectionLayoutGroup _compatArrangement]`, `_compatCount`,
  `_compatCountKind` and `_compatItemProvider`: how a group was made.
- `-[NSCollectionLayoutSection _compatGroup]`: the group a section repeats.

UIKit's list sections (`+[NSCollectionLayoutSection
sectionWithListConfiguration:layoutEnvironment:]`) and its Swift snapshot
types stay UIKit's, written over these classes' public members.

## Not here yet

- `-[NSCollectionLayoutGroup visualDescription]` gives an outline in text,
  one line to an item. The system draws boxes; its text is not reproduced.
- The system's classes hash by identity and these by value; neither is
  documented.
- The three `UICollectionLayoutSectionOrthogonalScrollingDecelerationRate…`
  constants, which the system's CollectionViewCore exports, are UIKit's here
  (`UIKit.tbd` lists them too, and AppKit has no use for them).
- The system records a mark for an item that `reconfigureItemsWithIdentifiers:`
  refuses as missing; here a refused request changes nothing.
- As with UIFoundation, in a test process on a Mac the system's
  CollectionViewCore is loaded as well, by the system frameworks this
  repository's link, and the Objective-C runtime then names both for each
  class.
