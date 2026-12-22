#pragma once
#include <os/availability.h>
#import <Availability.h>
#import <Foundation/NSObject.h>
#import <VideoSubscriberAccount/VideoSubscriberAccountDefines.h>

@class NSArray<__covariant ObjectType>;
@class NSDate;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) VSSubscriptionAccessLevel : NSInteger;
typedef enum VSSubscriptionAccessLevel VSSubscriptionAccessLevel;

enum API_DEPRECATED("No longer supported.", ios(11.0, 18.0), tvos(11.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(macCatalyst) VSSubscriptionAccessLevel : NSInteger {
    VSSubscriptionAccessLevelUnknown,
    VSSubscriptionAccessLevelFreeWithAccount,
    VSSubscriptionAccessLevelPaid
};

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(11.0, 18.0), tvos(11.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(macCatalyst)
@interface VSSubscription : NSObject
@property (copy, nonatomic, null_resettable) NSDate *expirationDate;
@property (assign, nonatomic) VSSubscriptionAccessLevel accessLevel;
@property (copy, nonatomic, null_resettable) NSArray<NSString *> *tierIdentifiers;
@property (copy, nonatomic, nullable) NSString *billingIdentifier API_AVAILABLE(ios(11.3), tvos(11.3));
@end

#ifdef __cplusplus
}
#endif
