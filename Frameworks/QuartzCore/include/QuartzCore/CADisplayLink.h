#import <Foundation/Foundation.h>
#import <QuartzCore/CABase.h>

NS_ASSUME_NONNULL_BEGIN

/// A timer that calls its target once for each frame of the display, while
/// it is added to a run loop and not paused. There is one display, which
/// runs at 60 frames a second.
API_AVAILABLE(macos(14.0), ios(3.1), macCatalyst(13.1))
@interface CADisplayLink : NSObject
{
@private
  void *_impl;
}

/// Makes a link that sends `selector` to `target` each frame. The selector
/// takes the link: `- (void)step:(CADisplayLink *)link`. The link keeps the
/// target until it is invalidated.
+ (CADisplayLink *)displayLinkWithTarget:(id)target selector:(SEL)sel NS_SWIFT_NAME(displayLink(target:selector:));

/// Starts the calls on a run loop, in a mode. The run loop keeps the link
/// until it is invalidated.
- (void)addToRunLoop:(NSRunLoop *)runloop forMode:(NSRunLoopMode)mode;
/// Stops the calls and lets go of the target and the run loop.
- (void)removeFromRunLoop:(NSRunLoop *)runloop forMode:(NSRunLoopMode)mode;
/// Stops the calls for good and lets go of the target.
- (void)invalidate;

/// When the last frame was called for, in seconds on the media clock.
@property (readonly, nonatomic) CFTimeInterval timestamp;
/// The time between frames, in seconds.
@property (readonly, nonatomic) CFTimeInterval duration;
/// When the next frame is due, in seconds on the media clock.
@property (readonly, nonatomic) CFTimeInterval targetTimestamp API_AVAILABLE(ios(10.0), tvos(10.0)) API_UNAVAILABLE(watchos);

/// Whether the calls are held back; no at first.
@property (getter=isPaused, nonatomic) BOOL paused;
/// The display frames between calls; 1 at first.
@property (nonatomic) NSInteger frameInterval API_DEPRECATED("Use preferredFramesPerSecond", ios(3.1, 10.0), tvos(9.0, 10.0));
/// The calls a second wanted, at most the display's; 0 for the display's rate.
@property (nonatomic) NSInteger preferredFramesPerSecond API_DEPRECATED_WITH_REPLACEMENT("preferredFrameRateRange", ios(10.0, API_TO_BE_DEPRECATED), tvos(10.0, API_TO_BE_DEPRECATED));
/// The range of rates wanted; the preferred rate, else the maximum, sets the frames a second.
@property (nonatomic) CAFrameRateRange preferredFrameRateRange API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);

@end

NS_ASSUME_NONNULL_END
