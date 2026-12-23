#import <Foundation/Foundation.h>
#import <UIKit/UIEdgeInsets.h>
#import <UIKit/UIView.h>

NS_ASSUME_NONNULL_BEGIN

/// An effect that moves a view's properties as the device tilts. A subclass
/// says which key paths change, and by how much, for a viewer's position.
API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIMotionEffect : NSObject <NSCopying, NSCoding>

/// Makes an effect.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reads an effect from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The key paths of the view to change, with the values to add to them, for
/// a viewer's offset from straight ahead (each axis from -1 to 1). The base
/// class changes nothing and answers nil.
- (nullable NSDictionary<NSString *, id> *)keyPathsAndRelativeValuesForViewerOffset:(UIOffset)viewerOffset;

@end

/// The axis a tilt is read along.
typedef NS_ENUM(NSInteger, UIInterpolatingMotionEffectType) {
    /// Left to right: the minimum is all the way left.
    UIInterpolatingMotionEffectTypeTiltAlongHorizontalAxis,
    /// Down to up: the minimum is all the way down.
    UIInterpolatingMotionEffectTypeTiltAlongVerticalAxis
} API_UNAVAILABLE(watchos);

/// An effect that moves one key path between two values as the device tilts
/// along one axis.
API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIInterpolatingMotionEffect : UIMotionEffect

/// Makes an effect for a key path of the view, read along an axis.
- (instancetype)initWithKeyPath:(NSString *)keyPath type:(UIInterpolatingMotionEffectType)type NS_DESIGNATED_INITIALIZER;
/// Reads an effect from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The key path changed.
@property (readonly, nonatomic) NSString *keyPath;
/// The axis read.
@property (readonly, nonatomic) UIInterpolatingMotionEffectType type;
/// The value added at one end of the axis: a number, or a value of a point,
/// size, rectangle, vector, offset or affine transform.
@property (nullable, strong, nonatomic) id minimumRelativeValue;
/// The value added at the other end of the axis.
@property (nullable, strong, nonatomic) id maximumRelativeValue;

@end

/// Effects applied together; the values of effects on one key path add up.
API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIMotionEffectGroup : UIMotionEffect
/// The effects in the group.
@property (nullable, copy, nonatomic) NSArray<__kindof UIMotionEffect *> *motionEffects;
@end

/// The motion effects of a view. With no device motion here, they are kept
/// and change nothing.
@interface UIView (UIViewMotionEffects)
/// Adds an effect, unless the view has it already.
- (void)addMotionEffect:(UIMotionEffect *)effect API_AVAILABLE(ios(7.0));
/// Takes an effect out of the view.
- (void)removeMotionEffect:(UIMotionEffect *)effect API_AVAILABLE(ios(7.0));
/// The view's effects, in the order they were added.
@property (copy, nonatomic) NSArray<__kindof UIMotionEffect *> *motionEffects API_AVAILABLE(ios(7.0));
@end

NS_ASSUME_NONNULL_END
