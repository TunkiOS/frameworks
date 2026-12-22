#pragma once
#import <SpriteKit/SpriteKitBase.h>
/// How a keyframe sequence fills in values between two keyframes.
typedef NS_ENUM(NSInteger, SKInterpolationMode) {
    /// Blends evenly from one keyframe's value to the next.
    SKInterpolationModeLinear   = 1,
    /// Follows a smooth curve through the keyframes, so changes of speed are gradual.
    SKInterpolationModeSpline   = 2,
    /// Keeps each keyframe's value until the next keyframe's time, then jumps.
    SKInterpolationModeStep     = 3,
};
/// What a keyframe sequence gives for times before its first keyframe or after its last.
typedef NS_ENUM(NSInteger, SKRepeatMode) {
    /// Holds the first or last keyframe's value.
    SKRepeatModeClamp   = 1,
    /// Starts over, treating the keyframe times as one cycle.
    SKRepeatModeLoop    = 2,
};
NS_ASSUME_NONNULL_BEGIN
/// A list of values, each at a time, that can be read at any time in between. Emitters use them to change particle color, alpha and scale over a particle's life.
/// The values are NSNumbers or colors; times usually run from 0 to 1.
/// See https://developer.apple.com/documentation/spritekit/skkeyframesequence
SK_EXPORT @interface SKKeyframeSequence : NSObject <NSSecureCoding, NSCopying>
/// Makes a sequence from matching lists of values and times. Values other than NSNumbers and colors are logged as an error.
- (instancetype)initWithKeyframeValues:(NSArray*)values times:(NSArray<NSNumber*> *)times NS_DESIGNATED_INITIALIZER;
/// Makes an empty sequence; the capacity is only a hint.
- (instancetype)initWithCapacity:(NSUInteger)numItems;
/// Restores a sequence from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// The number of keyframes.
- (NSUInteger)count;
/// Adds a keyframe at the end of the list.
- (void)addKeyframeValue:(id)value time:(CGFloat)time;
/// Removes the last keyframe; does nothing on an empty sequence.
- (void)removeLastKeyframe;
/// Removes the keyframe at the index; an index past the end is ignored.
- (void)removeKeyframeAtIndex:(NSUInteger)index;
/// Replaces the value of the keyframe at the index; an index past the end is ignored.
- (void)setKeyframeValue:(id)value forIndex:(NSUInteger)index;
/// Replaces the time of the keyframe at the index; an index past the end is ignored.
- (void)setKeyframeTime:(CGFloat)time forIndex:(NSUInteger)index;
/// Replaces the value and time of the keyframe at the index; an index past the end is ignored.
- (void)setKeyframeValue:(id)value time:(CGFloat)time forIndex:(NSUInteger)index;
/// The value of the keyframe at the index; NSNull for an index past the end.
- (id)getKeyframeValueForIndex:(NSUInteger)index;
/// The time of the keyframe at the index; 0 for an index past the end.
- (CGFloat)getKeyframeTimeForIndex:(NSUInteger)index;
/// The value at a time, worked out from the keyframes with the interpolation and repeat modes: a color for a sequence of colors, otherwise an NSNumber. Nil for an empty sequence.
- (nullable id)sampleAtTime:(CGFloat)time;
/// How values between keyframes are worked out; linear by default.
@property (nonatomic) SKInterpolationMode interpolationMode;
/// What times outside the keyframes give; clamp by default.
@property (nonatomic) SKRepeatMode repeatMode;
@end
NS_ASSUME_NONNULL_END
