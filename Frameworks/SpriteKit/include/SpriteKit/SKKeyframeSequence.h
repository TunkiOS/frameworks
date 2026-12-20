#pragma once
#import <SpriteKit/SpriteKitBase.h>
/// A set of related constants.
typedef NS_ENUM(NSInteger, SKInterpolationMode) {
    /// Interpolation mode linear.
    SKInterpolationModeLinear   = 1,
    /// Interpolation mode spline.
    SKInterpolationModeSpline   = 2,
    /// Interpolation mode step.
    SKInterpolationModeStep     = 3,
};
/// A set of related constants.
typedef NS_ENUM(NSInteger, SKRepeatMode) {
    /// Repeat mode clamp.
    SKRepeatModeClamp   = 1,
    /// Repeat mode loop.
    SKRepeatModeLoop    = 2,
};
NS_ASSUME_NONNULL_BEGIN
/// The keyframe sequence class.
SK_EXPORT @interface SKKeyframeSequence : NSObject <NSSecureCoding, NSCopying>
/// Instance method: init with keyframe values times.
- (instancetype)initWithKeyframeValues:(NSArray*)values times:(NSArray<NSNumber*> *)times NS_DESIGNATED_INITIALIZER;
/// Instance method: init with capacity.
- (instancetype)initWithCapacity:(NSUInteger)numItems;
/// Instance method: init with coder.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// Instance method: count.
- (NSUInteger)count;
/// Instance method: add keyframe value time.
- (void)addKeyframeValue:(id)value time:(CGFloat)time;
/// Instance method: remove last keyframe.
- (void)removeLastKeyframe;
/// Instance method: remove keyframe at index.
- (void)removeKeyframeAtIndex:(NSUInteger)index;
/// Instance method: set keyframe value for index.
- (void)setKeyframeValue:(id)value forIndex:(NSUInteger)index;
/// Instance method: set keyframe time for index.
- (void)setKeyframeTime:(CGFloat)time forIndex:(NSUInteger)index;
/// Instance method: set keyframe value time for index.
- (void)setKeyframeValue:(id)value time:(CGFloat)time forIndex:(NSUInteger)index;
/// Instance method: get keyframe value for index.
- (id)getKeyframeValueForIndex:(NSUInteger)index;
/// Instance method: get keyframe time for index.
- (CGFloat)getKeyframeTimeForIndex:(NSUInteger)index;
/// Instance method: sample at time.
- (nullable id)sampleAtTime:(CGFloat)time;
/// The interpolation mode.
@property (nonatomic) SKInterpolationMode interpolationMode;
/// The repeat mode.
@property (nonatomic) SKRepeatMode repeatMode;
@end
NS_ASSUME_NONNULL_END
