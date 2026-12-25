#import <CollectionViewCore/NSDiffableDataSourceSnapshot.h>

// The snapshot is written in Objective-C because the class is generic, which
// an implementation in Swift cannot declare. It keeps its sections in order,
// and for each section its items in order; an item belongs to one section.
// The marks of reloads and reconfigurations are lists of their own.
//
// What a snapshot does with a request it cannot follow was observed on the
// system's class through AppKit on macOS 27.0 and through UIKit on Mac
// Catalyst 27.0, which behave alike; Tests/SnapshotTests.swift pins it.

/// Raises the exception a snapshot raises for a request it cannot follow.
static void SnapshotFail(NSString *reason) {
    [NSException raise:NSInternalInconsistencyException format:@"%@", reason];
}

/// Raises when a list names the same identifier twice.
static void SnapshotRequireDistinct(NSArray *identifiers, NSString *what) {
    if ([NSSet setWithArray:identifiers].count != identifiers.count) {
        SnapshotFail([NSString stringWithFormat:@"The %@ identifiers given are not unique: %@", what, identifiers]);
    }
}

@implementation NSDiffableDataSourceSnapshot {
    NSMutableArray *_sections;
    /// One mutable array of items for each section, in the sections' order.
    NSMutableArray<NSMutableArray *> *_items;
    NSMutableArray *_reloadedItems;
    NSMutableArray *_reconfiguredItems;
    NSMutableArray *_reloadedSections;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _sections = [NSMutableArray array];
        _items = [NSMutableArray array];
        _reloadedItems = [NSMutableArray array];
        _reconfiguredItems = [NSMutableArray array];
        _reloadedSections = [NSMutableArray array];
    }
    return self;
}

/// Another snapshot with the same sections, items and marks.
- (id)copyWithZone:(NSZone *)zone {
    NSDiffableDataSourceSnapshot *copy = [[[self class] allocWithZone:zone] init];
    [copy->_sections addObjectsFromArray:_sections];
    for (NSArray *list in _items) [copy->_items addObject:[list mutableCopy]];
    [copy->_reloadedItems addObjectsFromArray:_reloadedItems];
    [copy->_reconfiguredItems addObjectsFromArray:_reconfiguredItems];
    [copy->_reloadedSections addObjectsFromArray:_reloadedSections];
    return copy;
}

/// QUIRK: snapshots are equal when they have the same sections with the same items in the same order,
/// whatever is marked in them; observed through AppKit on macOS 27.0 and UIKit on Mac Catalyst 27.0, pinned
/// by SnapshotTests.
- (BOOL)isEqual:(id)object {
    if (object == self) return YES;
    if (![object isKindOfClass:[NSDiffableDataSourceSnapshot class]]) return NO;
    NSDiffableDataSourceSnapshot *other = object;
    return [other->_sections isEqualToArray:_sections] && [other->_items isEqualToArray:_items];
}

- (NSUInteger)hash { return _sections.count * 31u + (NSUInteger)self.numberOfItems; }

// MARK: Finding

/// The index of the section; raises when there is none.
- (NSUInteger)requiredSectionIndexOf:(id)section {
    NSUInteger index = [_sections indexOfObject:section];
    if (index == NSNotFound) SnapshotFail([NSString stringWithFormat:@"The snapshot has no section with the identifier %@", section]);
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
    if (![self locateItem:item section:section position:position]) {
        SnapshotFail([NSString stringWithFormat:@"The snapshot has no item with the identifier %@", item]);
    }
}

/// Takes the items out wherever they are. What is marked stays marked.
- (void)removeItems:(NSArray *)items {
    for (NSMutableArray *list in _items) [list removeObjectsInArray:items];
}

/// Adds to a list of marks the identifiers it does not have yet.
static void SnapshotMark(NSMutableArray *marks, NSArray *identifiers) {
    for (id identifier in identifiers) {
        if (![marks containsObject:identifier]) [marks addObject:identifier];
    }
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

// QUIRK: an identifier stays marked after it is deleted, and after everything is; observed through AppKit on
// macOS 27.0 and UIKit on Mac Catalyst 27.0, pinned by SnapshotTests.
- (NSArray *)reloadedSectionIdentifiers { return [_reloadedSections copy]; }
- (NSArray *)reloadedItemIdentifiers { return [_reloadedItems copy]; }
- (NSArray *)reconfiguredItemIdentifiers { return [_reconfiguredItems copy]; }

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

- (NSInteger)indexOfSectionIdentifier:(id)sectionIdentifier { return [_sections indexOfObject:sectionIdentifier]; }

// MARK: Items

- (void)appendItemsWithIdentifiers:(NSArray *)identifiers {
    if (_sections.count == 0) SnapshotFail(@"The snapshot has no section to add the items to. Add a section first.");
    [self appendItemsWithIdentifiers:identifiers intoSectionWithIdentifier:_sections.lastObject];
}

// QUIRK: appending or inserting an item the snapshot already has moves it to where it is put, without
// raising, while a list that names an item twice raises and changes nothing; observed through AppKit on
// macOS 27.0 and UIKit on Mac Catalyst 27.0, pinned by SnapshotTests.
- (void)appendItemsWithIdentifiers:(NSArray *)identifiers intoSectionWithIdentifier:(id)sectionIdentifier {
    NSUInteger section = [self requiredSectionIndexOf:sectionIdentifier];
    SnapshotRequireDistinct(identifiers, @"item");
    [self removeItems:identifiers];
    [_items[section] addObjectsFromArray:identifiers];
}

/// Puts the items next to an item the snapshot has, before or after it.
- (void)insertItems:(NSArray *)identifiers nextTo:(id)itemIdentifier after:(BOOL)after {
    [self requireItem:itemIdentifier section:NULL position:NULL];
    SnapshotRequireDistinct(identifiers, @"item");
    if ([identifiers containsObject:itemIdentifier]) SnapshotFail([NSString stringWithFormat:@"The item %@ cannot be put next to itself.", itemIdentifier]);
    [self removeItems:identifiers];
    NSUInteger section = 0, position = 0;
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

- (void)deleteItemsWithIdentifiers:(NSArray *)identifiers {
    SnapshotRequireDistinct(identifiers, @"item");
    [self removeItems:identifiers];
}

- (void)deleteAllItems {
    [_sections removeAllObjects];
    [_items removeAllObjects];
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
    SnapshotRequireDistinct(identifiers, @"item");
    for (id item in identifiers) [self requireItem:item section:NULL position:NULL];
    SnapshotMark(_reloadedItems, identifiers);
}

- (void)reconfigureItemsWithIdentifiers:(NSArray *)identifiers {
    SnapshotRequireDistinct(identifiers, @"item");
    for (id item in identifiers) [self requireItem:item section:NULL position:NULL];
    SnapshotMark(_reconfiguredItems, identifiers);
}

// MARK: Sections

/// Raises if a section is already in the snapshot, or named twice.
- (void)requireNewSections:(NSArray *)sectionIdentifiers {
    SnapshotRequireDistinct(sectionIdentifiers, @"section");
    for (id section in sectionIdentifiers) {
        if ([_sections containsObject:section]) SnapshotFail([NSString stringWithFormat:@"The snapshot already has a section with the identifier %@", section]);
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
    SnapshotRequireDistinct(sectionIdentifiers, @"section");
    for (id section in sectionIdentifiers) {
        NSUInteger index = [_sections indexOfObject:section];
        if (index == NSNotFound) continue;
        [_sections removeObjectAtIndex:index];
        [_items removeObjectAtIndex:index];
    }
}

/// Moves a section next to another, before or after it.
- (void)moveSection:(id)fromSection nextTo:(id)toSection after:(BOOL)after {
    NSUInteger from = [self requiredSectionIndexOf:fromSection];
    [self requiredSectionIndexOf:toSection];
    if ([fromSection isEqual:toSection]) SnapshotFail([NSString stringWithFormat:@"The section %@ cannot be moved next to itself.", fromSection]);
    NSMutableArray *list = _items[from];
    id moved = _sections[from];
    [_sections removeObjectAtIndex:from];
    [_items removeObjectAtIndex:from];
    NSUInteger to = [_sections indexOfObject:toSection] + (after ? 1 : 0);
    [_sections insertObject:moved atIndex:to];
    [_items insertObject:list atIndex:to];
}

- (void)moveSectionWithIdentifier:(id)fromSectionIdentifier beforeSectionWithIdentifier:(id)toSectionIdentifier {
    [self moveSection:fromSectionIdentifier nextTo:toSectionIdentifier after:NO];
}

- (void)moveSectionWithIdentifier:(id)fromSectionIdentifier afterSectionWithIdentifier:(id)toSectionIdentifier {
    [self moveSection:fromSectionIdentifier nextTo:toSectionIdentifier after:YES];
}

- (void)reloadSectionsWithIdentifiers:(NSArray *)sectionIdentifiers {
    SnapshotRequireDistinct(sectionIdentifiers, @"section");
    for (id section in sectionIdentifiers) [self requiredSectionIndexOf:section];
    SnapshotMark(_reloadedSections, sectionIdentifiers);
}

@end
