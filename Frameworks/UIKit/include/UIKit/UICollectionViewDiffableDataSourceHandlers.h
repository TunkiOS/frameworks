#import <Foundation/Foundation.h>
#import <UIKit/UIDiffableDataSource.h>
#import <UIKit/NSDiffableDataSourceSectionSnapshot.h>

NS_ASSUME_NONNULL_BEGIN

@class NSDiffableDataSourceTransaction<SectionIdentifierType, ItemIdentifierType>;

/// The blocks a collection view's diffable data source asks while the user reorders items.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT NS_SWIFT_UI_ACTOR
@interface UICollectionViewDiffableDataSourceReorderingHandlers<SectionType, ItemType> : NSObject <NSCopying>
/// Whether an item can be moved; nothing can when the block is nil.
@property (nonatomic, copy, nullable) BOOL (^canReorderItemHandler)(ItemType);
/// Called before a move changes the snapshot.
@property (nonatomic, copy, nullable) void (^willReorderHandler)(NSDiffableDataSourceTransaction<SectionType, ItemType> *);
/// Called after a move changed the snapshot.
@property (nonatomic, copy, nullable) void (^didReorderHandler)(NSDiffableDataSourceTransaction<SectionType, ItemType> *);
@end

/// The blocks a collection view's diffable data source asks when the user expands or collapses items.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT NS_SWIFT_UI_ACTOR
@interface UICollectionViewDiffableDataSourceSectionSnapshotHandlers<ItemType> : NSObject <NSCopying>
/// Whether an item may expand.
@property (nonatomic, copy, nullable) BOOL (^shouldExpandItemHandler)(ItemType);
/// Called before an item expands.
@property (nonatomic, copy, nullable) void (^willExpandItemHandler)(ItemType);
/// Whether an item may collapse.
@property (nonatomic, copy, nullable) BOOL (^shouldCollapseItemHandler)(ItemType);
/// Called before an item collapses.
@property (nonatomic, copy, nullable) void (^willCollapseItemHandler)(ItemType);
/// The children an item shows when it expands, given its current ones.
@property (nonatomic, copy, nullable) NSDiffableDataSourceSectionSnapshot<ItemType> * _Nonnull (^snapshotForExpandingParentItemHandler)(ItemType, NSDiffableDataSourceSectionSnapshot<ItemType> *);
@end

@interface UICollectionViewDiffableDataSource<SectionIdentifierType, ItemIdentifierType> (UICollectionViewDiffableDataSourceSectionSnapshots)
/// The blocks asked while the user reorders items; all nil by default.
@property (nonatomic, copy) UICollectionViewDiffableDataSourceReorderingHandlers<SectionIdentifierType, ItemIdentifierType> *reorderingHandlers API_AVAILABLE(ios(14.0), tvos(14.0));
/// The blocks asked when the user expands or collapses items; all nil by default.
@property (nonatomic, copy) UICollectionViewDiffableDataSourceSectionSnapshotHandlers<ItemIdentifierType> *sectionSnapshotHandlers API_AVAILABLE(ios(14.0), tvos(14.0));
/// Shows a section snapshot's visible items as a section, adding the section at the end when it is new.
- (void)applySnapshot:(NSDiffableDataSourceSectionSnapshot<ItemIdentifierType> *)snapshot toSection:(SectionIdentifierType)sectionIdentifier animatingDifferences:(BOOL)animatingDifferences API_AVAILABLE(ios(14.0), tvos(14.0));
/// Shows a section snapshot as a section, then calls the completion.
- (void)applySnapshot:(NSDiffableDataSourceSectionSnapshot<ItemIdentifierType> *)snapshot toSection:(SectionIdentifierType)sectionIdentifier animatingDifferences:(BOOL)animatingDifferences completion:(void (^ _Nullable)(void))completion API_AVAILABLE(ios(14.0), tvos(14.0));
/// The section snapshot last applied to a section, or one of its items.
- (NSDiffableDataSourceSectionSnapshot<ItemIdentifierType> *)snapshotForSection:(SectionIdentifierType)section API_AVAILABLE(ios(14.0), tvos(14.0));
@end

NS_ASSUME_NONNULL_END
