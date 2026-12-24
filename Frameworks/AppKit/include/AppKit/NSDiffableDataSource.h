#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSCollectionView.h>

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

/// The sections of a collection's content and the items in each, by
/// identifier, in order. Section identifiers are unique, and so are item
/// identifiers across all sections. Naming a section or an item the
/// snapshot does not have raises NSInternalInconsistencyException, as does
/// adding a section twice or adding items before there is a section.
API_UNAVAILABLE(macCatalyst) NS_SWIFT_NAME(NSDiffableDataSourceSnapshotReference)
@interface NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType> : NSObject <NSCopying>
/// How many items there are in all.
@property (readonly, nonatomic) NSInteger numberOfItems;
/// How many sections there are.
@property (readonly, nonatomic) NSInteger numberOfSections;
/// The sections, in order.
@property (readonly, nonatomic) NSArray<SectionIdentifierType> *sectionIdentifiers;
/// Every item, section after section.
@property (readonly, nonatomic) NSArray<ItemIdentifierType> *itemIdentifiers;
/// How many items the section has.
- (NSInteger)numberOfItemsInSection:(SectionIdentifierType)sectionIdentifier;
/// The items of the section, in order.
- (NSArray<ItemIdentifierType> *)itemIdentifiersInSectionWithIdentifier:(SectionIdentifierType)sectionIdentifier;
/// The section holding the item, or nil.
- (nullable SectionIdentifierType)sectionIdentifierForSectionContainingItemIdentifier:(ItemIdentifierType)itemIdentifier;
/// Where the item is among all items, or NSNotFound.
- (NSInteger)indexOfItemIdentifier:(ItemIdentifierType)itemIdentifier;
/// Where the section is, or NSNotFound.
- (NSInteger)indexOfSectionIdentifier:(SectionIdentifierType)sectionIdentifier;
/// Adds the items at the end of the last section; an item already there moves.
- (void)appendItemsWithIdentifiers:(NSArray<ItemIdentifierType> *)identifiers;
/// Adds the items at the end of the section; an item already there moves.
- (void)appendItemsWithIdentifiers:(NSArray<ItemIdentifierType> *)identifiers intoSectionWithIdentifier:(SectionIdentifierType)sectionIdentifier;
/// Puts the items before the item.
- (void)insertItemsWithIdentifiers:(NSArray<ItemIdentifierType> *)identifiers beforeItemWithIdentifier:(ItemIdentifierType)itemIdentifier;
/// Puts the items after the item.
- (void)insertItemsWithIdentifiers:(NSArray<ItemIdentifierType> *)identifiers afterItemWithIdentifier:(ItemIdentifierType)itemIdentifier;
/// Takes the items out; ones the snapshot does not have are passed over.
- (void)deleteItemsWithIdentifiers:(NSArray<ItemIdentifierType> *)identifiers;
/// Takes every section and item out.
- (void)deleteAllItems;
/// Moves the item before another.
- (void)moveItemWithIdentifier:(ItemIdentifierType)fromIdentifier beforeItemWithIdentifier:(ItemIdentifierType)toIdentifier;
/// Moves the item after another.
- (void)moveItemWithIdentifier:(ItemIdentifierType)fromIdentifier afterItemWithIdentifier:(ItemIdentifierType)toIdentifier;
/// Marks the items to be shown again.
- (void)reloadItemsWithIdentifiers:(NSArray<ItemIdentifierType> *)identifiers;
/// Adds the sections at the end.
- (void)appendSectionsWithIdentifiers:(NSArray<SectionIdentifierType> *)sectionIdentifiers;
/// Puts the sections before the section.
- (void)insertSectionsWithIdentifiers:(NSArray<SectionIdentifierType> *)sectionIdentifiers beforeSectionWithIdentifier:(SectionIdentifierType)toSectionIdentifier;
/// Puts the sections after the section.
- (void)insertSectionsWithIdentifiers:(NSArray<SectionIdentifierType> *)sectionIdentifiers afterSectionWithIdentifier:(SectionIdentifierType)toSectionIdentifier;
/// Takes the sections out, with their items.
- (void)deleteSectionsWithIdentifiers:(NSArray<SectionIdentifierType> *)sectionIdentifiers;
/// Moves the section before another.
- (void)moveSectionWithIdentifier:(SectionIdentifierType)fromSectionIdentifier beforeSectionWithIdentifier:(SectionIdentifierType)toSectionIdentifier;
/// Moves the section after another.
- (void)moveSectionWithIdentifier:(SectionIdentifierType)fromSectionIdentifier afterSectionWithIdentifier:(SectionIdentifierType)toSectionIdentifier;
/// Marks the sections to be shown again.
- (void)reloadSectionsWithIdentifiers:(NSArray<SectionIdentifierType> *)sectionIdentifiers;
@end

/// Makes the item for an identifier at an index path.
typedef NSCollectionViewItem * _Nullable (^NSCollectionViewDiffableDataSourceItemProvider)(NSCollectionView * _Nonnull, NSIndexPath * _Nonnull, id _Nonnull);
/// Makes the supplementary view of a kind at an index path.
typedef NSView * _Nullable (^NSCollectionViewDiffableDataSourceSupplementaryViewProvider)(NSCollectionView * _Nonnull, NSString * _Nonnull, NSIndexPath * _Nonnull);

/// The data source of a collection view that shows a snapshot: it becomes
/// the view's data source, and applying a snapshot reloads the view from it.
/// Items come from the item provider, supplementary views from the
/// supplementary view provider.
API_UNAVAILABLE(macCatalyst) NS_SWIFT_NAME(NSCollectionViewDiffableDataSourceReference)
@interface NSCollectionViewDiffableDataSource<SectionIdentifierType, ItemIdentifierType> : NSObject
/// Makes an empty data source and makes it the collection view's.
- (instancetype)initWithCollectionView:(NSCollectionView *)collectionView itemProvider:(NSCollectionViewDiffableDataSourceItemProvider)itemProvider;
/// A copy of the snapshot shown; an empty one before any is applied.
- (NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType> *)snapshot;
/// Shows a copy of the snapshot: the collection view reloads.
- (void)applySnapshot:(NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType> *)snapshot animatingDifferences:(BOOL)animatingDifferences;
/// The item at the index path, or nil.
- (nullable ItemIdentifierType)itemIdentifierForIndexPath:(NSIndexPath *)indexPath;
/// The index path of the item, or nil.
- (nullable NSIndexPath *)indexPathForItemIdentifier:(ItemIdentifierType)identifier;
/// Makes the supplementary views, or nil.
@property (copy, nullable) NSCollectionViewDiffableDataSourceSupplementaryViewProvider supplementaryViewProvider;
/// How many sections the snapshot has.
- (NSInteger)numberOfSectionsInCollectionView:(NSCollectionView *)collectionView;
/// How many items the snapshot's section has.
- (NSInteger)collectionView:(NSCollectionView *)collectionView numberOfItemsInSection:(NSInteger)section;
/// The item the item provider makes for the identifier at the index path.
- (NSCollectionViewItem *)collectionView:(NSCollectionView *)collectionView itemForRepresentedObjectAtIndexPath:(NSIndexPath *)indexPath;
/// The view the supplementary view provider makes.
- (NSView *)collectionView:(NSCollectionView *)collectionView viewForSupplementaryElementOfKind:(NSCollectionViewSupplementaryElementKind)kind atIndexPath:(NSIndexPath *)indexPath;
@end

#else
@class NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>;
#endif

NS_ASSUME_NONNULL_END
