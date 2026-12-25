#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The sections of a collection's content and the items in each, by
/// identifier, in order. Section identifiers are unique, and so are item
/// identifiers across all sections. Naming a section or an item the
/// snapshot does not have, or the same one twice in a list, raises
/// NSInternalInconsistencyException, as does adding a section the snapshot
/// has or adding items before there is a section.
@interface NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType> : NSObject <NSCopying>
/// How many items there are in all.
@property (nonatomic, readonly) NSInteger numberOfItems;
/// How many sections there are.
@property (nonatomic, readonly) NSInteger numberOfSections;
/// The sections, in order.
@property (nonatomic, readonly) NSArray<SectionIdentifierType> *sectionIdentifiers;
/// Every item, section after section.
@property (nonatomic, readonly) NSArray<ItemIdentifierType> *itemIdentifiers;
/// The sections marked to be shown again, in the order they were marked.
@property (nonatomic, readonly) NSArray<SectionIdentifierType> *reloadedSectionIdentifiers;
/// The items marked to be shown again, in the order they were marked.
@property (nonatomic, readonly) NSArray<ItemIdentifierType> *reloadedItemIdentifiers;
/// The items marked to have their cells configured again, in the order they
/// were marked.
@property (nonatomic, readonly) NSArray<ItemIdentifierType> *reconfiguredItemIdentifiers;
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
/// Adds the items at the end of the last section; an item the snapshot has
/// moves there.
- (void)appendItemsWithIdentifiers:(NSArray<ItemIdentifierType> *)identifiers;
/// Adds the items at the end of the section; an item the snapshot has moves
/// there.
- (void)appendItemsWithIdentifiers:(NSArray<ItemIdentifierType> *)identifiers intoSectionWithIdentifier:(SectionIdentifierType)sectionIdentifier;
/// Puts the items before the item; an item the snapshot has moves there.
- (void)insertItemsWithIdentifiers:(NSArray<ItemIdentifierType> *)identifiers beforeItemWithIdentifier:(ItemIdentifierType)itemIdentifier;
/// Puts the items after the item; an item the snapshot has moves there.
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
/// Marks the items to have their cells configured again.
- (void)reconfigureItemsWithIdentifiers:(NSArray<ItemIdentifierType> *)identifiers;
/// Adds the sections at the end.
- (void)appendSectionsWithIdentifiers:(NSArray<SectionIdentifierType> *)sectionIdentifiers;
/// Puts the sections before the section.
- (void)insertSectionsWithIdentifiers:(NSArray<SectionIdentifierType> *)sectionIdentifiers beforeSectionWithIdentifier:(SectionIdentifierType)toSectionIdentifier;
/// Puts the sections after the section.
- (void)insertSectionsWithIdentifiers:(NSArray<SectionIdentifierType> *)sectionIdentifiers afterSectionWithIdentifier:(SectionIdentifierType)toSectionIdentifier;
/// Takes the sections out, with their items; ones the snapshot does not
/// have are passed over.
- (void)deleteSectionsWithIdentifiers:(NSArray<SectionIdentifierType> *)sectionIdentifiers;
/// Moves the section, with its items, before another.
- (void)moveSectionWithIdentifier:(SectionIdentifierType)fromSectionIdentifier beforeSectionWithIdentifier:(SectionIdentifierType)toSectionIdentifier;
/// Moves the section, with its items, after another.
- (void)moveSectionWithIdentifier:(SectionIdentifierType)fromSectionIdentifier afterSectionWithIdentifier:(SectionIdentifierType)toSectionIdentifier;
/// Marks the sections to be shown again.
- (void)reloadSectionsWithIdentifiers:(NSArray<SectionIdentifierType> *)sectionIdentifiers;
@end

NS_ASSUME_NONNULL_END
