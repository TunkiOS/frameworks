// Written for this project: Apple publishes no header for this. The names and types are those the Objective-C runtime lists on macOS 27.0.
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// What a ring is doing.
typedef NS_ENUM(NSInteger, MTUITimerCountdownState) {
    /// It is full, and nothing moves.
    MTUITimerCountdownStateStopped = 0,
    /// It gets shorter.
    MTUITimerCountdownStateRunning,
    /// It waits.
    MTUITimerCountdownStatePaused,
};

/// A ring that gets shorter while a timer runs.
@interface MTUITimerCountdownView : UIView
/// Makes one with the color of what remains, the color behind it, and how wide it is.
- (instancetype)initWithBarColor:(nullable UIColor *)barColor backgroundBarColor:(nullable UIColor *)backgroundBarColor barWidth:(double)barWidth;
/// The same with times.
- (instancetype)initWithBarColor:(nullable UIColor *)barColor backgroundBarColor:(nullable UIColor *)backgroundBarColor barWidth:(double)barWidth remainingTime:(double)remainingTime duration:(double)duration;
/// The color of what remains.
@property (strong, nullable) UIColor *barColor;
/// The color behind it.
@property (strong, nullable) UIColor *backgroundBarColor;
/// How wide the ring is.
@property double barWidth;
/// The seconds that remained when they were set. They don't change while the ring moves.
@property double remainingTime;
/// The seconds of a whole ring.
@property double duration;
/// What it is doing.
@property (readonly) MTUITimerCountdownState state;
/// Sets both times.
- (void)setAnimationRemainingTime:(double)remainingTime totalTime:(double)totalTime;
/// Whether it runs or is paused.
- (BOOL)isStarted;
/// Begins with the time that remains.
- (void)start;
/// Stays as it is.
- (void)pause;
/// Goes on, or begins.
- (void)resume;
/// Ends it.
- (void)stop;
/// The layer that the two others are in.
@property (strong) CALayer *mainLayer;
/// The whole ring.
@property (strong) CAShapeLayer *backgroundCircleLayer;
/// What remains of it.
@property (strong) CAShapeLayer *countdownCircleLayer;
@end

NS_ASSUME_NONNULL_END
