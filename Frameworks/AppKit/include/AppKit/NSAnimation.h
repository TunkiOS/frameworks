#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

@protocol NSAnimationDelegate;

/// A change that runs for a set time: its progress goes from 0 to 1 in steps at its frame rate,
/// and its value follows the progress along its curve. A blocking animation runs to its end before
/// startAnimation returns; the others step on the current run loop.
@interface NSAnimation : NSObject <NSCopying, NSCoding>

/// Makes an animation of one second along the ease in-out curve.
- (instancetype)init;
/// Makes an animation of the duration, in seconds, along the curve.
- (instancetype)initWithDuration:(NSTimeInterval)duration animationCurve:(NSAnimationCurve)animationCurve NS_DESIGNATED_INITIALIZER;
/// Reads an animation from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// Starts the animation from its current progress, if the delegate agrees.
- (void)startAnimation;
/// Stops the animation where it is, and tells the delegate.
- (void)stopAnimation;
/// Whether the animation is running.
@property (getter=isAnimating, readonly) BOOL animating;

/// How far the animation has come, from 0 to 1. Setting it passes any progress marks between.
@property NSAnimationProgress currentProgress;
/// How long a run from start to end takes, in seconds.
@property NSTimeInterval duration;
/// Whether the animation blocks the caller or steps on the run loop.
@property NSAnimationBlockingMode animationBlockingMode;
/// Steps a second; zero means the default of sixty.
@property float frameRate;
/// The shape of the value against the progress.
@property NSAnimationCurve animationCurve;
/// The value at the current progress, from the delegate if it gives one, else along the curve.
@property (readonly) float currentValue;
/// The object told about starts, stops, ends and marks; not retained.
@property (nullable, weak) id<NSAnimationDelegate> delegate;

/// The progress values at which the delegate hears that a mark was reached, ascending.
@property (copy) NSArray<NSNumber *> *progressMarks;
/// Adds a progress mark.
- (void)addProgressMark:(NSAnimationProgress)progressMark;
/// Removes every mark at the value.
- (void)removeProgressMark:(NSAnimationProgress)progressMark;

/// Starts this animation when the other one reaches the progress.
- (void)startWhenAnimation:(NSAnimation *)animation reachesProgress:(NSAnimationProgress)startProgress;
/// Stops this animation when the other one reaches the progress.
- (void)stopWhenAnimation:(NSAnimation *)animation reachesProgress:(NSAnimationProgress)stopProgress;
/// Forgets the animation this one was to start with.
- (void)clearStartAnimation;
/// Forgets the animation this one was to stop with.
- (void)clearStopAnimation;

/// The run loop modes a nonblocking animation steps in; nil means the default, modal and event tracking modes.
@property (nullable, readonly, copy) NSArray<NSRunLoopMode> *runLoopModesForAnimating;

@end

/// What an animation tells its delegate, and what it may ask it.
@protocol NSAnimationDelegate <NSObject>
@optional
/// Whether the animation may start.
- (BOOL)animationShouldStart:(NSAnimation *)animation NS_SWIFT_NONISOLATED;
/// The animation was stopped before its end.
- (void)animationDidStop:(NSAnimation *)animation NS_SWIFT_NONISOLATED;
/// The animation reached its end.
- (void)animationDidEnd:(NSAnimation *)animation NS_SWIFT_NONISOLATED;
/// The value for a progress, in place of the curve's.
- (float)animation:(NSAnimation *)animation valueForProgress:(NSAnimationProgress)progress NS_SWIFT_NONISOLATED;
/// The animation passed one of its progress marks.
- (void)animation:(NSAnimation *)animation didReachProgressMark:(NSAnimationProgress)progress NS_SWIFT_NONISOLATED;
@end

/// An object whose property changes can be animated: changes made through its animator use the
/// animation found for the property's key.
@protocol NSAnimatablePropertyContainer
/// The object to make animated changes through.
- (instancetype)animator API_AVAILABLE(macos(10.5));
/// The animations by key, consulted before the class's defaults.
@property (readwrite, copy) NSDictionary<NSAnimatablePropertyKey, id> *animations API_AVAILABLE(macos(10.5));
/// The animation for the key: the object's own, or the class's default.
- (nullable id)animationForKey:(NSAnimatablePropertyKey)key API_AVAILABLE(macos(10.5));
/// The class's animation for the key, nil when it animates no such change.
+ (nullable id)defaultAnimationForKey:(NSAnimatablePropertyKey)key API_AVAILABLE(macos(10.5));
@end

/// An animation of the frames and visibility of views and windows, described by dictionaries with the
/// view animation keys. It runs half a second without blocking, unless told otherwise.
@interface NSViewAnimation : NSAnimation

/// Makes an animation of the described views and windows.
- (instancetype)initWithViewAnimations:(NSArray<NSDictionary<NSViewAnimationKey, id> *> *)viewAnimations;
/// The descriptions: a target, and optionally start and end frames and a fade effect.
@property (copy) NSArray<NSDictionary<NSViewAnimationKey, id> *> *viewAnimations;

@end

NS_ASSUME_NONNULL_END
