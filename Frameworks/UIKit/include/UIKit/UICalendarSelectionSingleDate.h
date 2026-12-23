#import <UIKit/UICalendarSelection.h>

NS_ASSUME_NONNULL_BEGIN

@class UICalendarSelectionSingleDate;

/// Told when a single-date selection changes, and asked which dates can be picked.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@protocol UICalendarSelectionSingleDateDelegate <NSObject>
/// Sent when the user picks a date, or nil when the pick is taken away.
- (void)dateSelection:(UICalendarSelectionSingleDate *)selection didSelectDate:(nullable NSDateComponents *)dateComponents;
@optional
/// Whether a date can be picked; every date can when not answered.
- (BOOL)dateSelection:(UICalendarSelectionSingleDate *)selection canSelectDate:(nullable NSDateComponents *)dateComponents;
@end

/// A selection of at most one day.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UICalendarSelectionSingleDate : UICalendarSelection

/// The object told about the selection, which is not retained.
@property (nonatomic, weak, nullable, readonly) id<UICalendarSelectionSingleDateDelegate> delegate;
/// The selected day, or nil; set in code, the delegate is not told.
@property (nonatomic, copy, nullable) NSDateComponents *selectedDate;
/// Sets the selected day.
- (void)setSelectedDate:(nullable NSDateComponents *)selectedDate animated:(BOOL)animated;
/// Makes a selection with a delegate.
- (instancetype)initWithDelegate:(nullable id<UICalendarSelectionSingleDateDelegate>)delegate;

@end

NS_ASSUME_NONNULL_END
