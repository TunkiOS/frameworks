#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// What a calendar view does when a date is tapped; one of the concrete selections below is used.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UICalendarSelection : NSObject

/// Asks the delegate again which dates can be selected, and redraws the calendar view.
- (void)updateSelectableDates;

/// Makes a selection; meant for the subclasses, as a plain selection does nothing. The SDK marks it
/// unavailable.
- (instancetype)init NS_DESIGNATED_INITIALIZER;

@end

NS_ASSUME_NONNULL_END
