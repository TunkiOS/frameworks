#pragma once
#include <os/availability.h>
#import <DataDetection/DataDetectionBase.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0))
@interface DDMatch : NSObject
@property (readonly, nonatomic) NSString * _Nonnull matchedString;
- (nonnull instancetype)init __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0))
@interface DDMatchLink : DDMatch
@property (readonly, nonatomic) NSURL * _Nonnull URL;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0))
@interface DDMatchPhoneNumber : DDMatch
@property (readonly, nonatomic) NSString * _Nonnull phoneNumber;
@property (readonly, nonatomic, nullable) NSString *label;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0))
@interface DDMatchEmailAddress : DDMatch
@property (readonly, nonatomic) NSString * _Nonnull emailAddress;
@property (readonly, nonatomic, nullable) NSString *label;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0))
@interface DDMatchPostalAddress : DDMatch
@property (readonly, nonatomic, nullable) NSString *street;
@property (readonly, nonatomic, nullable) NSString *city;
@property (readonly, nonatomic, nullable) NSString *state;
@property (readonly, nonatomic, nullable) NSString *postalCode;
@property (readonly, nonatomic, nullable) NSString *country;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0))
@interface DDMatchCalendarEvent : DDMatch
@property (readonly, getter=isAllDay, nonatomic) BOOL allDay;
@property (readonly, nonatomic, nullable) NSDate *startDate;
@property (readonly, nonatomic, nullable) NSTimeZone *startTimeZone;
@property (readonly, nonatomic, nullable) NSDate *endDate;
@property (readonly, nonatomic, nullable) NSTimeZone *endTimeZone;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0))
@interface DDMatchShipmentTrackingNumber : DDMatch
@property (readonly, nonatomic) NSString * _Nonnull carrier;
@property (readonly, nonatomic) NSString * _Nonnull trackingNumber;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0))
@interface DDMatchFlightNumber : DDMatch
@property (readonly, nonatomic) NSString * _Nonnull airline;
@property (readonly, nonatomic) NSString * _Nonnull flightNumber;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0))
@interface DDMatchMoneyAmount : DDMatch
@property (readonly, nonatomic) NSString * _Nonnull currency;
@property (readonly, nonatomic) double amount;
@end

#ifdef __cplusplus
}
#endif
