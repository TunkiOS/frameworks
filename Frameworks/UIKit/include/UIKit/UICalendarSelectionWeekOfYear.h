#import <UIKit/UICalendarSelection.h>

NS_ASSUME_NONNULL_BEGIN

@class UICalendarSelectionWeekOfYear;

/// Told when a week selection changes, and asked which weeks can be picked.
API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@protocol UICalendarSelectionWeekOfYearDelegate <NSObject>
/// Sent when the user picks a week, or nil when the pick is taken away.
- (void)weekOfYearSelection:(UICalendarSelectionWeekOfYear *)selection didSelectWeekOfYear:(nullable NSDateComponents *)weekOfYearComponents;
@optional
/// Whether a week can be picked; every week can when not answered.
- (BOOL)weekOfYearSelection:(UICalendarSelectionWeekOfYear *)selection canSelectWeekOfYear:(nullable NSDateComponents *)weekOfYearComponents;
@end

/// A selection of at most one week, named by its year for weeks and its week of the year.
API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UICalendarSelectionWeekOfYear : UICalendarSelection

/// The selected week, or nil; set in code, the delegate is not told.
@property (nonatomic, nullable, copy) NSDateComponents *selectedWeekOfYear;
/// Sets the selected week.
- (void)setSelectedWeekOfYear:(nullable NSDateComponents *)selectedWeekOfYear animated:(BOOL)animated;
/// The object told about the selection, which is not retained.
@property (nonatomic, weak, nullable, readonly) id<UICalendarSelectionWeekOfYearDelegate> delegate;
/// Makes a selection with a delegate.
- (instancetype)initWithDelegate:(nullable id<UICalendarSelectionWeekOfYearDelegate>)delegate;

@end

NS_ASSUME_NONNULL_END
