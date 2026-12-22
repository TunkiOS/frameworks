#import <Foundation/Foundation.h>
#import <UIKit/UITableView.h>
#import <UIKit/UICollectionView.h>
#import <UIKit/NSDiffableDataSourceSectionSnapshot.h>

NS_ASSUME_NONNULL_BEGIN

// These classes are declared without lightweight generics: Swift then imports them as the non-generic
// `…Reference` classes that the Swift overlay's generic types wrap. The generics would change only
// what Swift sees, not the classes or their methods.

/// The sections of a list and the items of each, by identifier, in order. Section identifiers are
/// unique, and so are item identifiers across sections. Naming a section or item the snapshot lacks,
/// adding one it has, or adding items when there is no section raises NSInternalInconsistencyException.
API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos)
NS_SWIFT_NAME(NSDiffableDataSourceSnapshotReference)
@interface NSDiffableDataSourceSnapshot : NSObject <NSCopying>

/// How many items there are in all sections.
@property (nonatomic, readonly) NSInteger numberOfItems;
/// How many sections there are.
@property (nonatomic, readonly) NSInteger numberOfSections;
/// The sections, in order.
@property (nonatomic, readonly) NSArray *sectionIdentifiers;
/// Every item, section after section.
@property (nonatomic, readonly) NSArray *itemIdentifiers;
/// The sections marked to be shown again.
@property (nonatomic, readonly) NSArray *reloadedSectionIdentifiers API_AVAILABLE(ios(15.0), tvos(15.0));
/// The items marked to be shown again.
@property (nonatomic, readonly) NSArray *reloadedItemIdentifiers API_AVAILABLE(ios(15.0), tvos(15.0));
/// The items marked to have their cells configured again.
@property (nonatomic, readonly) NSArray *reconfiguredItemIdentifiers API_AVAILABLE(ios(15.0), tvos(15.0));

/// How many items a section has.
- (NSInteger)numberOfItemsInSection:(id)sectionIdentifier;
/// The items of a section, in order.
- (NSArray *)itemIdentifiersInSectionWithIdentifier:(id)sectionIdentifier;
/// The section holding an item, or nil.
- (nullable id)sectionIdentifierForSectionContainingItemIdentifier:(id)itemIdentifier;
/// Where an item is among all items, or NSNotFound.
- (NSInteger)indexOfItemIdentifier:(id)itemIdentifier;
/// Where a section is, or NSNotFound.
- (NSInteger)indexOfSectionIdentifier:(id)sectionIdentifier;

/// Adds items at the end of the last section.
- (void)appendItemsWithIdentifiers:(NSArray *)identifiers;
/// Adds items at the end of a section.
- (void)appendItemsWithIdentifiers:(NSArray *)identifiers intoSectionWithIdentifier:(id)sectionIdentifier;
/// Puts items just before an item.
- (void)insertItemsWithIdentifiers:(NSArray *)identifiers beforeItemWithIdentifier:(id)itemIdentifier;
/// Puts items just after an item.
- (void)insertItemsWithIdentifiers:(NSArray *)identifiers afterItemWithIdentifier:(id)itemIdentifier;
/// Takes items out; ones the snapshot lacks are passed over.
- (void)deleteItemsWithIdentifiers:(NSArray *)identifiers;
/// Takes every section and item out.
- (void)deleteAllItems;
/// Moves an item just before another.
- (void)moveItemWithIdentifier:(id)fromIdentifier beforeItemWithIdentifier:(id)toIdentifier;
/// Moves an item just after another.
- (void)moveItemWithIdentifier:(id)fromIdentifier afterItemWithIdentifier:(id)toIdentifier;
/// Marks items to be shown again when the snapshot is applied.
- (void)reloadItemsWithIdentifiers:(NSArray *)identifiers;
/// Marks items to have their cells configured again when the snapshot is applied.
- (void)reconfigureItemsWithIdentifiers:(NSArray *)identifiers API_AVAILABLE(ios(15.0), tvos(15.0));
/// Adds sections at the end.
- (void)appendSectionsWithIdentifiers:(NSArray *)sectionIdentifiers;
/// Puts sections just before a section.
- (void)insertSectionsWithIdentifiers:(NSArray *)sectionIdentifiers beforeSectionWithIdentifier:(id)toSectionIdentifier;
/// Puts sections just after a section.
- (void)insertSectionsWithIdentifiers:(NSArray *)sectionIdentifiers afterSectionWithIdentifier:(id)toSectionIdentifier;
/// Takes sections out, with their items.
- (void)deleteSectionsWithIdentifiers:(NSArray *)sectionIdentifiers;
/// Moves a section just before another.
- (void)moveSectionWithIdentifier:(id)fromSectionIdentifier beforeSectionWithIdentifier:(id)toSectionIdentifier;
/// Moves a section just after another.
- (void)moveSectionWithIdentifier:(id)fromSectionIdentifier afterSectionWithIdentifier:(id)toSectionIdentifier;
/// Marks sections to be shown again when the snapshot is applied.
- (void)reloadSectionsWithIdentifiers:(NSArray *)sectionIdentifiers;

@end

/// Makes the cell for an item at an index path.
typedef UICollectionViewCell * _Nullable (^UICollectionViewDiffableDataSourceCellProvider)(UICollectionView * _Nonnull collectionView, NSIndexPath * _Nonnull indexPath, id _Nonnull itemIdentifier) NS_SWIFT_NAME(UICollectionViewDiffableDataSourceReferenceCellProvider) API_UNAVAILABLE(watchos);
/// Makes a supplementary view of a kind at an index path.
typedef UICollectionReusableView * _Nullable (^UICollectionViewDiffableDataSourceSupplementaryViewProvider)(UICollectionView * _Nonnull collectionView, NSString * _Nonnull elementKind, NSIndexPath * _Nonnull indexPath) NS_SWIFT_NAME(UICollectionViewDiffableDataSourceReferenceSupplementaryViewProvider) API_UNAVAILABLE(watchos);

/// The data source of a collection view that shows a snapshot. It makes itself the collection view's
/// data source; applying a snapshot updates the collection view to match it.
API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
NS_SWIFT_NAME(UICollectionViewDiffableDataSourceReference)
@interface UICollectionViewDiffableDataSource : NSObject <UICollectionViewDataSource>

/// Makes an empty data source for a collection view, with the block that makes its cells.
- (instancetype)initWithCollectionView:(UICollectionView *)collectionView cellProvider:(UICollectionViewDiffableDataSourceCellProvider)cellProvider;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

/// The block that makes supplementary views, such as headers.
@property (nonatomic, copy, nullable) UICollectionViewDiffableDataSourceSupplementaryViewProvider supplementaryViewProvider;
/// A copy of the snapshot shown; an empty one before any is applied.
- (NSDiffableDataSourceSnapshot *)snapshot;
/// Shows a copy of a snapshot, updating the collection view by the differences.
- (void)applySnapshot:(NSDiffableDataSourceSnapshot *)snapshot animatingDifferences:(BOOL)animatingDifferences;
/// Shows a copy of a snapshot, then calls the completion.
- (void)applySnapshot:(NSDiffableDataSourceSnapshot *)snapshot animatingDifferences:(BOOL)animatingDifferences completion:(void (^ _Nullable)(void))completion NS_SWIFT_DISABLE_ASYNC;
/// Shows a copy of a snapshot by reloading the collection view.
- (void)applySnapshotUsingReloadData:(NSDiffableDataSourceSnapshot *)snapshot API_AVAILABLE(ios(15.0), tvos(15.0));
/// Shows a copy of a snapshot by reloading the collection view, then calls the completion.
- (void)applySnapshotUsingReloadData:(NSDiffableDataSourceSnapshot *)snapshot completion:(void (^ _Nullable)(void))completion NS_SWIFT_DISABLE_ASYNC API_AVAILABLE(ios(15.0), tvos(15.0));
/// The section at an index, or nil.
- (nullable id)sectionIdentifierForIndex:(NSInteger)index API_AVAILABLE(ios(15.0), tvos(15.0));
/// The index of a section, or NSNotFound.
- (NSInteger)indexForSectionIdentifier:(id)identifier API_AVAILABLE(ios(15.0), tvos(15.0));
/// The item at an index path, or nil.
- (nullable id)itemIdentifierForIndexPath:(NSIndexPath *)indexPath;
/// The index path of an item, or nil.
- (nullable NSIndexPath *)indexPathForItemIdentifier:(id)identifier;

@end

/// Makes the cell for an item at an index path.
typedef UITableViewCell * _Nullable (^UITableViewDiffableDataSourceCellProvider)(UITableView * _Nonnull tableView, NSIndexPath * _Nonnull indexPath, id _Nonnull itemIdentifier) NS_SWIFT_NAME(UITableViewDiffableDataSourceReferenceCellProvider) API_UNAVAILABLE(watchos);

/// The data source of a table view that shows a snapshot. It makes itself the table view's data
/// source; applying a snapshot updates the table view to match it.
API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
NS_SWIFT_NAME(UITableViewDiffableDataSourceReference)
@interface UITableViewDiffableDataSource : NSObject <UITableViewDataSource>

/// Makes an empty data source for a table view, with the block that makes its cells.
- (instancetype)initWithTableView:(UITableView *)tableView cellProvider:(UITableViewDiffableDataSourceCellProvider)cellProvider;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

/// A copy of the snapshot shown; an empty one before any is applied.
- (NSDiffableDataSourceSnapshot *)snapshot;
/// Shows a copy of a snapshot, updating the table view by the differences.
- (void)applySnapshot:(NSDiffableDataSourceSnapshot *)snapshot animatingDifferences:(BOOL)animatingDifferences;
/// Shows a copy of a snapshot, then calls the completion.
- (void)applySnapshot:(NSDiffableDataSourceSnapshot *)snapshot animatingDifferences:(BOOL)animatingDifferences completion:(void (^ _Nullable)(void))completion NS_SWIFT_DISABLE_ASYNC;
/// Shows a copy of a snapshot by reloading the table view.
- (void)applySnapshotUsingReloadData:(NSDiffableDataSourceSnapshot *)snapshot API_AVAILABLE(ios(15.0), tvos(15.0));
/// Shows a copy of a snapshot by reloading the table view, then calls the completion.
- (void)applySnapshotUsingReloadData:(NSDiffableDataSourceSnapshot *)snapshot completion:(void (^ _Nullable)(void))completion NS_SWIFT_DISABLE_ASYNC API_AVAILABLE(ios(15.0), tvos(15.0));
/// The section at an index, or nil.
- (nullable id)sectionIdentifierForIndex:(NSInteger)index API_AVAILABLE(ios(15.0), tvos(15.0));
/// The index of a section, or NSNotFound.
- (NSInteger)indexForSectionIdentifier:(id)identifier API_AVAILABLE(ios(15.0), tvos(15.0));
/// The item at an index path, or nil.
- (nullable id)itemIdentifierForIndexPath:(NSIndexPath *)indexPath;
/// The index path of an item, or nil.
- (nullable NSIndexPath *)indexPathForItemIdentifier:(id)identifier;
/// The animation updates use; kept, as updates are not animated.
@property (nonatomic) UITableViewRowAnimation defaultRowAnimation;

@end

NS_ASSUME_NONNULL_END
