#import <Foundation/Foundation.h>
#import <UIKit/UIDynamicBehavior.h>
#import <UIKit/UIView.h>
#import <UIKit/UICollectionViewLayout.h>

NS_ASSUME_NONNULL_BEGIN

/// What a dynamic animator tells as it stops and starts.
API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIDynamicAnimatorDelegate <NSObject>
@optional
/// Called when the animator starts moving items again.
- (void)dynamicAnimatorWillResume:(UIDynamicAnimator *)animator;
/// Called when every item has come to rest.
- (void)dynamicAnimatorDidPause:(UIDynamicAnimator *)animator;
@end

/// Moves items under the behaviours added to it, in the coordinates of a
/// reference view or a collection view layout.
API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIDynamicAnimator : NSObject
/// Makes an animator for subviews of a view.
- (instancetype)initWithReferenceView:(UIView *)view NS_DESIGNATED_INITIALIZER;
/// Adds a behaviour once.
- (void)addBehavior:(UIDynamicBehavior *)behavior;
/// Takes a behaviour out.
- (void)removeBehavior:(UIDynamicBehavior *)behavior;
/// Takes every behaviour out.
- (void)removeAllBehaviors;
/// The reference view, or nil for a layout's animator.
@property (nullable, nonatomic, readonly) UIView *referenceView;
/// The behaviours added.
@property (nonatomic, readonly, copy) NSArray<__kindof UIDynamicBehavior *> *behaviors;
/// The items of the behaviours whose frames meet a rectangle.
- (NSArray<id<UIDynamicItem>> *)itemsInRect:(CGRect)rect;
/// Takes an item's centre, bounds and transform as they are now.
- (void)updateItemUsingCurrentState:(id<UIDynamicItem>)item NS_SWIFT_NAME(updateItem(usingCurrentState:));
/// Whether items are moving.
@property (nonatomic, readonly, getter=isRunning) BOOL running;
/// Seconds of animation run so far.
@property (nonatomic, readonly) NSTimeInterval elapsedTime;
/// The object told of pauses; not retained.
@property (nullable, nonatomic, weak) id<UIDynamicAnimatorDelegate> delegate;
@end

/// Animators for the layout attributes of a collection view.
@interface UIDynamicAnimator (UICollectionViewAdditions)
/// Makes an animator whose items are a layout's attributes; the layout is
/// invalidated at each step.
- (instancetype)initWithCollectionViewLayout:(UICollectionViewLayout *)layout;
/// The animated attributes of a cell, if an item of a behaviour.
- (nullable UICollectionViewLayoutAttributes *)layoutAttributesForCellAtIndexPath:(NSIndexPath *)indexPath;
/// The animated attributes of a supplementary view.
- (nullable UICollectionViewLayoutAttributes *)layoutAttributesForSupplementaryViewOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath;
/// The animated attributes of a decoration view.
- (nullable UICollectionViewLayoutAttributes *)layoutAttributesForDecorationViewOfKind:(NSString *)decorationViewKind atIndexPath:(NSIndexPath *)indexPath;
@end

NS_ASSUME_NONNULL_END
