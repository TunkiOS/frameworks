#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const CalCalendarTypeBirthday API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern NSString *const CalCalendarTypeCalDAV API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern NSString *const CalCalendarTypeLocal API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern NSString *const CalCalendarTypeSubscription API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern NSString *const CalCalendarTypeIMAP API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern NSString *const CalCalendarTypeExchange API_DEPRECATED("No longer supported.", macos(10.6, 10.8));

@interface CalCalendar : NSObject <NSCopying>
+ (id)calendar API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (copy) NSColor *color API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (copy) NSString *notes API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (copy) NSString *title API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (readonly) NSString *type API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (readonly) NSString *uid API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (readonly) BOOL isEditable API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@end

#ifdef __cplusplus
}
#endif
