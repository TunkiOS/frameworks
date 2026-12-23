#import <Foundation/Foundation.h>
#import <UIKit/UIView.h>
#import <UIKit/UIGeometry.h>

NS_ASSUME_NONNULL_BEGIN

/// Snapshots of a part of a view.
@interface UIView (UISnapshotting)
/// A view showing an image of a rectangle of this one, in its bounds'
/// coordinates, that stretches between the cap insets when resized. Nil
/// for an empty rectangle.
- (nullable UIView *)resizableSnapshotViewFromRect:(CGRect)rect afterScreenUpdates:(BOOL)afterUpdates withCapInsets:(UIEdgeInsets)capInsets API_AVAILABLE(ios(7.0), macCatalyst(13.1));
@end

/// The radii a view's corners are drawn with.
@interface UIView (UICornerRadii)
/// The largest radius among the corners given, from the view's corner
/// configuration; views here have none, so it is 0.
- (CGFloat)effectiveRadiusForCorner:(UIRectCorner)corner NS_SWIFT_NAME(effectiveRadius(corner:)) API_AVAILABLE(ios(26.0), macCatalyst(26.0));
@end

NS_ASSUME_NONNULL_END
