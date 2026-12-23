#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// The snapshot and the collection view's data source are written in
// Objective-C because the classes are generic, which an implementation in
// Swift cannot declare. A snapshot keeps its sections in order, and for each
// section its items in order; an item belongs to one section.

@interface NSDiffableDataSourceSnapshot ()
- (void)clearReloadMarks;
@end

/// Raises the exception a snapshot raises for a request it cannot follow.
static void SnapshotFail(NSString *reason) {
    [NSException raise:NSInternalInconsistencyException format:@"%@", reason];
}

@implementation NSDiffableDataSourceSnapshot {
    NSMutableArray *_sections;
    /// One mutable array of items for each section, in the sections' order.
    NSMutableArray<NSMutableArray *> *_items;
    NSMutableSet *_reloadedItems;
    NSMutableSet *_reloadedSections;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _sections = [NSMutableArray array];
        _items = [NSMutableArray array];
        _reloadedItems = [NSMutableSet set];
        _reloadedSections = [NSMutableSet set];
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    NSDiffableDataSourceSnapshot *copy = [[[self class] allocWithZone:zone] init];
    [copy->_sections addObjectsFromArray:_sections];
    for (NSArray *list in _items) [copy->_items addObject:[list mutableCopy]];
    [copy->_reloadedItems unionSet:_reloadedItems];
    [copy->_reloadedSections unionSet:_reloadedSections];
    return copy;
}

// MARK: Finding

/// The index of the section, or NSNotFound.
- (NSUInteger)sectionIndexOf:(id)section {
    return [_sections indexOfObject:section];
}

/// The index of the section; raises when there is none.
- (NSUInteger)requiredSectionIndexOf:(id)section {
    NSUInteger index = [self sectionIndexOf:section];
    if (index == NSNotFound) SnapshotFail([NSString stringWithFormat:@"Invalid section identifier: %@", section]);
    return index;
}

/// The section and position of the item, or NO when the snapshot does not have it.
- (BOOL)locateItem:(id)item section:(NSUInteger *)section position:(NSUInteger *)position {
    for (NSUInteger index = 0; index < _items.count; index++) {
        NSUInteger found = [_items[index] indexOfObject:item];
        if (found != NSNotFound) {
            if (section) *section = index;
            if (position) *position = found;
            return YES;
        }
    }
    return NO;
}

/// Raises unless the snapshot has the item.
- (void)requireItem:(id)item section:(NSUInteger *)section position:(NSUInteger *)position {
    if (![self locateItem:item section:section position:position]) SnapshotFail([NSString stringWithFormat:@"Invalid item identifier: %@", item]);
}

/// Takes the items out wherever they are.
- (void)removeItems:(NSArray *)items {
    for (NSMutableArray *list in _items) [list removeObjectsInArray:items];
    for (id item in items) [_reloadedItems removeObject:item];
}

// MARK: Reading

- (NSInteger)numberOfItems {
    NSInteger count = 0;
    for (NSArray *list in _items) count += list.count;
    return count;
}

- (NSInteger)numberOfSections { return _sections.count; }
- (NSArray *)sectionIdentifiers { return [_sections copy]; }

- (NSArray *)itemIdentifiers {
    NSMutableArray *all = [NSMutableArray array];
    for (NSArray *list in _items) [all addObjectsFromArray:list];
    return all;
}

- (NSInteger)numberOfItemsInSection:(id)sectionIdentifier {
    return _items[[self requiredSectionIndexOf:sectionIdentifier]].count;
}

- (NSArray *)itemIdentifiersInSectionWithIdentifier:(id)sectionIdentifier {
    return [_items[[self requiredSectionIndexOf:sectionIdentifier]] copy];
}

- (id)sectionIdentifierForSectionContainingItemIdentifier:(id)itemIdentifier {
    NSUInteger section;
    return [self locateItem:itemIdentifier section:&section position:NULL] ? _sections[section] : nil;
}

- (NSInteger)indexOfItemIdentifier:(id)itemIdentifier {
    NSUInteger before = 0;
    for (NSArray *list in _items) {
        NSUInteger found = [list indexOfObject:itemIdentifier];
        if (found != NSNotFound) return before + found;
        before += list.count;
    }
    return NSNotFound;
}

- (NSInteger)indexOfSectionIdentifier:(id)sectionIdentifier { return [self sectionIndexOf:sectionIdentifier]; }

// MARK: Items

// QUIRK: appending an item the snapshot already has moves it to the end of
// the section it is appended to, without raising. Observed on macOS 27.0.1;
// pinned by ClassAdditionTests.
- (void)appendItemsWithIdentifiers:(NSArray *)identifiers {
    if (_sections.count == 0) SnapshotFail(@"There are currently no sections in the data source. Please add a section first.");
    [self appendItemsWithIdentifiers:identifiers intoSectionWithIdentifier:_sections.lastObject];
}

- (void)appendItemsWithIdentifiers:(NSArray *)identifiers intoSectionWithIdentifier:(id)sectionIdentifier {
    NSUInteger section = [self requiredSectionIndexOf:sectionIdentifier];
    [self removeItems:identifiers];
    [_items[section] addObjectsFromArray:identifiers];
}

/// Puts the items next to an item the snapshot has, before or after it.
- (void)insertItems:(NSArray *)identifiers nextTo:(id)itemIdentifier after:(BOOL)after {
    [self requireItem:itemIdentifier section:NULL position:NULL];
    if ([identifiers containsObject:itemIdentifier]) SnapshotFail(@"An item cannot be inserted next to itself.");
    [self removeItems:identifiers];
    NSUInteger section, position;
    [self requireItem:itemIdentifier section:&section position:&position];
    NSIndexSet *places = [NSIndexSet indexSetWithIndexesInRange:NSMakeRange(position + (after ? 1 : 0), identifiers.count)];
    [_items[section] insertObjects:identifiers atIndexes:places];
}

- (void)insertItemsWithIdentifiers:(NSArray *)identifiers beforeItemWithIdentifier:(id)itemIdentifier {
    [self insertItems:identifiers nextTo:itemIdentifier after:NO];
}

- (void)insertItemsWithIdentifiers:(NSArray *)identifiers afterItemWithIdentifier:(id)itemIdentifier {
    [self insertItems:identifiers nextTo:itemIdentifier after:YES];
}

- (void)deleteItemsWithIdentifiers:(NSArray *)identifiers { [self removeItems:identifiers]; }

- (void)deleteAllItems {
    [_sections removeAllObjects];
    [_items removeAllObjects];
    [_reloadedItems removeAllObjects];
    [_reloadedSections removeAllObjects];
}

- (void)moveItemWithIdentifier:(id)fromIdentifier beforeItemWithIdentifier:(id)toIdentifier {
    [self requireItem:fromIdentifier section:NULL position:NULL];
    [self insertItems:@[fromIdentifier] nextTo:toIdentifier after:NO];
}

- (void)moveItemWithIdentifier:(id)fromIdentifier afterItemWithIdentifier:(id)toIdentifier {
    [self requireItem:fromIdentifier section:NULL position:NULL];
    [self insertItems:@[fromIdentifier] nextTo:toIdentifier after:YES];
}

- (void)reloadItemsWithIdentifiers:(NSArray *)identifiers {
    for (id item in identifiers) [self requireItem:item section:NULL position:NULL];
    [_reloadedItems addObjectsFromArray:identifiers];
}

// MARK: Sections

/// Raises if a section is already in the snapshot, or named twice.
- (void)requireNewSections:(NSArray *)sectionIdentifiers {
    NSSet *distinct = [NSSet setWithArray:sectionIdentifiers];
    if (distinct.count != sectionIdentifiers.count) SnapshotFail(@"Section identifiers must be unique.");
    for (id section in sectionIdentifiers) {
        if ([self sectionIndexOf:section] != NSNotFound) SnapshotFail([NSString stringWithFormat:@"Section identifier already exists: %@", section]);
    }
}

/// Puts new, empty sections at the index.
- (void)insertSections:(NSArray *)sectionIdentifiers atIndex:(NSUInteger)index {
    NSIndexSet *places = [NSIndexSet indexSetWithIndexesInRange:NSMakeRange(index, sectionIdentifiers.count)];
    NSMutableArray *lists = [NSMutableArray array];
    for (NSUInteger count = 0; count < sectionIdentifiers.count; count++) [lists addObject:[NSMutableArray array]];
    [_sections insertObjects:sectionIdentifiers atIndexes:places];
    [_items insertObjects:lists atIndexes:places];
}

- (void)appendSectionsWithIdentifiers:(NSArray *)sectionIdentifiers {
    [self requireNewSections:sectionIdentifiers];
    [self insertSections:sectionIdentifiers atIndex:_sections.count];
}

- (void)insertSectionsWithIdentifiers:(NSArray *)sectionIdentifiers beforeSectionWithIdentifier:(id)toSectionIdentifier {
    NSUInteger index = [self requiredSectionIndexOf:toSectionIdentifier];
    [self requireNewSections:sectionIdentifiers];
    [self insertSections:sectionIdentifiers atIndex:index];
}

- (void)insertSectionsWithIdentifiers:(NSArray *)sectionIdentifiers afterSectionWithIdentifier:(id)toSectionIdentifier {
    NSUInteger index = [self requiredSectionIndexOf:toSectionIdentifier];
    [self requireNewSections:sectionIdentifiers];
    [self insertSections:sectionIdentifiers atIndex:index + 1];
}

- (void)deleteSectionsWithIdentifiers:(NSArray *)sectionIdentifiers {
    for (id section in sectionIdentifiers) {
        NSUInteger index = [self sectionIndexOf:section];
        if (index == NSNotFound) continue;
        for (id item in _items[index]) [_reloadedItems removeObject:item];
        [_sections removeObjectAtIndex:index];
        [_items removeObjectAtIndex:index];
        [_reloadedSections removeObject:section];
    }
}

/// Moves a section next to another, before or after it.
- (void)moveSection:(id)fromSection nextTo:(id)toSection after:(BOOL)after {
    NSUInteger from = [self requiredSectionIndexOf:fromSection];
    [self requiredSectionIndexOf:toSection];
    if ([fromSection isEqual:toSection]) SnapshotFail(@"A section cannot be moved next to itself.");
    NSMutableArray *list = _items[from];
    [_sections removeObjectAtIndex:from];
    [_items removeObjectAtIndex:from];
    NSUInteger to = [self sectionIndexOf:toSection] + (after ? 1 : 0);
    [_sections insertObject:fromSection atIndex:to];
    [_items insertObject:list atIndex:to];
}

- (void)moveSectionWithIdentifier:(id)fromSectionIdentifier beforeSectionWithIdentifier:(id)toSectionIdentifier {
    [self moveSection:fromSectionIdentifier nextTo:toSectionIdentifier after:NO];
}

- (void)moveSectionWithIdentifier:(id)fromSectionIdentifier afterSectionWithIdentifier:(id)toSectionIdentifier {
    [self moveSection:fromSectionIdentifier nextTo:toSectionIdentifier after:YES];
}

- (void)reloadSectionsWithIdentifiers:(NSArray *)sectionIdentifiers {
    for (id section in sectionIdentifiers) [self requiredSectionIndexOf:section];
    [_reloadedSections addObjectsFromArray:sectionIdentifiers];
}

/// Forgets which items and sections were marked to be shown again, once a data source has shown them.
- (void)clearReloadMarks {
    [_reloadedItems removeAllObjects];
    [_reloadedSections removeAllObjects];
}

@end

@implementation NSCollectionViewDiffableDataSource {
    __weak NSCollectionView *_collectionView;
    NSCollectionViewDiffableDataSourceItemProvider _itemProvider;
    NSDiffableDataSourceSnapshot *_current;
    /// The snapshot's items, one array for each section.
    NSArray<NSArray *> *_items;
}

/// Asked by a collection view, which no header declares; observed on macOS 27.0.1.
- (BOOL)_isDiffableDataSource { return YES; }

- (instancetype)initWithCollectionView:(NSCollectionView *)collectionView itemProvider:(NSCollectionViewDiffableDataSourceItemProvider)itemProvider {
    self = [super init];
    if (self) {
        _collectionView = collectionView;
        _itemProvider = [itemProvider copy];
        _items = @[];
        collectionView.dataSource = (id<NSCollectionViewDataSource>)self;
    }
    return self;
}

- (NSDiffableDataSourceSnapshot *)snapshot {
    return _current ? [_current copy] : [[NSDiffableDataSourceSnapshot alloc] init];
}

- (void)applySnapshot:(NSDiffableDataSourceSnapshot *)snapshot animatingDifferences:(BOOL)animatingDifferences {
    NSDiffableDataSourceSnapshot *copied = [snapshot copy];
    [copied clearReloadMarks];
    NSMutableArray *items = [NSMutableArray array];
    for (id section in copied.sectionIdentifiers) [items addObject:[copied itemIdentifiersInSectionWithIdentifier:section]];
    _items = items;
    _current = copied;
    [_collectionView reloadData];
}

- (id)itemIdentifierForIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.length < 2) return nil;
    NSUInteger section = [indexPath indexAtPosition:0], item = [indexPath indexAtPosition:1];
    if (section >= _items.count || item >= _items[section].count) return nil;
    return _items[section][item];
}

- (NSIndexPath *)indexPathForItemIdentifier:(id)identifier {
    for (NSUInteger section = 0; section < _items.count; section++) {
        NSUInteger item = [_items[section] indexOfObject:identifier];
        if (item != NSNotFound) return [NSIndexPath indexPathForItem:item inSection:section];
    }
    return nil;
}

- (NSInteger)numberOfSectionsInCollectionView:(NSCollectionView *)collectionView { return _items.count; }

- (NSInteger)collectionView:(NSCollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return section >= 0 && (NSUInteger)section < _items.count ? _items[section].count : 0;
}

- (NSCollectionViewItem *)collectionView:(NSCollectionView *)collectionView itemForRepresentedObjectAtIndexPath:(NSIndexPath *)indexPath {
    id item = [self itemIdentifierForIndexPath:indexPath];
    return item && _itemProvider ? _itemProvider(collectionView, indexPath, item) : nil;
}

- (NSView *)collectionView:(NSCollectionView *)collectionView viewForSupplementaryElementOfKind:(NSCollectionViewSupplementaryElementKind)kind atIndexPath:(NSIndexPath *)indexPath {
    NSCollectionViewDiffableDataSourceSupplementaryViewProvider provider = self.supplementaryViewProvider;
    return provider ? provider(collectionView, kind, indexPath) : nil;
}

@end
#endif
