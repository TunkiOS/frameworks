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
@interface NSDiffableDataSourceSectionSnapshot : NSObject <NSCopying>

/// An empty snapshot.
- (instancetype)init;
/// Adds root items at the end.
- (void)appendItems:(NSArray *)items;
/// Adds items at the end of a parent's children, or of the roots for nil.
- (void)appendItems:(NSArray *)items intoParentItem:(nullable id)parentItem;
/// Puts items just before an item, under its parent.
- (void)insertItems:(NSArray *)items beforeItem:(id)beforeIdentifier;
/// Puts items just after an item, under its parent.
- (void)insertItems:(NSArray *)items afterItem:(id)afterIdentifier;
/// Takes items out with their children; ones the snapshot lacks are passed over.
- (void)deleteItems:(NSArray *)items;
/// Takes every item out.
- (void)deleteAllItems;
/// Expands items, showing their children.
- (void)expandItems:(NSArray *)items;
/// Collapses items, hiding their children.
- (void)collapseItems:(NSArray *)items;
/// Replaces a parent's children with another snapshot's roots and their children.
- (void)replaceChildrenOfParentItem:(id)parentItem withSnapshot:(NSDiffableDataSourceSectionSnapshot *)snapshot;
/// Puts another snapshot's items just before an item.
- (void)insertSnapshot:(NSDiffableDataSourceSectionSnapshot *)snapshot beforeItem:(id)item;
/// Puts another snapshot's items just after an item.
- (void)insertSnapshot:(NSDiffableDataSourceSectionSnapshot *)snapshot afterItem:(id)item;
/// Whether an item is expanded.
- (BOOL)isExpanded:(id)item;
/// Whether an item shows: every parent above it is expanded.
- (BOOL)isVisible:(id)item;
/// Whether the snapshot has an item.
- (BOOL)containsItem:(id)item;
/// How deep an item is; 0 for a root.
- (NSInteger)levelOfItem:(id)item;
/// Where an item is among all items, or NSNotFound.
- (NSInteger)indexOfItem:(id)item;
/// An item's parent, or nil for a root.
- (nullable id)parentOfChildItem:(id)childItem;
/// A snapshot of a parent's children.
- (NSDiffableDataSourceSectionSnapshot *)snapshotOfParentItem:(id)parentItem;
/// A snapshot of a parent's children, under the parent when asked.
- (NSDiffableDataSourceSectionSnapshot *)snapshotOfParentItem:(id)parentItem includingParentItem:(BOOL)includingParentItem;
/// Every item, each followed by its children.
@property (nonatomic, readonly, strong) NSArray *items;
/// The root items.
@property (nonatomic, readonly, strong) NSArray *rootItems;
/// The items that show.
@property (nonatomic, readonly, strong) NSArray *visibleItems;
/// The expanded items.
- (NSArray *)expandedItems;
/// A text picture of the tree, an item a line, indented by level.
- (NSString *)visualDescription;

@end

NS_ASSUME_NONNULL_END
