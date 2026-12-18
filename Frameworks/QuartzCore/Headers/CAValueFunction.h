#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The name of a function that turns numbers into a transform.
typedef NSString * CAValueFunctionName NS_TYPED_ENUM;

/// A rotation about the x axis, by an angle in radians.
static CAValueFunctionName const kCAValueFunctionRotateX NS_SWIFT_NAME(rotateX) = @"rotateX";
/// A rotation about the y axis, by an angle in radians.
static CAValueFunctionName const kCAValueFunctionRotateY NS_SWIFT_NAME(rotateY) = @"rotateY";
/// A rotation about the z axis, by an angle in radians.
static CAValueFunctionName const kCAValueFunctionRotateZ NS_SWIFT_NAME(rotateZ) = @"rotateZ";
/// A scale by three factors, x, y and z; one number alone scales all three axes.
static CAValueFunctionName const kCAValueFunctionScale NS_SWIFT_NAME(scale) = @"scale";
/// A scale on the x axis.
static CAValueFunctionName const kCAValueFunctionScaleX NS_SWIFT_NAME(scaleX) = @"scaleX";
/// A scale on the y axis.
static CAValueFunctionName const kCAValueFunctionScaleY NS_SWIFT_NAME(scaleY) = @"scaleY";
/// A scale on the z axis.
static CAValueFunctionName const kCAValueFunctionScaleZ NS_SWIFT_NAME(scaleZ) = @"scaleZ";
/// A translation by three numbers, x, y and z.
static CAValueFunctionName const kCAValueFunctionTranslate NS_SWIFT_NAME(translate) = @"translate";
/// A translation along the x axis.
static CAValueFunctionName const kCAValueFunctionTranslateX NS_SWIFT_NAME(translateX) = @"translateX";
/// A translation along the y axis.
static CAValueFunctionName const kCAValueFunctionTranslateY NS_SWIFT_NAME(translateY) = @"translateY";
/// A translation along the z axis.
static CAValueFunctionName const kCAValueFunctionTranslateZ NS_SWIFT_NAME(translateZ) = @"translateZ";

/// Turns the plain numbers of an animation into a transform, so that an
/// angle or a scale factor can be animated on its own. Create one by name.
NS_SWIFT_NAME(CAValueFunction)
@interface CAValueFunction : NSObject

- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// Makes the function with the name, as `+functionWithName:` does; nil when the name is not one of the constants.
- (nullable instancetype)initWithName:(CAValueFunctionName)name;
/// The function with the name, or nil when the name is not one of the constants.
+ (nullable CAValueFunction *)functionWithName:(CAValueFunctionName)name NS_SWIFT_NAME(function(withName:));

/// The name the function was made with.
@property (nonatomic, readonly, copy) CAValueFunctionName name;

/// The 16 entries of the 4x4 transform (row by row, m11 first) that the
/// function makes from its input numbers: one for the single-axis
/// functions, three (x, y, z) for translate and scale (scale also takes one
/// number for all axes). Too few inputs read as zero; extra ones are ignored.
- (NSArray<NSNumber *> *)_compatTransformEntriesForValues:(NSArray<NSNumber *> *)values;

@end

NS_ASSUME_NONNULL_END
