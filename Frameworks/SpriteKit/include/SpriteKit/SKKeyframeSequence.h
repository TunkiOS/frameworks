#pragma once
#import <SpriteKit/SpriteKitBase.h>
/// Ways of interpolating between keyframes.
typedef NS_ENUM(NSInteger, SKInterpolationMode) {
    /// Values change in a straight line between neighboring keyframes.
    SKInterpolationModeLinear   = 1,
    /// Values follow a smooth curve through the keyframes.
    SKInterpolationModeSpline   = 2,
    /// Values hold at each keyframe until the next one is reached.
    SKInterpolationModeStep     = 3,
};
/// Ways of interpolating between keyframes.
typedef NS_ENUM(NSInteger, SKRepeatMode) {
    /// Sampling outside the time range returns the first or last keyframe value.
    SKRepeatModeClamp   = 1,
    /// Sampling outside the time range wraps around to repeat the sequence.
    SKRepeatModeLoop    = 2,
};
NS_ASSUME_NONNULL_BEGIN
/// An ordered list of values at specific times that can be sampled with interpolation.
SK_EXPORT @interface SKKeyframeSequence : NSObject <NSSecureCoding, NSCopying>
/// Initializes a sequence from parallel arrays of values and their times, which are normalized from 0 to 1.
- (instancetype)initWithKeyframeValues:(NSArray*)values times:(NSArray<NSNumber*> *)times NS_DESIGNATED_INITIALIZER;
/// Initializes an empty sequence with room reserved for the given number of keyframes.
- (instancetype)initWithCapacity:(NSUInteger)numItems;
/// Initializes a sequence by decoding it from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// Returns the number of keyframes in the sequence.
- (NSUInteger)count;
/// Appends a keyframe with the given value and time.
- (void)addKeyframeValue:(id)value time:(CGFloat)time;
/// Removes the last keyframe.
- (void)removeLastKeyframe;
/// Removes the keyframe at the given index.
- (void)removeKeyframeAtIndex:(NSUInteger)index;
/// Replaces the value of the keyframe at the given index.
- (void)setKeyframeValue:(id)value forIndex:(NSUInteger)index;
/// Replaces the time of the keyframe at the given index.
- (void)setKeyframeTime:(CGFloat)time forIndex:(NSUInteger)index;
/// Replaces both the value and the time of the keyframe at the given index.
- (void)setKeyframeValue:(id)value time:(CGFloat)time forIndex:(NSUInteger)index;
/// Returns the value of the keyframe at the given index.
- (id)getKeyframeValueForIndex:(NSUInteger)index;
/// Returns the time of the keyframe at the given index.
- (CGFloat)getKeyframeTimeForIndex:(NSUInteger)index;
/// Returns the interpolated value at the given time, or nil if the sequence has no keyframes.
- (nullable id)sampleAtTime:(CGFloat)time;
/// How values are interpolated between keyframes.
@property (nonatomic) SKInterpolationMode interpolationMode;
/// How sampling behaves for times outside the keyframe range.
@property (nonatomic) SKRepeatMode repeatMode;
@end
NS_ASSUME_NONNULL_END
