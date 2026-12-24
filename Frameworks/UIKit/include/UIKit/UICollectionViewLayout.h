#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <QuartzCore/QuartzCore.h>
#import <UIKit/NSIndexPath+UIKitAdditions.h>
#import <UIKit/UIInterface.h>

NS_ASSUME_NONNULL_BEGIN

@class UICollectionView, UICollectionViewLayoutInvalidationContext, UINib;

/// A size that a compositional layout works out for itself.
extern const CGFloat UICollectionViewLayoutAutomaticDimension NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
/// The kind of a flow layout's section headers.
extern NSString *const UICollectionElementKindSectionHeader NS_SWIFT_NAME(UICollectionView.elementKindSectionHeader) API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos);
/// The kind of a flow layout's section footers.
extern NSString *const UICollectionElementKindSectionFooter NS_SWIFT_NAME(UICollectionView.elementKindSectionFooter) API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos);

/// Which way a layout scrolls.
typedef NS_ENUM(NSInteger, UICollectionViewScrollDirection) {
    /// Up and down, with lines across.
    UICollectionViewScrollDirectionVertical,
    /// Left and right, with lines down.
    UICollectionViewScrollDirectionHorizontal
} NS_SWIFT_NAME(UICollectionView.ScrollDirection) API_UNAVAILABLE(watchos);

/// What a set of layout attributes describes.
typedef NS_ENUM(NSUInteger, UICollectionElementCategory) {
    /// An item's cell.
    UICollectionElementCategoryCell,
    /// A supplementary view, such as a header.
    UICollectionElementCategorySupplementaryView,
    /// A decoration view the layout owns.
    UICollectionElementCategoryDecorationView
} NS_SWIFT_NAME(UICollectionView.ElementCategory) API_UNAVAILABLE(watchos);

/// Where and how one element of a collection view is shown.
API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UICollectionViewLayoutAttributes : NSObject <NSCopying>

/// The element's frame; setting it keeps any transform.
@property (nonatomic) CGRect frame;
/// The element's center.
@property (nonatomic) CGPoint center;
/// The element's size.
@property (nonatomic) CGSize size;
/// The element's 3D transform.
@property (nonatomic) CATransform3D transform3D;
/// The element's bounds.
@property (nonatomic) CGRect bounds API_AVAILABLE(ios(7.0));
/// The element's affine transform.
@property (nonatomic) CGAffineTransform transform API_AVAILABLE(ios(7.0));
/// The element's opacity; 1 by default.
@property (nonatomic) CGFloat alpha;
/// The element's place among overlapping elements.
@property (nonatomic) NSInteger zIndex;
/// Whether the element is hidden.
@property (nonatomic, getter=isHidden) BOOL hidden;
/// The element's section and item.
@property (nonatomic, strong) NSIndexPath *indexPath;
/// What the attributes describe.
@property (nonatomic, readonly) UICollectionElementCategory representedElementCategory;
/// The kind of a supplementary or decoration view; nil for a cell.
@property (nonatomic, readonly, nullable) NSString *representedElementKind;

@end

@interface UICollectionViewLayoutAttributes (UICollectionViewLayoutAttributesFactories)

/// Attributes for an item's cell.
+ (instancetype)layoutAttributesForCellWithIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(6.0), macCatalyst(13.1));
/// Attributes for a supplementary view of a kind.
+ (instancetype)layoutAttributesForSupplementaryViewOfKind:(NSString *)elementKind withIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(6.0), macCatalyst(13.1));
/// Attributes for a decoration view of a kind.
+ (instancetype)layoutAttributesForDecorationViewOfKind:(NSString *)decorationViewKind withIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(6.0), macCatalyst(13.1));

@end

/// The object that places a collection view's cells and other views. Subclasses override the
/// subclassing hooks; this class places nothing.
API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UICollectionViewLayout : NSObject <NSCoding>

/// Makes a layout that is not yet given to a collection view.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a layout with its default settings; nothing is read from the archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The collection view the layout places views for.
@property (nullable, nonatomic, readonly) UICollectionView *collectionView;
/// Marks the layout for preparing again before the collection view next lays out.
- (void)invalidateLayout;
/// Marks the layout for preparing again, moving the content by the context's adjustments.
- (void)invalidateLayoutWithContext:(UICollectionViewLayoutInvalidationContext *)context API_AVAILABLE(ios(7.0));
/// Registers the class decoration views of a kind are made of.
- (void)registerClass:(nullable Class)viewClass forDecorationViewOfKind:(NSString *)elementKind;
/// Registers the nib decoration views of a kind are loaded from; nil takes it away.
- (void)registerNib:(nullable UINib *)nib forDecorationViewOfKind:(NSString *)elementKind;

@end

/// What a subclass overrides to place the views, and what the collection view asks a layout.
@interface UICollectionViewLayout (UISubclassingHooks)
/// The class of the attributes the layout makes.
@property (class, nonatomic, readonly) Class layoutAttributesClass;
/// Works out the layout; called before the collection view asks for attributes. Does nothing here.
- (void)prepareLayout;
/// The attributes of every element that meets a rectangle; none here.
- (nullable NSArray<__kindof UICollectionViewLayoutAttributes *> *)layoutAttributesForElementsInRect:(CGRect)rect;
/// The attributes of an item's cell; none here.
- (nullable UICollectionViewLayoutAttributes *)layoutAttributesForItemAtIndexPath:(NSIndexPath *)indexPath;
/// The attributes of a supplementary view; none here.
- (nullable UICollectionViewLayoutAttributes *)layoutAttributesForSupplementaryViewOfKind:(NSString *)elementKind atIndexPath:(NSIndexPath *)indexPath;
/// The attributes of a decoration view; none here.
- (nullable UICollectionViewLayoutAttributes *)layoutAttributesForDecorationViewOfKind:(NSString *)elementKind atIndexPath:(NSIndexPath *)indexPath;
/// Whether a new bounds needs the layout worked out again; NO here.
- (BOOL)shouldInvalidateLayoutForBoundsChange:(CGRect)newBounds;
/// Where scrolling that ends at a proposed offset should stop; the proposal here.
- (CGPoint)targetContentOffsetForProposedContentOffset:(CGPoint)proposedContentOffset withScrollingVelocity:(CGPoint)velocity;
/// The offset to keep after an update or a change of layout; the proposal here.
- (CGPoint)targetContentOffsetForProposedContentOffset:(CGPoint)proposedContentOffset API_AVAILABLE(ios(7.0));
/// The size of everything the layout places; zero here.
@property (nonatomic, readonly) CGSize collectionViewContentSize;
/// The class of the invalidation contexts the layout makes.
@property (class, nonatomic, readonly) Class invalidationContextClass API_AVAILABLE(ios(7.0));
/// Whether a cell's preferred attributes need the layout worked out again; NO here.
- (BOOL)shouldInvalidateLayoutForPreferredLayoutAttributes:(UICollectionViewLayoutAttributes *)preferredAttributes withOriginalAttributes:(UICollectionViewLayoutAttributes *)originalAttributes API_AVAILABLE(ios(8.0));
/// The context for a cell's preferred attributes; it marks nothing.
- (UICollectionViewLayoutInvalidationContext *)invalidationContextForPreferredLayoutAttributes:(UICollectionViewLayoutAttributes *)preferredAttributes withOriginalAttributes:(UICollectionViewLayoutAttributes *)originalAttributes API_AVAILABLE(ios(8.0));
/// The context for a new bounds; it marks nothing.
- (UICollectionViewLayoutInvalidationContext *)invalidationContextForBoundsChange:(CGRect)newBounds API_AVAILABLE(ios(7.0));
/// The direction the layout was written for; left to right.
@property (nonatomic, readonly) UIUserInterfaceLayoutDirection developmentLayoutDirection;
/// Whether the layout is mirrored in the other direction; NO here.
@property (nonatomic, readonly) BOOL flipsHorizontallyInOppositeLayoutDirection;
@end

/// What the collection view asks a layout while items are being moved by hand.
@interface UICollectionViewLayout (UIReorderingSupportHooks)
/// Where an item being moved to a point would go; the item's own place here.
- (nullable NSIndexPath *)targetIndexPathForInteractivelyMovingItem:(NSIndexPath *)previousIndexPath withPosition:(CGPoint)position API_AVAILABLE(ios(9.0));
/// The attributes of an item being moved, centered on a point and above the others.
- (UICollectionViewLayoutAttributes *)layoutAttributesForInteractivelyMovingItemAtIndexPath:(NSIndexPath *)indexPath withTargetPosition:(CGPoint)position API_AVAILABLE(ios(9.0));
/// The context for items being moved to a point.
- (UICollectionViewLayoutInvalidationContext *)invalidationContextForInteractivelyMovingItems:(NSArray<NSIndexPath *> *)targetIndexPaths withTargetPosition:(CGPoint)targetPosition previousIndexPaths:(NSArray<NSIndexPath *> *)previousIndexPaths previousPosition:(CGPoint)previousPosition API_AVAILABLE(ios(9.0));
/// The context for the end of a move.
- (UICollectionViewLayoutInvalidationContext *)invalidationContextForEndingInteractiveMovementOfItemsToFinalIndexPaths:(NSArray<NSIndexPath *> *)indexPaths previousIndexPaths:(NSArray<NSIndexPath *> *)previousIndexPaths movementCancelled:(BOOL)movementCancelled API_AVAILABLE(ios(9.0));
@end

NS_ASSUME_NONNULL_END
