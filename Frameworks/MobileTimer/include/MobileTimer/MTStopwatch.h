// Written for this project: Apple publishes no header for these classes. The names and types are those the Objective-C runtime lists on
// macOS 27.0.
#import <Foundation/Foundation.h>
#import <NetAppsUtilities/NetAppsUtilities.h>

NS_ASSUME_NONNULL_BEGIN

/// What a stopwatch is doing.
typedef NS_ENUM(NSInteger, MTStopwatchState) {
    /// It is at zero.
    MTStopwatchStateStopped,
    /// It waits.
    MTStopwatchStatePaused,
    /// It runs.
    MTStopwatchStateRunning,
};

/// The state of a stopwatch. It only holds the values: MobileTimerSupport's MTStopwatchViewModel makes them run.
@interface MTStopwatch : NSObject <NSCopying, NSMutableCopying>

/// One at zero.
- (instancetype)init;
/// One at zero with an identifier.
- (instancetype)initWithId:(NSString *)identifier NS_DESIGNATED_INITIALIZER;

/// Its identifier, which copies keep.
@property (nonatomic, copy) NSString *identifier;
/// Its name.
@property (nonatomic, copy, nullable) NSString *title;
/// What it is doing.
@property (nonatomic) MTStopwatchState state;
/// When it last started to run, if it runs.
@property (nonatomic, copy, nullable) NSDate *startDate;
/// The seconds of this lap before that.
@property (nonatomic) NSTimeInterval offset;
/// The seconds of this lap when they were last shown.
@property (nonatomic) NSTimeInterval currentInterval;
/// The seconds of all laps before this one.
@property (nonatomic) NSTimeInterval previousLapsTotalInterval;
/// The seconds of each of these laps.
@property (nonatomic, copy) NSArray<NSNumber *> *laps;

/// The name of a state.
+ (NSString *)descriptionForState:(MTStopwatchState)state;

@end

/// A stopwatch that is meant to be changed. A copy of it is a plain one.
@interface MTMutableStopwatch : MTStopwatch
@end

/// Keeps the stopwatches of the program while it runs. All managers have the same ones.
///
/// Futures are finished when they are returned.
@interface MTStopwatchManager : NSObject

/// A manager.
- (instancetype)init;
/// Has all stopwatches. There is always one.
- (NAFuture *)getStopwatches;
/// Adds a stopwatch, and has it.
- (NAFuture *)createStopwatch:(MTStopwatch *)stopwatch;
/// Changes the stopwatch with the same identifier, and has it.
- (NAFuture *)updateStopwatch:(MTStopwatch *)stopwatch;
/// Removes a stopwatch, and has it.
- (NAFuture *)removeStopwatch:(MTStopwatch *)stopwatch;

/// Tells that a stopwatch started. `sender` did it.
- (NAFuture *)didStartLapTimerForStopwatch:(MTStopwatch *)stopwatch sender:(nullable id)sender;
/// Tells that a stopwatch waits.
- (NAFuture *)didPauseLapTimerForStopwatch:(MTStopwatch *)stopwatch sender:(nullable id)sender;
/// Tells that a stopwatch goes on.
- (NAFuture *)didResumeLapTimerForStopwatch:(MTStopwatch *)stopwatch sender:(nullable id)sender;
/// Tells that a stopwatch began another lap.
- (NAFuture *)didLapLapTimerForStopwatch:(MTStopwatch *)stopwatch sender:(nullable id)sender;
/// Tells that a stopwatch is at zero again.
- (NAFuture *)didResetLapTimerForStopwatch:(MTStopwatch *)stopwatch sender:(nullable id)sender;
/// Tells that a stopwatch has no laps anymore.
- (NAFuture *)didClearAllLapsForStopwatch:(MTStopwatch *)stopwatch sender:(nullable id)sender;
/// Tells that a stopwatch got a lap.
- (NAFuture *)didAddLap:(NSNumber *)lap forStopwatch:(MTStopwatch *)stopwatch sender:(nullable id)sender;

@end

/// Tells about a new stopwatch.
FOUNDATION_EXPORT NSNotificationName const MTStopwatchManagerStopwatchCreated;
/// Tells about a stopwatch that was changed.
FOUNDATION_EXPORT NSNotificationName const MTStopwatchManagerStopwatchUpdated;
/// Tells about a stopwatch that was removed.
FOUNDATION_EXPORT NSNotificationName const MTStopwatchManagerStopwatchDeleted;
/// Tells that a stopwatch started.
FOUNDATION_EXPORT NSNotificationName const MTStopwatchManagerDidStartLapTimer;
/// Tells that a stopwatch waits.
FOUNDATION_EXPORT NSNotificationName const MTStopwatchManagerDidPauseLapTimer;
/// Tells that a stopwatch goes on.
FOUNDATION_EXPORT NSNotificationName const MTStopwatchManagerDidResumeLapTimer;
/// Tells that a stopwatch began another lap.
FOUNDATION_EXPORT NSNotificationName const MTStopwatchManagerDidLapLapTimer;
/// Tells that a stopwatch is at zero again.
FOUNDATION_EXPORT NSNotificationName const MTStopwatchManagerDidResetLapTimer;
/// Tells that a stopwatch has no laps anymore.
FOUNDATION_EXPORT NSNotificationName const MTStopwatchManagerDidClearAllLaps;
/// Tells that a stopwatch got a lap.
FOUNDATION_EXPORT NSNotificationName const MTStopwatchManagerLapAdded;
/// The stopwatch that a notification is about.
FOUNDATION_EXPORT NSString *const MTStopwatchManagerStopwatchKey;

NS_ASSUME_NONNULL_END
