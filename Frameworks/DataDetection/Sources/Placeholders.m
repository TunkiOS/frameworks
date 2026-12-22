// Placeholder bodies for what DataDetection declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <DataDetection/DataDetection.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "DataDetection: %s is not implemented\n", name);
    abort();
}


@implementation DDMatch
- (NSString *)matchedString { Stop(__func__); }
@end

@implementation DDMatchCalendarEvent
- (BOOL)isAllDay { Stop(__func__); }
- (NSDate *)startDate { Stop(__func__); }
- (NSTimeZone *)startTimeZone { Stop(__func__); }
- (NSDate *)endDate { Stop(__func__); }
- (NSTimeZone *)endTimeZone { Stop(__func__); }
@end

@implementation DDMatchEmailAddress
- (NSString *)emailAddress { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
@end

@implementation DDMatchFlightNumber
- (NSString *)airline { Stop(__func__); }
- (NSString *)flightNumber { Stop(__func__); }
@end

@implementation DDMatchLink
- (NSURL *)URL { Stop(__func__); }
@end

@implementation DDMatchMoneyAmount
- (NSString *)currency { Stop(__func__); }
- (double)amount { Stop(__func__); }
@end

@implementation DDMatchPhoneNumber
- (NSString *)phoneNumber { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
@end

@implementation DDMatchPostalAddress
- (NSString *)street { Stop(__func__); }
- (NSString *)city { Stop(__func__); }
- (NSString *)state { Stop(__func__); }
- (NSString *)postalCode { Stop(__func__); }
- (NSString *)country { Stop(__func__); }
@end

@implementation DDMatchShipmentTrackingNumber
- (NSString *)carrier { Stop(__func__); }
- (NSString *)trackingNumber { Stop(__func__); }
@end
