// Written for this project: Apple publishes no header for these classes. The names and types are those the Objective-C runtime lists on
// macOS 27.0.
#import <Foundation/Foundation.h>
#import <MobileTimer/MTTimer.h>
#import <NetAppsUtilities/NetAppsUtilities.h>

NS_ASSUME_NONNULL_BEGIN

/// Keeps the timers of the program, and rings when they are over. All managers have the same timers.
///
/// Futures are finished when they are returned.
@interface MTTimerManager : NSObject

/// Loads the timers.
+ (void)warmUp;
/// How long a new timer takes.
@property (class, nonatomic) NSTimeInterval defaultDuration;

/// A manager.
- (instancetype)init;
/// A manager. Nothing is told to Siri.
- (instancetype)initWithAppIntentDonations:(BOOL)donatesAppIntents;

/// Has all timers.
- (NAFuture *)timers;
/// All timers.
- (NSArray<MTTimer *> *)timersSync;
/// Has the timer with an identifier, as text.
- (NAFuture *)timerWithIdentifier:(NSString *)identifier;
/// The timer with an identifier, as text.
- (nullable MTTimer *)timerSyncWithIdentifier:(NSString *)identifier;
/// Has the timer that will be over first.
- (NAFuture *)nextTimer;

/// Adds a timer, and has it.
- (NAFuture *)addTimer:(MTTimer *)timer;
/// Changes the timer with the same identifier, and has it.
- (NAFuture *)updateTimer:(MTTimer *)timer;
/// Removes a timer, and has it.
- (NAFuture *)removeTimer:(MTTimer *)timer;
/// Stops the sound of a timer that is over.
- (NAFuture *)dismissTimerWithIdentifier:(NSString *)identifier;
/// Runs a timer again from the beginning.
- (NAFuture *)repeatTimerWithIdentifier:(NSString *)identifier;

/// Has the durations that were used, the last one first.
- (NAFuture *)recentDurations;
/// Has the durations that the person likes.
- (NAFuture *)favoriteDurations;
/// Has the durations to offer to everyone.
- (NAFuture *)defaultDurations;
/// Has the last duration.
- (NAFuture *)latestDuration;
/// Puts a duration first among those that were used.
- (NAFuture *)addRecentDuration:(MTTimerDuration *)duration;
/// Forgets that a duration was used.
- (NAFuture *)removeRecentDuration:(MTTimerDuration *)duration;
/// Adds a duration that the person likes.
- (NAFuture *)addFavoriteDuration:(MTTimerDuration *)duration;
/// Removes a duration that the person liked.
- (NAFuture *)removeFavoriteDuration:(MTTimerDuration *)duration;
/// Changes the last duration.
- (NAFuture *)saveLatestDuration:(MTTimerDuration *)duration;

@end

/// Tells about timers that were added.
FOUNDATION_EXPORT NSNotificationName const MTTimerManagerTimersAdded;
/// Tells about timers that were changed.
FOUNDATION_EXPORT NSNotificationName const MTTimerManagerTimersUpdated;
/// Tells about timers that were removed.
FOUNDATION_EXPORT NSNotificationName const MTTimerManagerTimersRemoved;
/// Follows each of the three.
FOUNDATION_EXPORT NSNotificationName const MTTimerManagerTimersChanged;
/// Tells about a timer that is over.
FOUNDATION_EXPORT NSNotificationName const MTTimerManagerTimerFired;
/// Tells that another timer rings, or none does.
FOUNDATION_EXPORT NSNotificationName const MTTimerManagerFiringTimerChanged;
/// Tells about a timer whose sound was stopped.
FOUNDATION_EXPORT NSNotificationName const MTTimerManagerFiringTimerDismissed;
/// Tells that another timer will be over first.
FOUNDATION_EXPORT NSNotificationName const MTTimerManagerNextTimerChanged;
/// Tells that everything may be different. A data source follows it, but a manager here never has a reason to post it.
FOUNDATION_EXPORT NSNotificationName const MTTimerManagerStateReset;
/// Tells about the durations that were used.
FOUNDATION_EXPORT NSNotificationName const MTTimerManagerRecentDurationsUpdated;
/// Tells about the durations that the person likes.
FOUNDATION_EXPORT NSNotificationName const MTTimerManagerFavoriteDurationsUpdated;
/// Tells about the last duration.
FOUNDATION_EXPORT NSNotificationName const MTTimerManagerLatestDurationUpdated;
/// The timers that a notification is about.
FOUNDATION_EXPORT NSString *const MTTimerManagerTimersKey;
/// The timer that will be over first.
FOUNDATION_EXPORT NSString *const MTTimerManagerNextTimerKey;
/// The durations that a notification is about.
FOUNDATION_EXPORT NSString *const MTTimerManagerDurationsKey;

@class MTTimerDataSource;

/// What an observer of a data source may answer to.
@protocol MTTimerDataSourceObserver <NSObject>
@optional
/// The timers were loaded again.
- (void)dataSourceDidReload:(MTTimerDataSource *)dataSource;
/// Timers were added.
- (void)dataSource:(MTTimerDataSource *)dataSource didAddTimers:(NSArray<MTTimer *> *)timers;
/// Timers were changed.
- (void)dataSource:(MTTimerDataSource *)dataSource didUpdateTimers:(NSArray<MTTimer *> *)timers;
/// Timers were removed.
- (void)dataSource:(MTTimerDataSource *)dataSource didRemoveTimers:(NSArray<MTTimer *> *)timers;
/// The durations that were used are others.
- (void)dataSourceDidReloadRecentDurations:(MTTimerDataSource *)dataSource;
/// The durations that the person likes are others.
- (void)dataSourceDidReloadFavoriteDurations:(MTTimerDataSource *)dataSource;
/// The last duration is another.
- (void)dataSourceDidReloadLatestDuration:(MTTimerDataSource *)dataSource;
@end

/// A manager's timers for a list, which stay the same until the manager tells of a change.
///
/// Observers are told on the main thread, after the call that made the change.
@interface MTTimerDataSource : NSObject

- (instancetype)init NS_UNAVAILABLE;
/// A list that is empty until it is loaded.
- (instancetype)initWithTimerManager:(MTTimerManager *)timerManager NS_DESIGNATED_INITIALIZER;
/// Where the timers are from.
@property (nonatomic, strong) MTTimerManager *timerManager;

/// Adds an observer, which isn't kept.
- (void)registerObserver:(id)observer;
/// Removes an observer.
- (void)unregisterObserver:(id)observer;

/// Loads the timers. Has nothing of interest.
- (NAFuture *)reloadTimers;
/// Loads the durations.
- (void)reloadTimerDurations;

/// How many timers there are.
@property (nonatomic, readonly) NSUInteger numberOfTimers;
/// How many of them run or wait.
@property (nonatomic, readonly) NSUInteger numberOfActiveTimers;
/// A timer by its place, or nil.
- (nullable MTTimer *)timerAtRow:(NSUInteger)row;
/// The same among those that run or wait.
- (nullable MTTimer *)activeTimerAtRow:(NSUInteger)row;
/// The place of a timer, or NSNotFound.
- (NSUInteger)rowForTimer:(nullable MTTimer *)timer;
/// The same by its identifier.
- (NSUInteger)rowForTimerWithID:(nullable NSUUID *)timerID;

/// Adds a timer to the manager, and loads all again.
- (NAFuture *)addTimer:(MTTimer *)timer;
/// Adds a timer to the manager.
- (NAFuture *)addTimer:(MTTimer *)timer reload:(BOOL)reload;
/// Changes a timer of the manager, and loads all again.
- (NAFuture *)updateTimer:(MTTimer *)timer;
/// Changes a timer of the manager.
- (NAFuture *)updateTimer:(MTTimer *)timer reload:(BOOL)reload;
/// Removes a timer from the manager, and loads all again.
- (NAFuture *)removeTimer:(MTTimer *)timer;

/// The durations that were used, the last one first.
- (NSArray<MTTimerDuration *> *)getRecentDurations;
/// The durations that the person likes.
- (NSArray<MTTimerDuration *> *)getFavoriteDurations;
/// The durations to offer to everyone.
- (NSArray<MTTimerDuration *> *)getDefaultDurations;
/// The last duration.
- (nullable MTTimerDuration *)getLatestDuration;

@end

NS_ASSUME_NONNULL_END
