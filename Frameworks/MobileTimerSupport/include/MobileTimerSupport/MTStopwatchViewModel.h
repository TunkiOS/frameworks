// Written for this project: Apple publishes no header for these. The names and types are those the Objective-C runtime lists on
// macOS 27.0.
#import <Foundation/Foundation.h>
#import <MobileTimer/MobileTimer.h>

NS_ASSUME_NONNULL_BEGIN

/// Knows what time it is, for a stopwatch.
@protocol StopwatchDateProvider <NSObject>
/// The time.
- (NSDate *)date;
/// Changes the time, if it can be changed.
- (void)updateDate:(NSDate *)date;
@end

/// Knows the real time, which can't be changed.
@interface DefaultDateProvider : NSObject <StopwatchDateProvider>
@end

/// Shows a stopwatch.
@protocol StopwatchViewModelDelegate <NSObject>
/// The times are others: of this lap and of all, in seconds, each also as they should be shown.
- (void)didUpdateCurrentInterval:(NSTimeInterval)currentInterval
         adjustedCurrentInterval:(NSTimeInterval)adjustedCurrentInterval
                   totalInterval:(NSTimeInterval)totalInterval
           adjustedTotalInterval:(NSTimeInterval)adjustedTotalInterval
              isStopwatchRunning:(BOOL)isRunning
              isStopwatchStopped:(BOOL)isStopped;
/// Somebody else started it.
- (void)didStartLapTimer;
/// Somebody else paused it.
- (void)didPauseLapTimer;
/// It doesn't run anymore.
- (void)didPauseStopwatch;
/// Somebody else let it go on.
- (void)didResumeLapTimer;
/// Somebody else began another lap.
- (void)didLapLapTimer;
/// Somebody else set it back to zero.
- (void)didResetLapTimer;
/// Somebody else removed its laps.
- (void)didClearAllLaps;
/// Somebody else added a lap of some seconds.
- (void)didAddLap:(NSTimeInterval)lap;
@end

/// Makes a stopwatch run, and tells a delegate what to show. For the main thread.
///
/// What a stopwatch can't do in its state, such as another lap while it waits, does nothing.
@interface MTStopwatchViewModel : NSObject

- (instancetype)init NS_UNAVAILABLE;
/// A model for a stopwatch.
/// @param manager Hears of each change.
/// @param delegate Isn't kept.
/// @param dateProvider Without one, it is the real time.
/// @param registersForNotifications Whether to follow what others tell the manager about this stopwatch.
/// @param broadcastsUpdates Makes no difference here.
- (instancetype)initWithStopwatch:(MTStopwatch *)stopwatch
                          manager:(nullable MTStopwatchManager *)manager
                         delegate:(nullable id<StopwatchViewModelDelegate>)delegate
                     dateProvider:(nullable id<StopwatchDateProvider>)dateProvider
         registerForNotifications:(BOOL)registersForNotifications
                 broadcastUpdates:(BOOL)broadcastsUpdates NS_DESIGNATED_INITIALIZER;

/// The stopwatch as it is now.
@property (nonatomic, readonly, getter=getStopwatch) MTStopwatch *stopwatch;
/// Shows another stopwatch.
- (void)updateStopwatch:(MTStopwatch *)stopwatch;

/// Starts it from zero.
- (void)startLapTimer;
/// Lets it wait.
- (void)pauseLapTimer;
/// Lets it go on.
- (void)resumeLapTimer;
/// Begins another lap.
- (void)lapLapTimer;
/// Sets it back to zero, without laps.
- (void)resetLapTimer;
/// Adds a lap of some seconds.
- (void)addLap:(NSTimeInterval)lap;
/// Removes its laps, but not the time of the one that runs.
- (void)clearAllLaps;
/// The seconds of all laps before one.
- (NSTimeInterval)runningTotalForLap:(NSInteger)lap;

/// Tells the delegate the times once.
- (void)updateTime;
/// Tells the delegate the times over and over while the stopwatch runs.
- (void)updateWithDisplayLink;
/// Stops that.
- (void)invalidateDisplayLink;

@end

NS_ASSUME_NONNULL_END
