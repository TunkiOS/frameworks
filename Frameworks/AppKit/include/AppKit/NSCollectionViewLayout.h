#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSCollectionView;
@class NSNib;
@class NSCollectionViewLayoutInvalidationContext;
@class NSCollectionViewUpdateItem;

NS_ASSUME_NONNULL_BEGIN

/// Where and how one element of a collection view is shown: an item, a
/// supplementary view such as a section header, or a decoration.
@interface NSCollectionViewLayoutAttributes : NSObject <NSCopying>

/// Makes attributes of an item with no index path and an empty frame.
- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// The element's frame in the collection view.
@property NSRect frame;
/// The frame's size; setting it keeps the frame's origin.
@property NSSize size;
/// The element's opacity, 1 by default.
@property CGFloat alpha;
/// The element's order front to back, 0 by default.
@property NSInteger zIndex;
/// Whether the element is left out.
@property (getter=isHidden) BOOL hidden;
/// The element's section and index.
@property (strong, nullable) NSIndexPath *indexPath;
/// Whether the element is an item, a supplementary view, a decoration or a gap.
@property (readonly) NSCollectionElementCategory representedElementCategory;
/// The kind of a supplementary or decoration view, or nil for an item.
@property (readonly, nullable) NSString *representedElementKind;

/// Makes attributes for the item at the index path.
+ (instancetype)layoutAttributesForItemWithIndexPath:(NSIndexPath *)indexPath NS_SWIFT_NAME(makeForItem(with:));
/// Makes attributes for the gap before the item at the index path.
+ (instancetype)layoutAttributesForInterItemGapBeforeIndexPath:(NSIndexPath *)indexPath NS_SWIFT_NAME(makeForInterItemGap(before:));
/// Makes attributes for a supplementary view of a kind at the index path.
+ (instancetype)layoutAttributesForSupplementaryViewOfKind:(NSCollectionViewSupplementaryElementKind)elementKind withIndexPath:(NSIndexPath *)indexPath NS_SWIFT_NAME(makeForSupplementaryView(ofKind:with:));
/// Makes attributes for a decoration view of a kind at the index path.
+ (instancetype)layoutAttributesForDecorationViewOfKind:(NSCollectionViewDecorationElementKind)decorationViewKind withIndexPath:(NSIndexPath *)indexPath NS_SWIFT_NAME(makeForDecorationView(ofKind:with:));

@end

/// Decides where a collection view's elements go. This base class places
/// nothing; subclasses such as the flow and grid layouts give each element
/// its attributes.
@interface NSCollectionViewLayout : NSObject <NSCoding>

/// Makes a layout that belongs to no collection view.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a layout from an archive; the archive's values are not read yet, so it has the defaults.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The collection view the layout belongs to, or nil. Not retained.
@property (nullable, readonly, weak) NSCollectionView *collectionView;
/// Asks for the layout to be worked out again; the collection view lays out its items again.
- (void)invalidateLayout;
/// The class of the attributes the layout makes.
@property (class, readonly) Class layoutAttributesClass;
/// Works out the layout, before the collection view asks for attributes; does nothing here.
- (void)prepareLayout;
/// The attributes of the elements that overlap a rectangle; none here.
- (NSArray<__kindof NSCollectionViewLayoutAttributes *> *)layoutAttributesForElementsInRect:(NSRect)rect;
/// The attributes of an item; nil here.
- (nullable NSCollectionViewLayoutAttributes *)layoutAttributesForItemAtIndexPath:(NSIndexPath *)indexPath;
/// The attributes of a supplementary view; nil here.
- (nullable NSCollectionViewLayoutAttributes *)layoutAttributesForSupplementaryViewOfKind:(NSCollectionViewSupplementaryElementKind)elementKind atIndexPath:(NSIndexPath *)indexPath;
/// Whether a change of the collection view's bounds needs a new layout: no here.
- (BOOL)shouldInvalidateLayoutForBoundsChange:(NSRect)newBounds;
/// The size of all the content; zero here.
@property (readonly) NSSize collectionViewContentSize;

/// Asks for the parts the context names to be worked out again; the collection view lays out its items again.
- (void)invalidateLayoutWithContext:(NSCollectionViewLayoutInvalidationContext *)context API_UNAVAILABLE(macCatalyst);
/// Registers the class of the views made for decorations of a kind.
- (void)registerClass:(nullable Class)viewClass forDecorationViewOfKind:(NSCollectionViewDecorationElementKind)elementKind API_UNAVAILABLE(macCatalyst);
/// Registers the nib the views for decorations of a kind are loaded from.
- (void)registerNib:(nullable NSNib *)nib forDecorationViewOfKind:(NSCollectionViewDecorationElementKind)elementKind API_UNAVAILABLE(macCatalyst);
/// The class of the invalidation contexts the layout makes.
@property (readonly, class) Class invalidationContextClass API_UNAVAILABLE(macCatalyst);
/// The attributes of a decoration view; nil here.
- (nullable NSCollectionViewLayoutAttributes *)layoutAttributesForDecorationViewOfKind:(NSCollectionViewDecorationElementKind)elementKind atIndexPath:(NSIndexPath *)indexPath API_UNAVAILABLE(macCatalyst);
/// The attributes of the place a drop at a point would go; nil here.
- (nullable NSCollectionViewLayoutAttributes *)layoutAttributesForDropTargetAtPoint:(NSPoint)pointInCollectionView API_UNAVAILABLE(macCatalyst);
/// The attributes of the gap before an item; nil here.
- (nullable NSCollectionViewLayoutAttributes *)layoutAttributesForInterItemGapBeforeIndexPath:(NSIndexPath *)indexPath API_UNAVAILABLE(macCatalyst);
/// A context for a change of the collection view's bounds.
- (NSCollectionViewLayoutInvalidationContext *)invalidationContextForBoundsChange:(NSRect)newBounds API_UNAVAILABLE(macCatalyst);
/// Whether an element's preferred attributes need a new layout: no here.
- (BOOL)shouldInvalidateLayoutForPreferredLayoutAttributes:(NSCollectionViewLayoutAttributes *)preferredAttributes withOriginalAttributes:(NSCollectionViewLayoutAttributes *)originalAttributes API_UNAVAILABLE(macCatalyst);
/// A context for an element's preferred attributes.
- (NSCollectionViewLayoutInvalidationContext *)invalidationContextForPreferredLayoutAttributes:(NSCollectionViewLayoutAttributes *)preferredAttributes withOriginalAttributes:(NSCollectionViewLayoutAttributes *)originalAttributes API_UNAVAILABLE(macCatalyst);
/// Where scrolling that would stop at an offset stops; the offset itself here.
- (NSPoint)targetContentOffsetForProposedContentOffset:(NSPoint)proposedContentOffset withScrollingVelocity:(NSPoint)velocity API_UNAVAILABLE(macCatalyst);
/// Where the content should be scrolled to after a change of layout; the offset itself here.
- (NSPoint)targetContentOffsetForProposedContentOffset:(NSPoint)proposedContentOffset API_UNAVAILABLE(macCatalyst);
/// Told the changes about to be made to the items; does nothing here.
- (void)prepareForCollectionViewUpdates:(NSArray<NSCollectionViewUpdateItem *> *)updateItems API_UNAVAILABLE(macCatalyst);
/// Told the changes are made; does nothing here.
- (void)finalizeCollectionViewUpdates API_UNAVAILABLE(macCatalyst);
/// Told the bounds are about to change with animation; does nothing here.
- (void)prepareForAnimatedBoundsChange:(NSRect)oldBounds API_UNAVAILABLE(macCatalyst);
/// Told the animated change of bounds is over; does nothing here.
- (void)finalizeAnimatedBoundsChange API_UNAVAILABLE(macCatalyst);
/// Told it is about to be replaced by another layout; does nothing here.
- (void)prepareForTransitionToLayout:(NSCollectionViewLayout *)newLayout API_UNAVAILABLE(macCatalyst);
/// Told it is about to replace another layout; does nothing here.
- (void)prepareForTransitionFromLayout:(NSCollectionViewLayout *)oldLayout API_UNAVAILABLE(macCatalyst);
/// Told a change of layout is over; does nothing here.
- (void)finalizeLayoutTransition API_UNAVAILABLE(macCatalyst);
/// Where an item that is being added starts from; nil here, for its final place.
- (nullable NSCollectionViewLayoutAttributes *)initialLayoutAttributesForAppearingItemAtIndexPath:(NSIndexPath *)itemIndexPath API_UNAVAILABLE(macCatalyst);
/// Where an item that is being removed goes; nil here.
- (nullable NSCollectionViewLayoutAttributes *)finalLayoutAttributesForDisappearingItemAtIndexPath:(NSIndexPath *)itemIndexPath API_UNAVAILABLE(macCatalyst);
/// Where a supplementary view that is being added starts from; nil here.
- (nullable NSCollectionViewLayoutAttributes *)initialLayoutAttributesForAppearingSupplementaryElementOfKind:(NSCollectionViewSupplementaryElementKind)elementKind atIndexPath:(NSIndexPath *)elementIndexPath API_UNAVAILABLE(macCatalyst);
/// Where a supplementary view that is being removed goes; nil here.
- (nullable NSCollectionViewLayoutAttributes *)finalLayoutAttributesForDisappearingSupplementaryElementOfKind:(NSCollectionViewSupplementaryElementKind)elementKind atIndexPath:(NSIndexPath *)elementIndexPath API_UNAVAILABLE(macCatalyst);
/// Where a decoration view that is being added starts from; nil here.
- (nullable NSCollectionViewLayoutAttributes *)initialLayoutAttributesForAppearingDecorationElementOfKind:(NSCollectionViewDecorationElementKind)elementKind atIndexPath:(NSIndexPath *)decorationIndexPath API_UNAVAILABLE(macCatalyst);
/// Where a decoration view that is being removed goes; nil here.
- (nullable NSCollectionViewLayoutAttributes *)finalLayoutAttributesForDisappearingDecorationElementOfKind:(NSCollectionViewDecorationElementKind)elementKind atIndexPath:(NSIndexPath *)decorationIndexPath API_UNAVAILABLE(macCatalyst);
/// The supplementary views of a kind to take out in the changes; none here.
- (NSSet<NSIndexPath *> *)indexPathsToDeleteForSupplementaryViewOfKind:(NSCollectionViewSupplementaryElementKind)elementKind API_UNAVAILABLE(macCatalyst);
/// The decoration views of a kind to take out in the changes; none here.
- (NSSet<NSIndexPath *> *)indexPathsToDeleteForDecorationViewOfKind:(NSCollectionViewDecorationElementKind)elementKind API_UNAVAILABLE(macCatalyst);
/// The supplementary views of a kind to add in the changes; none here.
- (NSSet<NSIndexPath *> *)indexPathsToInsertForSupplementaryViewOfKind:(NSCollectionViewSupplementaryElementKind)elementKind API_UNAVAILABLE(macCatalyst);
/// The decoration views of a kind to add in the changes; none here.
- (NSSet<NSIndexPath *> *)indexPathsToInsertForDecorationViewOfKind:(NSCollectionViewDecorationElementKind)elementKind API_UNAVAILABLE(macCatalyst);

@end

/// One change made to a collection view's items: an insertion, deletion, reload or move.
API_UNAVAILABLE(macCatalyst) @interface NSCollectionViewUpdateItem : NSObject
/// Where the item was before the change, or nil for an insertion.
@property (readonly, nullable) NSIndexPath *indexPathBeforeUpdate API_UNAVAILABLE(macCatalyst);
/// Where the item is after the change, or nil for a deletion.
@property (readonly, nullable) NSIndexPath *indexPathAfterUpdate API_UNAVAILABLE(macCatalyst);
/// What the change was.
@property (readonly) NSCollectionUpdateAction updateAction API_UNAVAILABLE(macCatalyst);
@end

/// Which parts of a layout need working out again.
API_UNAVAILABLE(macCatalyst) @interface NSCollectionViewLayoutInvalidationContext : NSObject
/// Whether everything needs working out again, as after the data is reloaded.
@property (readonly) BOOL invalidateEverything API_UNAVAILABLE(macCatalyst);
/// Whether the number of sections and items needs asking for again.
@property (readonly) BOOL invalidateDataSourceCounts API_UNAVAILABLE(macCatalyst);
/// Adds items to those that need working out again.
- (void)invalidateItemsAtIndexPaths:(NSSet<NSIndexPath *> *)indexPaths API_UNAVAILABLE(macCatalyst);
/// Adds supplementary views of a kind to those that need working out again.
- (void)invalidateSupplementaryElementsOfKind:(NSCollectionViewSupplementaryElementKind)elementKind atIndexPaths:(NSSet<NSIndexPath *> *)indexPaths API_UNAVAILABLE(macCatalyst);
/// Adds decoration views of a kind to those that need working out again.
- (void)invalidateDecorationElementsOfKind:(NSCollectionViewDecorationElementKind)elementKind atIndexPaths:(NSSet<NSIndexPath *> *)indexPaths API_UNAVAILABLE(macCatalyst);
/// The items named so far, or nil for none.
@property (readonly, nullable) NSSet<NSIndexPath *> *invalidatedItemIndexPaths API_UNAVAILABLE(macCatalyst);
/// The supplementary views named so far, by kind, or nil for none.
@property (readonly, nullable) NSDictionary<NSCollectionViewSupplementaryElementKind, NSSet<NSIndexPath *> *> *invalidatedSupplementaryIndexPaths API_UNAVAILABLE(macCatalyst);
/// The decoration views named so far, by kind, or nil for none.
@property (readonly, nullable) NSDictionary<NSCollectionViewDecorationElementKind, NSSet<NSIndexPath *> *> *invalidatedDecorationIndexPaths API_UNAVAILABLE(macCatalyst);
/// How far the content should be scrolled with the change.
@property NSPoint contentOffsetAdjustment API_UNAVAILABLE(macCatalyst);
/// How much the content's size changes with the change.
@property NSSize contentSizeAdjustment API_UNAVAILABLE(macCatalyst);
@end

/// A layout between two others, part of the way from one to the next.
API_UNAVAILABLE(macCatalyst) @interface NSCollectionViewTransitionLayout : NSCollectionViewLayout
/// How far along the change is, from 0 at the current layout to 1 at the next.
@property (assign) CGFloat transitionProgress API_UNAVAILABLE(macCatalyst);
/// The layout the change starts from.
@property (readonly) NSCollectionViewLayout *currentLayout API_UNAVAILABLE(macCatalyst);
/// The layout the change ends at.
@property (readonly) NSCollectionViewLayout *nextLayout API_UNAVAILABLE(macCatalyst);
/// Makes a layout between the two given, at the start.
- (instancetype)initWithCurrentLayout:(NSCollectionViewLayout *)currentLayout nextLayout:(NSCollectionViewLayout *)newLayout API_UNAVAILABLE(macCatalyst);
/// Keeps a value that changes along with the transition.
- (void)updateValue:(CGFloat)value forAnimatedKey:(NSCollectionViewTransitionLayoutAnimatedKey)key API_UNAVAILABLE(macCatalyst);
/// A value kept with updateValue:forAnimatedKey:, or 0.
- (CGFloat)valueForAnimatedKey:(NSCollectionViewTransitionLayoutAnimatedKey)key API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
