// Written for this project: Apple publishes no header for these classes. The names and types are those the Objective-C runtime lists on
// macOS 27.0.
#import <Foundation/Foundation.h>
#import <MobileTimer/MTSound.h>

NS_ASSUME_NONNULL_BEGIN

/// What a timer is doing.
typedef NS_ENUM(NSUInteger, MTTimerState) {
    /// Nobody said.
    MTTimerStateUnknown,
    /// It hasn't begun, or is over.
    MTTimerStateStopped,
    /// It waits.
    MTTimerStatePaused,
    /// It runs.
    MTTimerStateRunning,
};

@class MTMutableTimer;

/// A timer that counts down.
@interface MTTimer : NSObject <NSCopying, NSMutableCopying>

/// One in the unknown state.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// One with all of its time.
- (instancetype)initWithState:(MTTimerState)state duration:(NSTimeInterval)duration;

/// Its identifier, which copies keep.
@property (nonatomic, readonly) NSUUID *timerID;
/// The same as text.
@property (nonatomic, readonly) NSString *timerIDString;
/// The address that opens it in Clock.
@property (nonatomic, readonly) NSURL *timerURL;

/// What it is doing. Setting it starts, pauses, goes on or stops.
@property (nonatomic) MTTimerState state;
/// How long it takes. It only changes while the timer is stopped.
@property (nonatomic) NSTimeInterval duration;
/// The seconds that are left.
@property (nonatomic, readonly) NSTimeInterval remainingTime;
/// When it will be over, if it runs.
@property (nonatomic, readonly, nullable) NSDate *fireDate;
/// What the person called it.
@property (nonatomic, copy, nullable) NSString *title;
/// What to call it.
@property (nonatomic, readonly) NSString *displayTitle;
/// Whether the person didn't name it.
@property (nonatomic, readonly) BOOL hasDefaultTitle;
/// What it sounds like when it is over.
@property (nonatomic, copy, nullable) MTSound *sound;
/// When it was last over.
@property (nonatomic, copy, nullable) NSDate *firedDate;
/// When the person stopped its sound.
@property (nonatomic, copy, nullable) NSDate *dismissedDate;
/// When it was last changed.
@property (nonatomic, copy, nullable) NSDate *lastModifiedDate;

/// The same timer in another state.
- (MTMutableTimer *)timerByUpdatingWithState:(MTTimerState)state;
/// The same timer, running from the beginning.
- (MTMutableTimer *)timerByRestarting;

/// Whether another is the same in everything.
- (BOOL)isEqualToTimer:(nullable MTTimer *)timer;
/// The same, except for when it was changed.
- (BOOL)isEqualIgnoringLastModifiedDate:(nullable MTTimer *)timer;
/// Puts the one with less time left first.
- (NSComparisonResult)compare:(MTTimer *)timer;

/// Whether a timer runs or waits.
+ (BOOL)isActiveTimer:(nullable MTTimer *)timer;
/// The name of a state.
+ (NSString *)descriptionForState:(MTTimerState)state;

@end

/// A timer that is meant to be changed. A copy of it is a plain one.
@interface MTMutableTimer : MTTimer
@end

/// How long a timer took, to use it again. Two are equal if their titles and times are.
@interface MTTimerDuration : NSObject <NSCopying>

- (instancetype)init NS_UNAVAILABLE;
/// One from now.
- (instancetype)initWithTitle:(nullable NSString *)title duration:(NSTimeInterval)duration;
/// One from now, with a sound.
- (instancetype)initWithTitle:(nullable NSString *)title duration:(NSTimeInterval)duration sound:(nullable MTSound *)sound;
/// One with everything. Without a sound, it has the one that new timers get.
- (instancetype)initWithTitle:(nullable NSString *)title
                     duration:(NSTimeInterval)duration
                        sound:(nullable MTSound *)sound
                 lastModified:(nullable NSDate *)lastModified NS_DESIGNATED_INITIALIZER;

/// What the person called the timer.
@property (nonatomic, strong, nullable) NSString *title;
/// How long it took.
@property (nonatomic) NSTimeInterval duration;
/// What it sounded like.
@property (nonatomic, strong, nullable) MTSound *sound;
/// When it was used.
@property (nonatomic, strong, nullable) NSDate *lastModified;

/// Whether another is for the same title and time.
- (BOOL)isEqualToDuration:(nullable MTTimerDuration *)duration;

@end

NS_ASSUME_NONNULL_END
