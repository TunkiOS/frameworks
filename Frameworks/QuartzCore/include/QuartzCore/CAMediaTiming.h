#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// How an object behaves before it starts and after it ends, as a name.
typedef NSString * CAMediaTimingFillMode NS_TYPED_ENUM API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));

/// Holds the first state before the begin time and the last state after the end.
extern CAMediaTimingFillMode const kCAFillModeBoth NS_SWIFT_NAME(both) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// Holds the first state before the begin time; nothing is held after the end.
extern CAMediaTimingFillMode const kCAFillModeBackwards NS_SWIFT_NAME(backwards) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// Holds the last state after the end; nothing is held before the begin time.
extern CAMediaTimingFillMode const kCAFillModeForwards NS_SWIFT_NAME(forwards) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// Has no effect before the begin time or after the end.
extern CAMediaTimingFillMode const kCAFillModeRemoved NS_SWIFT_NAME(removed) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));

/// The settings that place an object's own time on its parent's clock:
/// when it starts, how long one pass lasts, how fast it runs, how often
/// it repeats and what it shows outside its active period. An object's
/// local time is `(parent time - beginTime) * speed + timeOffset`.
API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1))
@protocol CAMediaTiming

/// When the object starts, in its parent's time; zero starts it at once.
@property CFTimeInterval beginTime;
/// How long one pass lasts, in seconds.
@property CFTimeInterval duration;
/// The rate of local time against the parent's; negative runs it backwards.
@property float speed;
/// How far into its local time the object starts.
@property CFTimeInterval timeOffset;
/// How many passes it makes, fractions allowed; zero means one, and infinity never stops.
@property float repeatCount;
/// How long it repeats for, in seconds, in place of a count; zero leaves the count in charge.
@property CFTimeInterval repeatDuration;
/// Whether every second pass runs backwards.
@property BOOL autoreverses;
/// What it shows before it begins and after it ends.
@property (copy) CAMediaTimingFillMode fillMode;

@end

NS_ASSUME_NONNULL_END
