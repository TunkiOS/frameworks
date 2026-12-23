#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <QuartzCore/QuartzCore.h>

NS_ASSUME_NONNULL_BEGIN

/// How far, and which way, focus is about to move from an item, given to the
/// item while the user's finger rests on a remote's touch surface.
API_AVAILABLE(ios(12.0)) API_UNAVAILABLE(watchos)
@interface UIFocusMovementHint : NSObject <NSCopying>
/// The direction and nearness of the move, each component from -1 to 1.
@property (nonatomic, readonly) CGVector movementDirection;
/// The perspective the item is drawn with.
@property (nonatomic, readonly) CATransform3D perspectiveTransform;
/// The item's tilt, in radians about each axis.
@property (nonatomic, readonly) CGVector rotation;
/// How far the item shifts, in points.
@property (nonatomic, readonly) CGVector translation;
/// The whole transform the item is drawn with.
@property (nonatomic, readonly) CATransform3D interactionTransform;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// A hint of the direction, with a matching tilt and shift.
- (instancetype)initWithCompatMovementDirection:(CGVector)direction NS_DESIGNATED_INITIALIZER;
@end

NS_ASSUME_NONNULL_END
