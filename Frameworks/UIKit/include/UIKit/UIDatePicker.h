#import <UIKit/UIControl.h>

NS_ASSUME_NONNULL_BEGIN

/// What a date picker chooses.
typedef NS_ENUM(NSInteger, UIDatePickerMode) {
    /// A time of day.
    UIDatePickerModeTime,
    /// A day.
    UIDatePickerModeDate,
    /// A day and a time.
    UIDatePickerModeDateAndTime,
    /// A length of time, in hours and minutes.
    UIDatePickerModeCountDownTimer,
    /// A month of a year.
    UIDatePickerModeYearAndMonth API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos),
} API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UIDatePicker.Mode);

/// How a date picker is shown.
typedef NS_ENUM(NSInteger, UIDatePickerStyle) {
    /// The best style for the mode and place.
    UIDatePickerStyleAutomatic,
    /// Spinning wheels.
    UIDatePickerStyleWheels,
    /// A label that opens an editor.
    UIDatePickerStyleCompact,
    /// The editor itself, in place.
    UIDatePickerStyleInline API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(tvos, watchos),
} API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(tvos, watchos);

/// A control for choosing a date, a time or a length of time.
API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(tvos, watchos)
NS_SWIFT_UI_ACTOR
@interface UIDatePicker : UIControl

- (instancetype)init NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
/// Reading a date picker from an archive is not written yet.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// What the picker chooses.
@property (nonatomic) UIDatePickerMode datePickerMode;
/// The locale the picker formats with; the current one unless set.
@property (nullable, nonatomic, strong) NSLocale *locale;
/// The calendar the picker counts with; the current one unless set.
@property (null_resettable, nonatomic, copy) NSCalendar *calendar;
/// The time zone; nil for the system's.
@property (nullable, nonatomic, strong) NSTimeZone *timeZone;
/// The chosen date, inside the limits.
@property (nonatomic, strong) NSDate *date;
/// The earliest date that can be chosen.
@property (nullable, nonatomic, strong) NSDate *minimumDate;
/// The latest date that can be chosen.
@property (nullable, nonatomic, strong) NSDate *maximumDate;
/// The chosen length of time in count-down mode.
@property (nonatomic) NSTimeInterval countDownDuration;
/// The step of the minutes, from 1 to 30 and dividing an hour.
@property (nonatomic) NSInteger minuteInterval;
/// Sets the date.
- (void)setDate:(NSDate *)date animated:(BOOL)animated;
/// The style asked for.
@property (nonatomic, readwrite, assign) UIDatePickerStyle preferredDatePickerStyle API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(tvos, watchos);
/// The style shown.
@property (nonatomic, readonly, assign) UIDatePickerStyle datePickerStyle API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(tvos, watchos);
/// Whether the date shown is rounded down to the minute interval.
@property (nonatomic) BOOL roundsToMinuteInterval API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos);

@end

NS_ASSUME_NONNULL_END
