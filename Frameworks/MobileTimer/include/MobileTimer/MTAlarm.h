// Written for this project: Apple publishes no header for these classes. The names and types are those the Objective-C runtime lists on
// macOS 27.0.
#import <Foundation/Foundation.h>
#import <MobileTimer/MTSound.h>

NS_ASSUME_NONNULL_BEGIN

/// The days of the week that an alarm repeats on.
typedef NS_OPTIONS(NSUInteger, MTAlarmRepeatSchedule) {
    /// Each Monday.
    MTAlarmRepeatScheduleMonday = 1 << 0,
    /// Each Tuesday.
    MTAlarmRepeatScheduleTuesday = 1 << 1,
    /// Each Wednesday.
    MTAlarmRepeatScheduleWednesday = 1 << 2,
    /// Each Thursday.
    MTAlarmRepeatScheduleThursday = 1 << 3,
    /// Each Friday.
    MTAlarmRepeatScheduleFriday = 1 << 4,
    /// Each Saturday.
    MTAlarmRepeatScheduleSaturday = 1 << 5,
    /// Each Sunday.
    MTAlarmRepeatScheduleSunday = 1 << 6,
};

/// An alarm for a time of day.
@interface MTAlarm : NSObject <NSCopying, NSMutableCopying>

/// One for this minute.
- (instancetype)init;
/// One for this minute.
+ (instancetype)alarm NS_SWIFT_NAME(now());
/// One for a time of day. It goes off once.
- (instancetype)initWithHour:(NSUInteger)hour minute:(NSUInteger)minute NS_DESIGNATED_INITIALIZER;
/// One for a time of day. It goes off once.
+ (instancetype)alarmWithHour:(NSUInteger)hour minute:(NSUInteger)minute NS_SWIFT_NAME(alarm(withHour:minute:));
/// How many minutes an alarm is quiet after a snooze.
+ (NSUInteger)defaultSnoozeDuration;

/// Its identifier, which copies keep.
@property (nonatomic, readonly) NSUUID *alarmID;
/// The same as text.
- (NSString *)alarmIDString;
/// The address that opens it in Clock.
@property (nonatomic, readonly) NSURL *alarmURL;

/// The hour, from 0 to 23.
@property (nonatomic) NSUInteger hour;
/// The minute.
@property (nonatomic) NSUInteger minute;
/// The days it repeats on. Without any, it goes off once.
@property (nonatomic) MTAlarmRepeatSchedule repeatSchedule;
/// Whether it repeats.
@property (nonatomic, readonly) BOOL repeats;
/// Whether it is on.
@property (nonatomic, getter=isEnabled) BOOL enabled;
/// What the person called it.
@property (nonatomic, copy, nullable) NSString *title;
/// What to call it.
@property (nonatomic, readonly) NSString *displayTitle;
/// What it sounds like.
@property (nonatomic, copy, nullable) MTSound *sound;

/// Whether the person may be woken later.
@property (nonatomic) BOOL allowsSnooze;
/// How many minutes later.
@property (nonatomic) NSUInteger snoozeDuration;
/// When it goes off again after a snooze.
@property (nonatomic, copy, nullable) NSDate *snoozeFireDate;
/// When it last went off.
@property (nonatomic, copy, nullable) NSDate *firedDate;
/// When the person last stopped it.
@property (nonatomic, copy, nullable) NSDate *dismissedDate;
/// When it was last changed.
@property (nonatomic, copy, nullable) NSDate *lastModifiedDate;
/// Whether it went off, and nobody did anything about it.
@property (nonatomic, readonly, getter=isFiring) BOOL firing;
/// Whether it waits to go off again.
@property (nonatomic, readonly, getter=isSnoozed) BOOL snoozed;

/// The next time for it to go off, even if it is off itself.
@property (nonatomic, readonly, nullable) NSDate *nextFireDate;
/// The same after some date.
- (nullable NSDate *)nextFireDateAfterDate:(NSDate *)date;

/// Whether another is the same in everything.
- (BOOL)isEqualToAlarm:(nullable MTAlarm *)alarm;
/// The same, except for when it was changed.
- (BOOL)isEqualIgnoringLastModifiedDate:(nullable MTAlarm *)alarm;
/// Puts the one with the earlier time of day first.
- (NSComparisonResult)compare:(MTAlarm *)alarm;

@end

/// An alarm that is meant to be changed. A copy of it is a plain one.
@interface MTMutableAlarm : MTAlarm
@end

NS_ASSUME_NONNULL_END
