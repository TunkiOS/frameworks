#import <Foundation/Foundation.h>
#import <AppKit/NSView.h>
#import <AppKit/NSCell.h>

@class NSProgress;

NS_ASSUME_NONNULL_BEGIN

/// The looks of a progress indicator.
typedef NS_ENUM(NSUInteger, NSProgressIndicatorStyle) {
    /// A horizontal bar.
    NSProgressIndicatorStyleBar = 0,
    /// A spinning wheel.
    NSProgressIndicatorStyleSpinning = 1,
} NS_SWIFT_NAME(NSProgressIndicator.Style);

/// Shows how far a task has come, between a minimum and a maximum, or that
/// it is going on without saying how far (indeterminate, the default). The
/// value stays inside the range. It keeps state only: an animation that is
/// started is a flag here, drawn by a platform backend.
NS_SWIFT_UI_ACTOR
@interface NSProgressIndicator : NSView

/// Makes an indeterminate bar with the range 0 to 100 and the value 0.
- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;
/// Makes an indicator with an empty frame.
- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// Whether the indicator shows activity without a value.
@property (getter=isIndeterminate) BOOL indeterminate;
/// The size the indicator is drawn in.
@property NSControlSize controlSize;
/// The value, always inside the range.
@property double doubleValue;
/// Adds to the value, keeping it inside the range.
- (void)incrementBy:(double)delta;
/// The value of an empty bar. Changing it does not move the value.
@property double minValue;
/// The value of a full bar. Changing it does not move the value.
@property double maxValue;
/// The look of the indicator.
@property NSProgressIndicatorStyle style;
/// Whether the indicator is shown while it is not animating. Yes.
@property (getter=isDisplayedWhenStopped) BOOL displayedWhenStopped;
/// Whether a threaded animation is requested; kept as set.
@property BOOL usesThreadedAnimation;
/// A progress the indicator follows: its fraction completed sets the value on the range 0 to 100, and an unknown total makes the indicator indeterminate.
@property (nullable, strong) NSProgress *observedProgress;
/// Starts the animation.
- (void)startAnimation:(nullable id)sender;
/// Stops the animation.
- (void)stopAnimation:(nullable id)sender;
/// Keeps the frame: the indicator has no preferred size here.
- (void)sizeToFit;
/// Whether the bar has a bezel; yes at first.
@property (getter=isBezeled) BOOL bezeled API_DEPRECATED("The bezeled property is not respected on 10.15 and later", macos(10.0, 14.0));

@end

NS_ASSUME_NONNULL_END
