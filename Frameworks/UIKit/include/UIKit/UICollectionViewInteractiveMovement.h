#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UICollectionView.h>
#import <UIKit/UICollectionViewLayoutInvalidationContext.h>
#import <UIKit/UIDataSourceTranslating.h>

NS_ASSUME_NONNULL_BEGIN

@class UINib;

/// The block a collection view calls when an interactive change of layout ends.
typedef void (^UICollectionViewLayoutInteractiveTransitionCompletion)(BOOL completed, BOOL finished) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UICollectionView.LayoutInteractiveTransitionCompletion);

@interface UICollectionView (UICollectionViewInteractiveMovement)
/// Starts moving an item with the user's finger; NO when the data source cannot move it.
- (BOOL)beginInteractiveMovementForItemAtIndexPath:(NSIndexPath *)indexPath API_AVAILABLE(ios(9.0));
/// Moves the item being moved to a point, and to the place under it.
- (void)updateInteractiveMovementTargetPosition:(CGPoint)targetPosition API_AVAILABLE(ios(9.0));
/// Puts the item being moved at its new place, telling the data source.
- (void)endInteractiveMovement API_AVAILABLE(ios(9.0));
/// Puts the item being moved back where it was.
- (void)cancelInteractiveMovement API_AVAILABLE(ios(9.0));
@end

@interface UICollectionView (UICollectionViewInteractiveTransition)
/// Starts changing to a layout through a transition layout that the caller moves along.
- (UICollectionViewTransitionLayout *)startInteractiveTransitionToCollectionViewLayout:(UICollectionViewLayout *)layout completion:(nullable UICollectionViewLayoutInteractiveTransitionCompletion)completion API_AVAILABLE(ios(7.0));
/// Ends the change on the new layout.
- (void)finishInteractiveTransition API_AVAILABLE(ios(7.0));
/// Ends the change on the old layout.
- (void)cancelInteractiveTransition API_AVAILABLE(ios(7.0));
@end

@interface UICollectionView (UICollectionViewNibs)
/// Registers the nib cells are loaded from for an identifier; nil takes it away.
- (void)registerNib:(nullable UINib *)nib forCellWithReuseIdentifier:(NSString *)identifier;
/// Registers the nib supplementary views of a kind are loaded from for an identifier; nil takes it away.
- (void)registerNib:(nullable UINib *)nib forSupplementaryViewOfKind:(NSString *)kind withReuseIdentifier:(NSString *)identifier;
@end

/// The presentation values of a collection view are the data source's: no change is ever waiting.
@interface UICollectionView (UICollectionViewPresentationValues) <UIDataSourceTranslating>
@end

NS_ASSUME_NONNULL_END
