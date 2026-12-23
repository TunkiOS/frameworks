#import <UIKit/UIView.h>
#import <UIKit/UIFontDescriptor.h>
#import <UIKit/UICalendarSelection.h>
#import <UIKit/UICalendarSelectionSingleDate.h>
#import <UIKit/UICalendarSelectionMultiDate.h>
#import <UIKit/UICalendarSelectionWeekOfYear.h>
#import <UIKit/UICalendarViewDecoration.h>

NS_ASSUME_NONNULL_BEGIN

@class UICalendarView;

/// Gives a calendar view's days their decorations, and hears when it shows another month.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@protocol UICalendarViewDelegate <NSObject>
@optional
/// The decoration of a day, or nil for none; asked only when the view wants decorations.
- (nullable UICalendarViewDecoration *)calendarView:(UICalendarView *)calendarView decorationForDateComponents:(NSDateComponents *)dateComponents;
/// Sent after the view shows another month, with the month it showed before.
- (void)calendarView:(UICalendarView *)calendarView didChangeVisibleDateComponentsFrom:(NSDateComponents *)previousDateComponents API_AVAILABLE(ios(16.2));
@end

/// A month of days, with a header to move between months, from which the user picks dates.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UICalendarView : UIView

/// Makes a calendar view with no frame, showing the current month.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a calendar view in a frame, showing the current month.
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
/// Reads the view's own values from an archive; the calendar's settings start at their defaults.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The object asked for decorations, which is not retained.
@property (nonatomic, weak, nullable) id<UICalendarViewDelegate> delegate;
/// What tapping a day does; nil makes the days not selectable.
@property (nonatomic, strong, nullable) UICalendarSelection *selectionBehavior;
/// The locale for the month and weekday names.
@property (nonatomic, strong, nonnull) NSLocale *locale;
/// The calendar the days are laid out by; the current calendar by default.
@property (nonatomic, copy, nonnull) NSCalendar *calendar;
/// The time zone of the days, or nil for the calendar's own.
@property (nonatomic, strong, nullable) NSTimeZone *timeZone;
/// The design of the system font the view draws in.
@property (nonatomic, copy, nonnull) UIFontDescriptorSystemDesign fontDesign;
/// The dates the view can show; months outside it are not shown.
@property (nonatomic, copy, nonnull) NSDateInterval *availableDateRange;
/// The month shown, as era, year and month components.
@property (nonatomic, copy, nonnull) NSDateComponents *visibleDateComponents;
/// Shows another month.
- (void)setVisibleDateComponents:(NSDateComponents *)dateComponents animated:(BOOL)animated;
/// Whether days are given decorations; true by default.
@property (nonatomic, assign) BOOL wantsDateDecorations;
/// Asks the delegate again for the decorations of these days.
- (void)reloadDecorationsForDateComponents:(NSArray<NSDateComponents *> *)dates animated:(BOOL)animated;

@end

NS_ASSUME_NONNULL_END
