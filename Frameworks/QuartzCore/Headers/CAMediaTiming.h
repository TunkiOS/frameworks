#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// How an object behaves before it starts and after it ends, as a name.
typedef NSString * CAMediaTimingFillMode NS_TYPED_ENUM;

/// Holds the first state before the begin time and the last state after the end.
static CAMediaTimingFillMode const kCAFillModeBoth NS_SWIFT_NAME(both) = @"both";
/// Holds the first state before the begin time; nothing is held after the end.
static CAMediaTimingFillMode const kCAFillModeBackwards NS_SWIFT_NAME(backwards) = @"backwards";
/// Holds the last state after the end; nothing is held before the begin time.
static CAMediaTimingFillMode const kCAFillModeForwards NS_SWIFT_NAME(forwards) = @"forwards";
/// Has no effect before the begin time or after the end.
static CAMediaTimingFillMode const kCAFillModeRemoved NS_SWIFT_NAME(removed) = @"removed";

/// The settings that place an object's own time on its parent's clock:
/// when it starts, how long one pass lasts, how fast it runs, how often
/// it repeats and what it shows outside its active period. An object's
/// local time is `(parent time - beginTime) * speed + timeOffset`.
@protocol CAMediaTiming

/// When the object starts, in its parent's time; zero starts it at once.
@property (nonatomic) CFTimeInterval beginTime;
/// How long one pass lasts, in seconds.
@property (nonatomic) CFTimeInterval duration;
/// The rate of local time against the parent's; negative runs it backwards.
@property (nonatomic) float speed;
/// How far into its local time the object starts.
@property (nonatomic) CFTimeInterval timeOffset;
/// How many passes it makes, fractions allowed; zero means one, and infinity never stops.
@property (nonatomic) float repeatCount;
/// How long it repeats for, in seconds, in place of a count; zero leaves the count in charge.
@property (nonatomic) CFTimeInterval repeatDuration;
/// Whether every second pass runs backwards.
@property (nonatomic) BOOL autoreverses;
/// What it shows before it begins and after it ends.
@property (nonatomic, copy) CAMediaTimingFillMode fillMode;

@end

NS_ASSUME_NONNULL_END
