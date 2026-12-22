#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CLServiceSessionAuthorizationRequirement : NSInteger;
typedef enum CLServiceSessionAuthorizationRequirement CLServiceSessionAuthorizationRequirement API_AVAILABLE(ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(macos);

enum __attribute__((swift_private)) CLServiceSessionAuthorizationRequirement : NSInteger {
    CLServiceSessionAuthorizationRequirementNone = 0,
    CLServiceSessionAuthorizationRequirementWhenInUse,
    CLServiceSessionAuthorizationRequirementAlways API_UNAVAILABLE(tvos)
};

API_AVAILABLE(ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(macos) __attribute__((swift_private))
@interface CLServiceSessionDiagnostic : NSObject
@property (readonly, nonatomic) BOOL authorizationDenied;
@property (readonly, nonatomic) BOOL authorizationDeniedGlobally;
@property (readonly, nonatomic) BOOL authorizationRestricted;
@property (readonly, nonatomic) BOOL insufficientlyInUse;
@property (readonly, nonatomic) BOOL serviceSessionRequired;
@property (readonly, nonatomic) BOOL fullAccuracyDenied;
@property (readonly, nonatomic) BOOL alwaysAuthorizationDenied;
@property (readonly, nonatomic) BOOL authorizationRequestInProgress;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(macos) __attribute__((swift_private))
@interface CLServiceSession : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull CLServiceSession *)sessionRequiringAuthorization:(CLServiceSessionAuthorizationRequirement)authorizationRequirement API_AVAILABLE(ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(macos);
+ (nonnull CLServiceSession *)sessionRequiringAuthorization:(CLServiceSessionAuthorizationRequirement)authorizationRequirement queue:(nonnull dispatch_queue_t)queue handler:(nonnull void (^)(CLServiceSessionDiagnostic * _Nonnull))handler API_AVAILABLE(ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(macos);
+ (nonnull CLServiceSession *)sessionRequiringAuthorization:(CLServiceSessionAuthorizationRequirement)authorizationRequirement fullAccuracyPurposeKey:(nonnull NSString *)purposeKey API_AVAILABLE(ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(macos);
+ (nonnull CLServiceSession *)sessionRequiringAuthorization:(CLServiceSessionAuthorizationRequirement)authorizationRequirement fullAccuracyPurposeKey:(nonnull NSString *)purposeKey queue:(nonnull dispatch_queue_t)queue handler:(nonnull void (^)(CLServiceSessionDiagnostic * _Nonnull))handler API_AVAILABLE(ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(macos);
- (void)invalidate API_AVAILABLE(ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(macos);
@end

#ifdef __cplusplus
}
#endif
