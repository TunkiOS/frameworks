#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const CalAttendeeStatusNeedsAction;
extern NSString *const CalAttendeeStatusAccepted;
extern NSString *const CalAttendeeStatusDeclined;
extern NSString *const CalAttendeeStatusTentative;

@interface CalAttendee : NSObject <NSCopying>
@property (readonly) NSURL *address API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (readonly) NSString *commonName API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (readonly) NSString *status API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@end

#ifdef __cplusplus
}
#endif
