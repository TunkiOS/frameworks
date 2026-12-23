// Written for this project: Apple publishes no header for this. The names and types are those the Objective-C runtime lists on macOS 27.0.
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// A clock with hands. It is light by day, from 6 to 18, and dark by night.
@interface MTUIAnalogClockView : UIView
/// A clock in a style, or nil for a style that there isn't. The one there is, 1, is for cells.
+ (nullable MTUIAnalogClockView *)analogClockWithStyle:(NSInteger)style;
/// The class of a style's clocks.
+ (nullable Class)classForStyle:(NSInteger)style;
/// How large a style's clocks are, or zero.
+ (CGSize)sizeForStyle:(NSInteger)style;
/// The style of the class, or -1 without one.
+ (NSInteger)style;
/// How large the clocks of the class are.
+ (CGSize)clockSize;

/// Has something's `updateTime` called while time passes, as often as its `updateInterval` says. It isn't kept alive.
+ (void)registerClock:(id)clock;
/// Ends that.
+ (void)unregisterClock:(id)clock;
/// Whether something is registered.
+ (BOOL)isClockRegistered:(id)clock;

/// The style of the class.
@property (nonatomic, readonly) NSInteger style;
/// The time it shows. It is nil until one is set or the clock starts.
@property (nonatomic, strong, nullable) NSDate *time;
/// Shows a time, turning the hands there if asked.
- (void)setTime:(nullable NSDate *)time animated:(BOOL)animated;
/// Where the time is shown for. It is the system's at first.
@property (nonatomic, strong, null_resettable) NSTimeZone *timeZone;
/// The hour it shows, from 0 to 23.
@property (nonatomic, readonly) NSInteger hour;
/// The minute it shows.
@property (nonatomic, readonly) NSInteger minute;
/// Whether it is dark.
@property (nonatomic, readonly, getter=isNighttime) BOOL nighttime;
/// Has no effect here. It is -1 at first.
@property (nonatomic) NSInteger runMode;
/// Whether it goes.
@property (nonatomic, readonly, getter=isStarted) BOOL started;
/// Shows the time now, and goes on with it.
- (void)start;
/// Stays at the time it shows.
- (void)stop;
/// Shows the time now.
- (void)updateTime;
/// How many seconds there are between updates.
- (NSTimeInterval)updateInterval;
/// The same for when it needn't be exact.
- (NSTimeInterval)coarseUpdateInterval;
/// The view with the face.
@property (nonatomic, readonly) UIImageView *faceView;
@end

/// The clock of cells, with style 1.
@interface MTUICollectionCellAnalogClockView : MTUIAnalogClockView
@end

NS_ASSUME_NONNULL_END
