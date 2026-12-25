#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// The collection view's data source is written in Objective-C because the
// class is generic, which an implementation in Swift cannot declare. The
// snapshot it shows is CollectionViewCore's.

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
    // The snapshot kept has the given one's sections and items, and none of its marks of reloads: they are
    // acted on when it is applied.
    NSDiffableDataSourceSnapshot *copied = [[NSDiffableDataSourceSnapshot alloc] init];
    NSMutableArray *items = [NSMutableArray array];
    [copied appendSectionsWithIdentifiers:snapshot.sectionIdentifiers];
    for (id section in snapshot.sectionIdentifiers) {
        NSArray *list = [snapshot itemIdentifiersInSectionWithIdentifier:section];
        [copied appendItemsWithIdentifiers:list intoSectionWithIdentifier:section];
        [items addObject:list];
    }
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
