// Written for this project: Apple publishes no header for these classes. The names and types are those the Objective-C runtime lists on
// macOS 27.0.
#import <Foundation/Foundation.h>
#import <MobileTimer/MTAlarm.h>
#import <NetAppsUtilities/NetAppsUtilities.h>

NS_ASSUME_NONNULL_BEGIN

/// Keeps the alarms of the program, and rings when it is time. All managers have the same alarms, sorted by the time of day.
///
/// Futures are finished when they are returned. There is never an alarm for sleep.
@interface MTAlarmManager : NSObject

/// Loads the alarms.
+ (void)warmUp;

/// A manager.
- (instancetype)init;
/// A manager. Nothing is told to Siri.
- (instancetype)initWithAppIntentDonations:(BOOL)donatesAppIntents;

/// Has all alarms.
- (NAFuture *)alarms;
/// Has all alarms.
- (NAFuture *)alarmsIncludingSleepAlarm:(BOOL)includeSleepAlarm;
/// All alarms.
- (NSArray<MTAlarm *> *)alarmsSync;
/// All alarms.
- (NSArray<MTAlarm *> *)alarmsSyncIncludingSleepAlarm:(BOOL)includeSleepAlarm;
/// How many alarms there are.
@property (nonatomic, readonly) NSUInteger alarmCount;
/// An alarm by its place, or nil.
- (nullable MTAlarm *)alarmAtIndex:(NSUInteger)index;
/// The place of an alarm, or NSNotFound.
- (NSUInteger)indexForAlarm:(nullable MTAlarm *)alarm;
/// The alarm with an identifier, as text.
- (nullable MTAlarm *)alarmWithIDString:(nullable NSString *)identifier;

/// Has the alarm that goes off first.
- (NAFuture *)nextAlarm;
/// The alarm that goes off first.
- (nullable MTAlarm *)nextAlarmSync;
/// Has the alarms that go off after a date, the first one first.
- (NAFuture *)nextAlarmsForDate:(NSDate *)date maxCount:(NSUInteger)maxCount;
/// The alarms that go off after a date, the first one first.
- (NSArray<MTAlarm *> *)nextAlarmsForDateSync:(NSDate *)date maxCount:(NSUInteger)maxCount;

/// Adds an alarm, and has it.
- (NAFuture *)addAlarm:(MTAlarm *)alarm;
/// Changes the alarm with the same identifier, and has it.
- (NAFuture *)updateAlarm:(MTAlarm *)alarm;
/// Removes an alarm, and has it.
- (NAFuture *)removeAlarm:(MTAlarm *)alarm;
/// Lets an alarm that rings go off again later.
- (NAFuture *)snoozeAlarmWithIdentifier:(NSString *)identifier;
/// Stops an alarm that rings, or its snooze.
- (NAFuture *)dismissAlarmWithIdentifier:(NSString *)identifier;

@end

/// Tells about alarms that were added.
FOUNDATION_EXPORT NSNotificationName const MTAlarmManagerAlarmsAdded;
/// Tells about alarms that were changed.
FOUNDATION_EXPORT NSNotificationName const MTAlarmManagerAlarmsUpdated;
/// Tells about alarms that were removed.
FOUNDATION_EXPORT NSNotificationName const MTAlarmManagerAlarmsRemoved;
/// Follows each of the three.
FOUNDATION_EXPORT NSNotificationName const MTAlarmManagerAlarmsChanged;
/// Tells about an alarm that goes off.
FOUNDATION_EXPORT NSNotificationName const MTAlarmManagerAlarmFired;
/// Tells that another alarm rings, or none does.
FOUNDATION_EXPORT NSNotificationName const MTAlarmManagerFiringAlarmChanged;
/// Tells about an alarm that was stopped.
FOUNDATION_EXPORT NSNotificationName const MTAlarmManagerFiringAlarmDismissed;
/// Tells that another alarm goes off first.
FOUNDATION_EXPORT NSNotificationName const MTAlarmManagerNextAlarmChanged;
/// Tells that everything may be different. A data source follows it, but a manager here never has a reason to post it.
FOUNDATION_EXPORT NSNotificationName const MTAlarmManagerStateReset;
/// The alarms that a notification is about.
FOUNDATION_EXPORT NSString *const MTAlarmManagerAlarmsKey;
/// The alarm that goes off first.
FOUNDATION_EXPORT NSString *const MTAlarmManagerNextAlarmKey;
/// The domain of an alarm manager's errors.
FOUNDATION_EXPORT NSErrorDomain const MTAlarmManagerErrorDomain;

@class MTAlarmDataSource;

/// What an observer of a data source may answer to.
@protocol MTAlarmDataSourceObserver <NSObject>
@optional
/// The alarms were loaded again.
- (void)dataSourceDidReload:(MTAlarmDataSource *)dataSource;
/// Alarms were added.
- (void)dataSource:(MTAlarmDataSource *)dataSource didAddAlarms:(NSArray<MTAlarm *> *)alarms;
/// Alarms were changed.
- (void)dataSource:(MTAlarmDataSource *)dataSource didUpdateAlarms:(NSArray<MTAlarm *> *)alarms;
/// Alarms were removed.
- (void)dataSource:(MTAlarmDataSource *)dataSource didRemoveAlarms:(NSArray<MTAlarm *> *)alarms;
@end

/// A manager's alarms for a list, which stay the same until the manager tells of a change.
///
/// Observers are told on the main thread, after the call that made the change.
@interface MTAlarmDataSource : NSObject

- (instancetype)init NS_UNAVAILABLE;
/// A list that is empty until it is loaded.
- (instancetype)initWithAlarmManager:(MTAlarmManager *)alarmManager NS_DESIGNATED_INITIALIZER;
/// Where the alarms are from.
@property (nonatomic, strong) MTAlarmManager *alarmManager;

/// Adds an observer, which isn't kept.
- (void)registerObserver:(id)observer;
/// Removes an observer.
- (void)unregisterObserver:(id)observer;

/// Loads the alarms. Has nothing of interest.
- (NAFuture *)reloadAlarms;

/// How many alarms there are.
@property (nonatomic, readonly) NSUInteger numberOfAlarms;
/// An alarm by its place, or nil.
- (nullable MTAlarm *)alarmAtRow:(NSUInteger)row;
/// The place of an alarm, or NSNotFound.
- (NSUInteger)rowForAlarm:(nullable MTAlarm *)alarm;
/// The same by its identifier.
- (NSUInteger)rowForAlarmWithID:(nullable NSUUID *)alarmID;

/// Adds an alarm to the manager, and loads all again.
- (NAFuture *)addAlarm:(MTAlarm *)alarm;
/// Changes an alarm of the manager, and loads all again.
- (NAFuture *)updateAlarm:(MTAlarm *)alarm;
/// Changes an alarm of the manager.
- (NAFuture *)updateAlarm:(MTAlarm *)alarm reload:(BOOL)reload;
/// Removes an alarm from the manager, and loads all again.
- (NAFuture *)removeAlarm:(MTAlarm *)alarm;

@end

NS_ASSUME_NONNULL_END
