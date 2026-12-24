#import <Foundation/Foundation.h>
#import <AppKit/NSView.h>
#import <AppKit/NSCollectionViewLayout.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSCollectionViewItem;
@class NSColor;
@class NSNib;
@class NSEvent;
@class NSImage;
@protocol NSCollectionViewPrefetching;
@protocol NSCollectionViewElement;
@protocol NSCollectionViewDataSource;
@protocol NSCollectionViewDelegate;

NS_ASSUME_NONNULL_BEGIN

/// A view that shows items in sections, placed by its layout. Its items come
/// from a data source, which makes one for each index path, or from its
/// content array, each a copy of the item prototype tiled in a grid. Clicks
/// select items when the view is selectable.
@interface NSCollectionView : NSView

/// The source of the sections and items, or nil. Not retained.
@property (nullable, weak) id<NSCollectionViewDataSource> dataSource;
/// The objects the items show, for a view without a data source.
@property (copy) NSArray<id> *content;
/// Makes the items again: from the data source, or from the content.
- (void)reloadData;
/// The delegate, or nil. Not retained.
@property (nullable, weak) id<NSCollectionViewDelegate> delegate;
/// A view behind the items, or nil; kept only.
@property (nullable, strong) NSView *backgroundView;
/// Whether the background view scrolls with the items; kept only.
@property BOOL backgroundViewScrollsWithContent;
/// The layout that places the items, or nil for a grid of the item prototype's size.
@property (nullable, strong) __kindof NSCollectionViewLayout *collectionViewLayout;
/// The layout's attributes of an item.
- (nullable NSCollectionViewLayoutAttributes *)layoutAttributesForItemAtIndexPath:(NSIndexPath *)indexPath;
/// The layout's attributes of a supplementary view.
- (nullable NSCollectionViewLayoutAttributes *)layoutAttributesForSupplementaryElementOfKind:(NSCollectionViewSupplementaryElementKind)kind atIndexPath:(NSIndexPath *)indexPath;
/// The frame of the item at an index of the first section.
- (NSRect)frameForItemAtIndex:(NSUInteger)index;
/// The frame of the item at an index; the count is not needed.
- (NSRect)frameForItemAtIndex:(NSUInteger)index withNumberOfItems:(NSUInteger)numberOfItems;
/// The colors drawn behind the items; nil resets them to the control background.
@property (copy, null_resettable) NSArray<NSColor *> *backgroundColors API_UNAVAILABLE(macCatalyst);
/// The number of sections: the data source's, else one.
@property (readonly) NSInteger numberOfSections;
/// The number of items in a section: the data source's, else the content's.
- (NSInteger)numberOfItemsInSection:(NSInteger)section;
/// Whether clicks select items.
@property (getter=isSelectable) BOOL selectable;
/// Whether the selection may be emptied.
@property BOOL allowsEmptySelection;
/// Whether several items may be selected.
@property BOOL allowsMultipleSelection;
/// The selected items of the first section.
@property (copy) NSIndexSet *selectionIndexes;
/// The selected items.
@property (copy) NSSet<NSIndexPath *> *selectionIndexPaths;
/// Adds items to the selection.
- (void)selectItemsAtIndexPaths:(NSSet<NSIndexPath *> *)indexPaths scrollPosition:(NSCollectionViewScrollPosition)scrollPosition;
/// Takes items out of the selection.
- (void)deselectItemsAtIndexPaths:(NSSet<NSIndexPath *> *)indexPaths;
/// Selects every item, when the view is selectable and allows several.
- (void)selectAll:(nullable id)sender;
/// Empties the selection, when that is allowed.
- (void)deselectAll:(nullable id)sender;
/// Registers the class items with the identifier are made of; nil takes it out.
- (void)registerClass:(nullable Class)itemClass forItemWithIdentifier:(NSUserInterfaceItemIdentifier)identifier;
/// Registers the nib items with the identifier are made from; nil takes it out.
- (void)registerNib:(nullable NSNib *)nib forItemWithIdentifier:(NSUserInterfaceItemIdentifier)identifier;
/// Registers the class supplementary views of a kind and identifier are made of.
- (void)registerClass:(nullable Class)viewClass forSupplementaryViewOfKind:(NSCollectionViewSupplementaryElementKind)kind withIdentifier:(NSUserInterfaceItemIdentifier)identifier;
/// Makes an item of the class or nib registered for the identifier; with neither, raises an exception.
- (__kindof NSCollectionViewItem *)makeItemWithIdentifier:(NSUserInterfaceItemIdentifier)identifier forIndexPath:(NSIndexPath *)indexPath;
/// Makes a supplementary view of the class registered for the kind and identifier; with none, raises an exception.
- (__kindof NSView *)makeSupplementaryViewOfKind:(NSCollectionViewSupplementaryElementKind)elementKind withIdentifier:(NSUserInterfaceItemIdentifier)identifier forIndexPath:(NSIndexPath *)indexPath;
/// The item at an index of the first section, or nil.
- (nullable NSCollectionViewItem *)itemAtIndex:(NSUInteger)index;
/// The item at an index path, or nil.
- (nullable NSCollectionViewItem *)itemAtIndexPath:(NSIndexPath *)indexPath;
/// The items: all of them.
- (NSArray<NSCollectionViewItem *> *)visibleItems;
/// The index paths of the items: all of them.
- (NSSet<NSIndexPath *> *)indexPathsForVisibleItems;
/// The index path of an item, or nil.
- (nullable NSIndexPath *)indexPathForItem:(NSCollectionViewItem *)item;
/// The index path of the item under a point, or nil.
- (nullable NSIndexPath *)indexPathForItemAtPoint:(NSPoint)point;
/// Sections were added: the items are made again.
- (void)insertSections:(NSIndexSet *)sections;
/// Sections were taken out: the items are made again.
- (void)deleteSections:(NSIndexSet *)sections;
/// Sections changed: the items are made again.
- (void)reloadSections:(NSIndexSet *)sections;
/// A section moved: the items are made again.
- (void)moveSection:(NSInteger)section toSection:(NSInteger)newSection;
/// Items were added: the items are made again.
- (void)insertItemsAtIndexPaths:(NSSet<NSIndexPath *> *)indexPaths;
/// Items were taken out: the items are made again.
- (void)deleteItemsAtIndexPaths:(NSSet<NSIndexPath *> *)indexPaths;
/// Items changed: the items are made again.
- (void)reloadItemsAtIndexPaths:(NSSet<NSIndexPath *> *)indexPaths;
/// An item moved: the items are made again.
- (void)moveItemAtIndexPath:(NSIndexPath *)indexPath toIndexPath:(NSIndexPath *)newIndexPath;
/// Runs the changes, makes the items again, then calls the completion with YES.
- (void)performBatchUpdates:(void (^ _Nullable)(void))updates completionHandler:(void (^ _Nullable)(BOOL finished))completionHandler;
/// Sets the operations a drag of items allows, within the application or outside it.
- (void)setDraggingSourceOperationMask:(NSDragOperation)dragOperationMask forLocal:(BOOL)localDestination;
/// The operations a drag of items allows: every one within the application and none outside it, until set.
- (NSDragOperation)draggingSession:(NSDraggingSession *)session sourceOperationMaskForDraggingContext:(NSDraggingContext)context;

/// A new item for a content object: an item of the prototype's class, with a view of the prototype view's class and frame, showing the object.
- (NSCollectionViewItem *)newItemForRepresentedObject:(id)object;
/// The item the content's items are made like, or nil.
@property (nullable, strong) NSCollectionViewItem *itemPrototype;
/// The most rows of the content's grid, or 0 for no limit.
@property NSUInteger maxNumberOfRows;
/// The most columns of the content's grid, or 0 for no limit.
@property NSUInteger maxNumberOfColumns;
/// The least size of the content's items.
@property NSSize minItemSize;
/// The greatest size of the content's items; 0 on an axis for no limit.
@property NSSize maxItemSize;

/// The object told which items will be wanted soon; not retained.
@property(weak, nullable) id<NSCollectionViewPrefetching> prefetchDataSource API_UNAVAILABLE(macCatalyst);
/// Whether the view is its window's first responder.
@property(readonly, getter=isFirstResponder) BOOL firstResponder API_UNAVAILABLE(macCatalyst);
/// Registers the nib supplementary views of a kind are loaded from.
- (void)registerNib:(nullable NSNib *)nib forSupplementaryViewOfKind:(nonnull NSCollectionViewSupplementaryElementKind)kind withIdentifier:(nonnull NSUserInterfaceItemIdentifier)identifier API_UNAVAILABLE(macCatalyst);
/// The supplementary view of a kind shown at an index path, or nil.
- (nullable NSView<NSCollectionViewElement> *)supplementaryViewForElementKind:(nonnull NSCollectionViewSupplementaryElementKind)elementKind atIndexPath:(nonnull NSIndexPath *)indexPath API_UNAVAILABLE(macCatalyst);
/// The supplementary views of a kind that are shown.
- (nonnull NSArray<NSView<NSCollectionViewElement> *> *)visibleSupplementaryViewsOfKind:(nonnull NSCollectionViewSupplementaryElementKind)elementKind API_UNAVAILABLE(macCatalyst);
/// The index paths of the supplementary views of a kind that are shown.
- (nonnull NSSet<NSIndexPath *> *)indexPathsForVisibleSupplementaryElementsOfKind:(nonnull NSCollectionViewSupplementaryElementKind)elementKind API_UNAVAILABLE(macCatalyst);
/// Collapses or expands the section whose header holds the sender, in a flow layout.
- (void)toggleSectionCollapse:(nonnull id)sender API_UNAVAILABLE(macCatalyst);
/// Scrolls so the items show, placed as the position says.
- (void)scrollToItemsAtIndexPaths:(nonnull NSSet<NSIndexPath *> *)indexPaths scrollPosition:(NSCollectionViewScrollPosition)scrollPosition API_UNAVAILABLE(macCatalyst);
/// An image of the items, the size of the rectangle that holds them, for dragging them.
- (nonnull NSImage *)draggingImageForItemsAtIndexPaths:(nonnull NSSet<NSIndexPath *> *)indexPaths withEvent:(nonnull NSEvent *)event offset:(nonnull NSPointPointer)dragImageOffset API_UNAVAILABLE(macCatalyst);
/// An image of items of the first section, for a view with one section.
- (nonnull NSImage *)draggingImageForItemsAtIndexes:(nonnull NSIndexSet *)indexes withEvent:(nonnull NSEvent *)event offset:(nonnull NSPointPointer)dragImageOffset API_UNAVAILABLE(macCatalyst);

@end

// Mac Catalyst has this from UIKit's headers, as with the SDK: it is declared here for macOS only.
#if !TARGET_OS_IPHONE
/// Index paths of a section and an item.
@interface NSIndexPath (NSCollectionViewAdditions)

/// Makes the index path of an item in a section.
+ (NSIndexPath *)indexPathForItem:(NSInteger)item inSection:(NSInteger)section NS_SWIFT_NAME(collectionViewIndexPath(item:section:));
/// The item: the second index.
@property (readonly) NSInteger item;
/// The section: the first index.
@property (readonly) NSInteger section;

@end
#endif

NS_ASSUME_NONNULL_END
