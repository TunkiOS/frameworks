#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) ATTrackingManagerAuthorizationStatus : NSUInteger;
typedef enum ATTrackingManagerAuthorizationStatus ATTrackingManagerAuthorizationStatus;

enum __attribute__((swift_name("ATTrackingManager.AuthorizationStatus"))) API_AVAILABLE(ios(14), macos(11.0), tvos(14)) ATTrackingManagerAuthorizationStatus : NSUInteger {
    ATTrackingManagerAuthorizationStatusNotDetermined = 0,
    ATTrackingManagerAuthorizationStatusRestricted,
    ATTrackingManagerAuthorizationStatusDenied,
    ATTrackingManagerAuthorizationStatusAuthorized
};

API_AVAILABLE(ios(14), macos(11.0), tvos(14))
@interface ATTrackingManager : NSObject
@property (readonly, assign, nonatomic, class) ATTrackingManagerAuthorizationStatus trackingAuthorizationStatus;
+ (void)requestTrackingAuthorizationWithCompletionHandler:(nonnull void (^)(ATTrackingManagerAuthorizationStatus))completion;
+ (void)requestTrackingAuthorizationPreferringExpandedInterface:(BOOL)preferExpandedInterface additionalInformationAction:(nullable void (^)(void))additionalInformationAction completionHandler:(nonnull void (^)(ATTrackingManagerAuthorizationStatus))completion __attribute__((swift_name("requestTrackingAuthorization(preferExpandedInterface:additionalInformationAction:completionHandler:)"))) API_AVAILABLE(ios(27.2)) API_UNAVAILABLE(macos, tvos, watchos, visionos);
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
