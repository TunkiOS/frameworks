#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The name of a function that turns numbers into a transform.
typedef NSString * CAValueFunctionName NS_TYPED_ENUM API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));

/// A rotation about the x axis, by an angle in radians.
extern CAValueFunctionName const kCAValueFunctionRotateX NS_SWIFT_NAME(rotateX) API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));
/// A rotation about the y axis, by an angle in radians.
extern CAValueFunctionName const kCAValueFunctionRotateY NS_SWIFT_NAME(rotateY) API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));
/// A rotation about the z axis, by an angle in radians.
extern CAValueFunctionName const kCAValueFunctionRotateZ NS_SWIFT_NAME(rotateZ) API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));
/// A scale by three factors, x, y and z; one number alone scales all three axes.
extern CAValueFunctionName const kCAValueFunctionScale NS_SWIFT_NAME(scale) API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));
/// A scale on the x axis.
extern CAValueFunctionName const kCAValueFunctionScaleX NS_SWIFT_NAME(scaleX) API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));
/// A scale on the y axis.
extern CAValueFunctionName const kCAValueFunctionScaleY NS_SWIFT_NAME(scaleY) API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));
/// A scale on the z axis.
extern CAValueFunctionName const kCAValueFunctionScaleZ NS_SWIFT_NAME(scaleZ) API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));
/// A translation by three numbers, x, y and z.
extern CAValueFunctionName const kCAValueFunctionTranslate NS_SWIFT_NAME(translate) API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));
/// A translation along the x axis.
extern CAValueFunctionName const kCAValueFunctionTranslateX NS_SWIFT_NAME(translateX) API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));
/// A translation along the y axis.
extern CAValueFunctionName const kCAValueFunctionTranslateY NS_SWIFT_NAME(translateY) API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));
/// A translation along the z axis.
extern CAValueFunctionName const kCAValueFunctionTranslateZ NS_SWIFT_NAME(translateZ) API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));

/// Turns the plain numbers of an animation into a transform, so that an
/// angle or a scale factor can be animated on its own. Create one by name.
NS_SWIFT_NAME(CAValueFunction)
API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1))
@interface CAValueFunction : NSObject <NSSecureCoding>
{
@protected
  NSString *_string;
  void *_impl;
}

- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// Makes the function with the name, as `+functionWithName:` does; nil when the name is not one of the constants.
- (nullable instancetype)initWithName:(CAValueFunctionName)name;
/// The function with the name, or nil when the name is not one of the constants.
+ (nullable instancetype)functionWithName:(CAValueFunctionName)name NS_SWIFT_NAME(function(withName:));

/// The name the function was made with.
@property (readonly) CAValueFunctionName name;

/// The 16 entries of the 4x4 transform (row by row, m11 first) that the
/// function makes from its input numbers: one for the single-axis
/// functions, three (x, y, z) for translate and scale (scale also takes one
/// number for all axes). Too few inputs read as zero; extra ones are ignored.
- (NSArray<NSNumber *> *)_compatTransformEntriesForValues:(NSArray<NSNumber *> *)values;

@end

NS_ASSUME_NONNULL_END
