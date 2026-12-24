#import <Foundation/Foundation.h>
#import <AppKit/NSControl.h>
#import <AppKit/NSActionCell.h>

NS_ASSUME_NONNULL_BEGIN

/// The look of a date picker.
typedef NS_ENUM(NSUInteger, NSDatePickerStyle) {
    /// A text field with a stepper.
    NSDatePickerStyleTextFieldAndStepper = 0,
    /// A clock and a calendar.
    NSDatePickerStyleClockAndCalendar = 1,
    /// A text field.
    NSDatePickerStyleTextField = 2,
} NS_SWIFT_NAME(NSDatePicker.Style);

/// The parts of a date and time a picker shows.
typedef NS_OPTIONS(NSUInteger, NSDatePickerElementFlags) {
    /// Hour and minute.
    NSDatePickerElementFlagHourMinute = 0x000c,
    /// Hour, minute and second.
    NSDatePickerElementFlagHourMinuteSecond = 0x000e,
    /// The time zone.
    NSDatePickerElementFlagTimeZone = 0x0010,
    /// Year and month.
    NSDatePickerElementFlagYearMonth = 0x00c0,
    /// Year, month and day.
    NSDatePickerElementFlagYearMonthDay = 0x00e0,
    /// The era.
    NSDatePickerElementFlagEra = 0x0100,
} NS_SWIFT_NAME(NSDatePicker.ElementFlags);

/// Whether a picker takes one date or a range.
typedef NS_ENUM(NSUInteger, NSDatePickerMode) {
    /// One date.
    NSDatePickerModeSingle = 0,
    /// A start and a length.
    NSDatePickerModeRange = 1,
} NS_SWIFT_NAME(NSDatePicker.Mode);

/// The cell of a date picker: a date inside optional limits and how it is
/// shown. A new one holds the current time.
NS_SWIFT_UI_ACTOR
@interface NSDatePickerCell : NSActionCell

/// Makes a cell holding the current time.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a cell holding the current time; the text is not shown.
- (instancetype)initTextCell:(NSString *)string NS_DESIGNATED_INITIALIZER;
/// Makes a cell holding the current time; the image is not shown.
- (instancetype)initImageCell:(nullable NSImage *)image NS_DESIGNATED_INITIALIZER;

/// The look.
@property NSDatePickerStyle datePickerStyle;
/// Whether one date or a range is taken.
@property NSDatePickerMode datePickerMode;
/// The parts shown; year, month, day, hour, minute and second at first.
@property NSDatePickerElementFlags datePickerElements;
/// The calendar, or nil for the user's.
@property (nullable, copy) NSCalendar *calendar;
/// The locale, or nil for the user's.
@property (nullable, copy) NSLocale *locale;
/// The time zone, or nil for the user's.
@property (nullable, copy) NSTimeZone *timeZone;
/// The date, kept inside the limits.
@property (copy) NSDate *dateValue;
/// The length of the range in range mode.
@property NSTimeInterval timeInterval;
/// The earliest date, or nil.
@property (nullable, copy) NSDate *minDate;
/// The latest date, or nil.
@property (nullable, copy) NSDate *maxDate;
/// Whether the calendar is shown in a popover.
@property BOOL presentsCalendarOverlay;
/// Whether the background is drawn.
@property BOOL drawsBackground;
/// Makes a cell from an archive.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The color of the date's text.
@property (copy) NSColor *textColor API_UNAVAILABLE(macCatalyst);
/// The color behind the date.
@property (copy) NSColor *backgroundColor API_UNAVAILABLE(macCatalyst);

@end

/// Shows and sets a date and time. It is a control over a date picker cell:
/// the date stays inside the minimum and maximum.
NS_SWIFT_UI_ACTOR
@interface NSDatePicker : NSControl

/// Makes a picker holding the current time.
- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;
/// Makes a picker with an empty frame.
- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// The look.
@property NSDatePickerStyle datePickerStyle;
/// Whether the picker has a bezel; yes at first.
@property (getter=isBezeled) BOOL bezeled;
/// Whether the picker has a border.
@property (getter=isBordered) BOOL bordered;
/// Whether the background is drawn.
@property BOOL drawsBackground;
/// Whether one date or a range is taken.
@property NSDatePickerMode datePickerMode;
/// The parts shown.
@property NSDatePickerElementFlags datePickerElements;
/// The calendar, or nil for the user's.
@property (nullable, copy) NSCalendar *calendar;
/// The locale, or nil for the user's.
@property (nullable, copy) NSLocale *locale;
/// The time zone, or nil for the user's.
@property (nullable, copy) NSTimeZone *timeZone;
/// The date, kept inside the limits.
@property (copy) NSDate *dateValue;
/// The length of the range in range mode.
@property NSTimeInterval timeInterval;
/// The earliest date, or nil.
@property (nullable, copy) NSDate *minDate;
/// The latest date, or nil.
@property (nullable, copy) NSDate *maxDate;
/// Whether the calendar is shown in a popover.
@property BOOL presentsCalendarOverlay;
/// The object asked to check dates; not retained.
@property (weak, nullable) id<NSDatePickerCellDelegate> delegate;

@end

NS_ASSUME_NONNULL_END
