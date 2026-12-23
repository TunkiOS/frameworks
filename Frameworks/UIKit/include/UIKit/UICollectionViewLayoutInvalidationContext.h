#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIInterface.h>
#import <UIKit/UICollectionViewLayout.h>

NS_ASSUME_NONNULL_BEGIN

@class UINib;

/// What a change to a collection view's items does to one of them.
typedef NS_ENUM(NSInteger, UICollectionUpdateAction) {
    /// The item is inserted.
    UICollectionUpdateActionInsert,
    /// The item is deleted.
    UICollectionUpdateActionDelete,
    /// The item is reloaded.
    UICollectionUpdateActionReload,
    /// The item is moved.
    UICollectionUpdateActionMove,
    /// Nothing happens to the item.
    UICollectionUpdateActionNone
} API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UICollectionViewUpdateItem.Action);

/// Which parts of a layout need working out again.
API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UICollectionViewLayoutInvalidationContext : NSObject
/// Whether the whole layout is out of date; set for a plain invalidation and a reload.
@property (nonatomic, readonly) BOOL invalidateEverything;
/// Whether the numbers of sections and items may have changed.
@property (nonatomic, readonly) BOOL invalidateDataSourceCounts;
/// Marks items out of date.
- (void)invalidateItemsAtIndexPaths:(NSArray<NSIndexPath *> *)indexPaths API_AVAILABLE(ios(8.0));
/// Marks supplementary views of a kind out of date.
- (void)invalidateSupplementaryElementsOfKind:(NSString *)elementKind atIndexPaths:(NSArray<NSIndexPath *> *)indexPaths API_AVAILABLE(ios(8.0));
/// Marks decoration views of a kind out of date.
- (void)invalidateDecorationElementsOfKind:(NSString *)elementKind atIndexPaths:(NSArray<NSIndexPath *> *)indexPaths API_AVAILABLE(ios(8.0));
/// The items marked; nil when none are.
@property (nonatomic, readonly, nullable) NSArray<NSIndexPath *> *invalidatedItemIndexPaths API_AVAILABLE(ios(8.0));
/// The supplementary views marked, by kind; nil when none are.
@property (nonatomic, readonly, nullable) NSDictionary<NSString *, NSArray<NSIndexPath *> *> *invalidatedSupplementaryIndexPaths API_AVAILABLE(ios(8.0));
/// The decoration views marked, by kind; nil when none are.
@property (nonatomic, readonly, nullable) NSDictionary<NSString *, NSArray<NSIndexPath *> *> *invalidatedDecorationIndexPaths API_AVAILABLE(ios(8.0));
/// How far the collection view's content offset moves.
@property (nonatomic) CGPoint contentOffsetAdjustment API_AVAILABLE(ios(8.0));
/// How much the collection view's content size grows.
@property (nonatomic) CGSize contentSizeAdjustment API_AVAILABLE(ios(8.0));
/// The places of the items being moved, before this change.
@property (nonatomic, readonly, copy, nullable) NSArray<NSIndexPath *> *previousIndexPathsForInteractivelyMovingItems API_AVAILABLE(ios(9.0));
/// The places of the items being moved, after this change.
@property (nonatomic, readonly, copy, nullable) NSArray<NSIndexPath *> *targetIndexPathsForInteractivelyMovingItems API_AVAILABLE(ios(9.0));
/// Where the items being moved are, in the collection view.
@property (nonatomic, readonly) CGPoint interactiveMovementTarget API_AVAILABLE(ios(9.0));
/// Gives the context what a collection view or layout knows: whether everything and the counts are out
/// of date, and the items being moved.
- (void)_compatSetEverything:(BOOL)everything dataSourceCounts:(BOOL)counts NS_SWIFT_NAME(_compatSet(everything:dataSourceCounts:));
/// Gives the context the items being moved and where they are.
- (void)_compatSetMovingTargets:(nullable NSArray<NSIndexPath *> *)targets previous:(nullable NSArray<NSIndexPath *> *)previous position:(CGPoint)position NS_SWIFT_NAME(_compatSetMoving(targets:previous:position:));
@end

/// What a change to a collection view's items does to one of them.
API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UICollectionViewUpdateItem : NSObject
/// Where the item was; nil for an insertion.
@property (nonatomic, readonly, nullable) NSIndexPath *indexPathBeforeUpdate;
/// Where the item is now; nil for a deletion.
@property (nonatomic, readonly, nullable) NSIndexPath *indexPathAfterUpdate;
/// What happens to the item.
@property (nonatomic, readonly) UICollectionUpdateAction updateAction;
/// Gives a new update item its places and action.
- (void)_compatConfigureWithBefore:(nullable NSIndexPath *)before after:(nullable NSIndexPath *)after action:(UICollectionUpdateAction)action NS_SWIFT_NAME(_compatConfigure(before:after:action:));
@end

/// A layout that stands between two others while a collection view changes from one to the other.
API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UICollectionViewTransitionLayout : UICollectionViewLayout
/// A layout between two.
- (instancetype)initWithCurrentLayout:(UICollectionViewLayout *)currentLayout nextLayout:(UICollectionViewLayout *)newLayout NS_DESIGNATED_INITIALIZER;
/// A layout between two layouts read from an archive; this one has none.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// How far along the change is, from 0 to 1; setting it lays the collection view out again.
@property (nonatomic, assign) CGFloat transitionProgress;
/// The layout being left.
@property (nonatomic, readonly) UICollectionViewLayout *currentLayout;
/// The layout being moved to.
@property (nonatomic, readonly) UICollectionViewLayout *nextLayout;
/// Keeps a value that changes along with the progress.
- (void)updateValue:(CGFloat)value forAnimatedKey:(NSString *)key;
/// A value kept for a key; 0 when there is none.
- (CGFloat)valueForAnimatedKey:(NSString *)key;
@end

/// A layout's flow-specific invalidation.
API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UICollectionViewFlowLayoutInvalidationContext : UICollectionViewLayoutInvalidationContext
/// Whether the delegate's sizes and spacings are asked again; YES by default.
@property (nonatomic) BOOL invalidateFlowLayoutDelegateMetrics;
/// Whether every frame is worked out again; YES by default.
@property (nonatomic) BOOL invalidateFlowLayoutAttributes;
@end

@interface UICollectionViewLayout (UISubclassingHooks)
/// The class of the invalidation contexts the layout makes.
@property (class, nonatomic, readonly) Class invalidationContextClass API_AVAILABLE(ios(7.0));
/// Whether a cell's preferred attributes need the layout worked out again; NO here.
- (BOOL)shouldInvalidateLayoutForPreferredLayoutAttributes:(UICollectionViewLayoutAttributes *)preferredAttributes withOriginalAttributes:(UICollectionViewLayoutAttributes *)originalAttributes API_AVAILABLE(ios(8.0));
/// The context for a cell's preferred attributes; it marks nothing.
- (UICollectionViewLayoutInvalidationContext *)invalidationContextForPreferredLayoutAttributes:(UICollectionViewLayoutAttributes *)preferredAttributes withOriginalAttributes:(UICollectionViewLayoutAttributes *)originalAttributes API_AVAILABLE(ios(8.0));
/// The context for a new bounds; it marks nothing.
- (UICollectionViewLayoutInvalidationContext *)invalidationContextForBoundsChange:(CGRect)newBounds API_AVAILABLE(ios(7.0));
/// Marks the layout for preparing again, moving the content by the context's adjustments.
- (void)invalidateLayoutWithContext:(UICollectionViewLayoutInvalidationContext *)context API_AVAILABLE(ios(7.0));
/// Where an item being moved to a point would go; the item's own place here.
- (nullable NSIndexPath *)targetIndexPathForInteractivelyMovingItem:(NSIndexPath *)previousIndexPath withPosition:(CGPoint)position API_AVAILABLE(ios(9.0));
/// The attributes of an item being moved, centered on a point and above the others.
- (UICollectionViewLayoutAttributes *)layoutAttributesForInteractivelyMovingItemAtIndexPath:(NSIndexPath *)indexPath withTargetPosition:(CGPoint)position API_AVAILABLE(ios(9.0));
/// The context for items being moved to a point.
- (UICollectionViewLayoutInvalidationContext *)invalidationContextForInteractivelyMovingItems:(NSArray<NSIndexPath *> *)targetIndexPaths withTargetPosition:(CGPoint)targetPosition previousIndexPaths:(NSArray<NSIndexPath *> *)previousIndexPaths previousPosition:(CGPoint)previousPosition API_AVAILABLE(ios(9.0));
/// The context for the end of a move.
- (UICollectionViewLayoutInvalidationContext *)invalidationContextForEndingInteractiveMovementOfItemsToFinalIndexPaths:(NSArray<NSIndexPath *> *)indexPaths previousIndexPaths:(NSArray<NSIndexPath *> *)previousIndexPaths movementCancelled:(BOOL)movementCancelled API_AVAILABLE(ios(9.0));
/// Registers the nib decoration views of a kind are loaded from; nil takes it away.
- (void)registerNib:(nullable UINib *)nib forDecorationViewOfKind:(NSString *)elementKind API_AVAILABLE(ios(6.0), macCatalyst(13.1));
@end

@interface UICollectionViewLayout (UIUpdateSupportHooks)
/// Hears of the changes about to be animated; does nothing here.
- (void)prepareForCollectionViewUpdates:(NSArray<UICollectionViewUpdateItem *> *)updateItems;
/// Hears that the changes have been animated; does nothing here.
- (void)finalizeCollectionViewUpdates;
/// Hears of an animated change of bounds; does nothing here.
- (void)prepareForAnimatedBoundsChange:(CGRect)oldBounds;
/// Hears that an animated change of bounds is over; does nothing here.
- (void)finalizeAnimatedBoundsChange;
/// Hears that the collection view is changing to this layout; does nothing here.
- (void)prepareForTransitionToLayout:(UICollectionViewLayout *)newLayout API_AVAILABLE(ios(7.0));
/// Hears that the collection view is changing from this layout; does nothing here.
- (void)prepareForTransitionFromLayout:(UICollectionViewLayout *)oldLayout API_AVAILABLE(ios(7.0));
/// Hears that a change of layout is over; does nothing here.
- (void)finalizeLayoutTransition API_AVAILABLE(ios(7.0));
/// Where an appearing item starts; nil here, for no animation of its own.
- (nullable UICollectionViewLayoutAttributes *)initialLayoutAttributesForAppearingItemAtIndexPath:(NSIndexPath *)itemIndexPath;
/// Where a disappearing item ends; nil here.
- (nullable UICollectionViewLayoutAttributes *)finalLayoutAttributesForDisappearingItemAtIndexPath:(NSIndexPath *)itemIndexPath;
/// Where an appearing supplementary view starts; nil here.
- (nullable UICollectionViewLayoutAttributes *)initialLayoutAttributesForAppearingSupplementaryElementOfKind:(NSString *)elementKind atIndexPath:(NSIndexPath *)elementIndexPath;
/// Where a disappearing supplementary view ends; nil here.
- (nullable UICollectionViewLayoutAttributes *)finalLayoutAttributesForDisappearingSupplementaryElementOfKind:(NSString *)elementKind atIndexPath:(NSIndexPath *)elementIndexPath;
/// Where an appearing decoration view starts; nil here.
- (nullable UICollectionViewLayoutAttributes *)initialLayoutAttributesForAppearingDecorationElementOfKind:(NSString *)elementKind atIndexPath:(NSIndexPath *)decorationIndexPath;
/// Where a disappearing decoration view ends; nil here.
- (nullable UICollectionViewLayoutAttributes *)finalLayoutAttributesForDisappearingDecorationElementOfKind:(NSString *)elementKind atIndexPath:(NSIndexPath *)decorationIndexPath;
/// The supplementary views of a kind to remove; none here.
- (NSArray<NSIndexPath *> *)indexPathsToDeleteForSupplementaryViewOfKind:(NSString *)elementKind API_AVAILABLE(ios(7.0));
/// The decoration views of a kind to remove; none here.
- (NSArray<NSIndexPath *> *)indexPathsToDeleteForDecorationViewOfKind:(NSString *)elementKind API_AVAILABLE(ios(7.0));
/// The supplementary views of a kind to add; none here.
- (NSArray<NSIndexPath *> *)indexPathsToInsertForSupplementaryViewOfKind:(NSString *)elementKind API_AVAILABLE(ios(7.0));
/// The decoration views of a kind to add; none here.
- (NSArray<NSIndexPath *> *)indexPathsToInsertForDecorationViewOfKind:(NSString *)elementKind API_AVAILABLE(ios(7.0));
@end

@interface UICollectionViewLayout (UIEditingSymmetry)
/// The direction the layout was written for; left to right.
@property (nonatomic, readonly) UIUserInterfaceLayoutDirection developmentLayoutDirection;
/// Whether the layout is mirrored in the other direction; NO here.
@property (nonatomic, readonly) BOOL flipsHorizontallyInOppositeLayoutDirection;
@end

NS_ASSUME_NONNULL_END
