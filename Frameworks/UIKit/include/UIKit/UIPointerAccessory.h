#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIEdgeInsets.h>

NS_ASSUME_NONNULL_BEGIN

@class UIPointerShape;

/// A position of the offset and angle.
static inline UIPointerAccessoryPosition UIPointerAccessoryPositionMake(CGFloat offset, CGFloat angle) API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos) {
    return (UIPointerAccessoryPosition){ .offset = offset, .angle = angle };
}

/// A shape drawn beside the pointer, such as an arrow.
API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIPointerAccessory : NSObject <NSCopying>
/// Makes an empty object for the class's own factories to fill in.
- (instancetype)initWithCompatTag:(NSInteger)tag NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_compatTag:));
/// The accessory's outline.
@property (nonatomic, copy, readonly) UIPointerShape *shape NS_REFINED_FOR_SWIFT;
/// Where the accessory sits.
@property (nonatomic, readonly) UIPointerAccessoryPosition position NS_REFINED_FOR_SWIFT;
/// Whether the accessory turns to point along its angle; YES at first.
@property (nonatomic) BOOL orientationMatchesAngle;
/// An accessory of the shape at the position.
+ (instancetype)accessoryWithShape:(UIPointerShape *)shape position:(UIPointerAccessoryPosition)position NS_SWIFT_NAME(_compatAccessory(shape:position:));
/// An arrow at the position, pointing away from the pointer.
+ (instancetype)arrowAccessoryWithPosition:(UIPointerAccessoryPosition)position NS_REFINED_FOR_SWIFT;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

NS_ASSUME_NONNULL_END
