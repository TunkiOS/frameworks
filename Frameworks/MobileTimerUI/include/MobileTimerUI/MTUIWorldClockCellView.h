// Written for this project: Apple publishes no header for this. The names and types are those the Objective-C runtime lists on macOS 27.0.
#import <MobileTimerUI/MTUIDateLabel.h>

NS_ASSUME_NONNULL_BEGIN

/// The world clock's row for a city: its name, how far away its time is, and the time.
@interface MTUIWorldClockCellView : UIView
/// How high a row is.
@property (class, nonatomic, readonly) double defaultHeight;
/// Says which day it is somewhere and how many hours it is ahead, as in "Tomorrow, +9HRS".
+ (NSString *)dayAndTimeZoneOffsetStringFromDate:(NSDate *)date withTimeZoneOffset:(NSInteger)seconds timeZoneAbbreviation:(nullable NSString *)abbreviation spaceBeforeTimeDesignator:(BOOL)space;
/// The same. What the last argument changes isn't known.
+ (NSString *)dayAndTimeZoneOffsetStringFromDate:(NSDate *)date withTimeZoneOffset:(NSInteger)seconds timeZoneAbbreviation:(nullable NSString *)abbreviation spaceBeforeTimeDesignator:(BOOL)space hoursOnly:(BOOL)hoursOnly;

/// The label for the name, whose text is the program's to set.
@property (nonatomic, readonly) UILabel *nameLabel;
/// The label with the day and the hours.
@property (nonatomic, readonly) UILabel *combinedLabel;
/// The time.
@property (nonatomic, readonly) MTUIDigitalClockLabel *digitalClock;
/// Kept for the program.
@property (nonatomic, weak, nullable) id delegate;
/// Whether the time goes below the name, for large text.
@property (nonatomic) BOOL shouldStackViews;
/// Where the time is for.
- (void)setTimeZone:(NSTimeZone *)timeZone;
/// Hides the time while rows are edited.
- (void)setEditing:(BOOL)editing animated:(BOOL)animated;
/// Whether it follows the time.
@property (nonatomic, readonly) BOOL started;
/// Shows the time now, and goes on with it.
- (void)start;
/// Stays at the time it shows.
- (void)stop;
/// Shows the time now.
- (void)updateTime;
/// It is 2.
@property (nonatomic, readonly) NSInteger runMode;
/// How many seconds there are between updates.
- (NSTimeInterval)updateInterval;
/// The same for when it needn't be exact.
- (NSTimeInterval)coarseUpdateInterval;
@end

/// Whether there is room for the layout of the largest tablets.
FOUNDATION_EXPORT BOOL MTUIShouldUseLargePadLayout(void);

NS_ASSUME_NONNULL_END
