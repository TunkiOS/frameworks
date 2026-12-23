#import <UIKit/UICalendarSelection.h>

NS_ASSUME_NONNULL_BEGIN

@class UICalendarSelectionMultiDate;

/// Told when days are added to or taken from a multiple-date selection.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@protocol UICalendarSelectionMultiDateDelegate <NSObject>
/// Sent when the user adds a day.
- (void)multiDateSelection:(UICalendarSelectionMultiDate *)selection didSelectDate:(NSDateComponents *)dateComponents;
/// Sent when the user takes a day away.
- (void)multiDateSelection:(UICalendarSelectionMultiDate *)selection didDeselectDate:(NSDateComponents *)dateComponents;
@optional
/// Whether a day can be added; every day can when not answered.
- (BOOL)multiDateSelection:(UICalendarSelectionMultiDate *)selection canSelectDate:(NSDateComponents *)dateComponents;
/// Whether a day can be taken away; every day can when not answered.
- (BOOL)multiDateSelection:(UICalendarSelectionMultiDate *)selection canDeselectDate:(NSDateComponents *)dateComponents;
@end

/// A selection of any number of days, each tap adding or taking away one.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UICalendarSelectionMultiDate : UICalendarSelection

/// The selected days, in the order they were given; set in code, the delegate is not told.
@property (nonatomic, copy) NSArray<NSDateComponents *> *selectedDates;
/// Sets the selected days.
- (void)setSelectedDates:(NSArray<NSDateComponents *> *)selectedDates animated:(BOOL)animated;
/// The object told about the selection, which is not retained.
@property (nonatomic, weak, nullable, readonly) id<UICalendarSelectionMultiDateDelegate> delegate;
/// Makes a selection with a delegate.
- (instancetype)initWithDelegate:(nullable id<UICalendarSelectionMultiDateDelegate>)delegate;

@end

NS_ASSUME_NONNULL_END
