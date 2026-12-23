#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

// This class are declared without lightweight generics: Swift then imports them as the non-generic
// `…Reference` classes that the Swift overlay's generic types wrap. The generics would change only
// what Swift sees, not the classes or their methods.

/// The items of one section as a tree: root items, each with children that show while it is expanded.
/// An item appears once in the tree. Naming an item the snapshot lacks, or adding one it has,
/// raises NSInternalInconsistencyException.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos)
NS_SWIFT_NAME(NSDiffableDataSourceSectionSnapshotReference)
@interface NSDiffableDataSourceSectionSnapshot<ItemIdentifierType> : NSObject <NSCopying>

/// An empty snapshot.
- (instancetype)init;
/// Adds root items at the end.
- (void)appendItems:(NSArray<ItemIdentifierType> *)items;
/// Adds items at the end of a parent's children, or of the roots for nil.
- (void)appendItems:(NSArray<ItemIdentifierType> *)items intoParentItem:(nullable ItemIdentifierType)parentItem;
/// Puts items just before an item, under its parent.
- (void)insertItems:(NSArray<ItemIdentifierType> *)items beforeItem:(ItemIdentifierType)beforeIdentifier;
/// Puts items just after an item, under its parent.
- (void)insertItems:(NSArray<ItemIdentifierType> *)items afterItem:(ItemIdentifierType)afterIdentifier;
/// Takes items out with their children; ones the snapshot lacks are passed over.
- (void)deleteItems:(NSArray<ItemIdentifierType> *)items;
/// Takes every item out.
- (void)deleteAllItems;
/// Expands items, showing their children.
- (void)expandItems:(NSArray<ItemIdentifierType> *)items;
/// Collapses items, hiding their children.
- (void)collapseItems:(NSArray<ItemIdentifierType> *)items;
/// Replaces a parent's children with another snapshot's roots and their children.
- (void)replaceChildrenOfParentItem:(ItemIdentifierType)parentItem withSnapshot:(NSDiffableDataSourceSectionSnapshot<ItemIdentifierType> *)snapshot;
/// Puts another snapshot's items just before an item.
- (void)insertSnapshot:(NSDiffableDataSourceSectionSnapshot<ItemIdentifierType> *)snapshot beforeItem:(ItemIdentifierType)item;
/// Whether an item is expanded.
- (BOOL)isExpanded:(ItemIdentifierType)item;
/// Whether an item shows: every parent above it is expanded.
- (BOOL)isVisible:(ItemIdentifierType)item;
/// Whether the snapshot has an item.
- (BOOL)containsItem:(ItemIdentifierType)item;
/// How deep an item is; 0 for a root.
- (NSInteger)levelOfItem:(ItemIdentifierType)item;
/// Where an item is among all items, or NSNotFound.
- (NSInteger)indexOfItem:(ItemIdentifierType)item;
/// An item's parent, or nil for a root.
- (nullable ItemIdentifierType)parentOfChildItem:(ItemIdentifierType)childItem;
/// A snapshot of a parent's children.
- (NSDiffableDataSourceSectionSnapshot<ItemIdentifierType> *)snapshotOfParentItem:(ItemIdentifierType)parentItem;
/// A snapshot of a parent's children, under the parent when asked.
- (NSDiffableDataSourceSectionSnapshot<ItemIdentifierType> *)snapshotOfParentItem:(ItemIdentifierType)parentItem includingParentItem:(BOOL)includingParentItem;
/// Every item, each followed by its children.
@property (nonatomic, readonly, strong) NSArray<ItemIdentifierType> *items;
/// The root items.
@property (nonatomic, readonly, strong) NSArray<ItemIdentifierType> *rootItems;
/// The items that show.
@property (nonatomic, readonly, strong) NSArray<ItemIdentifierType> *visibleItems;
/// The expanded items.
- (NSArray<ItemIdentifierType> *)expandedItems;
/// A text picture of the tree, an item a line, indented by level.
- (NSString *)visualDescription;

@end

/// Putting a snapshot after an item, which answers an item. It is declared apart from the
/// class so that its implementation can answer nil, as the system's does.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos)
@interface NSDiffableDataSourceSectionSnapshot<ItemIdentifierType> (NSDiffableDataSourceSectionSnapshotInsertion)
/// Puts another snapshot's items just after an item, and its descendants, under the item's parent.
/// The answer is nil when the snapshot is empty or nothing follows the item and its descendants;
/// otherwise the item itself when it has no children, and what follows its descendants when it has.
- (ItemIdentifierType)insertSnapshot:(NSDiffableDataSourceSectionSnapshot<ItemIdentifierType> *)snapshot afterItem:(ItemIdentifierType)item;
@end

NS_ASSUME_NONNULL_END
