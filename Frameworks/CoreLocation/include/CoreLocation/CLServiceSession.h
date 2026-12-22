#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CLServiceSessionAuthorizationRequirement : NSInteger;
typedef enum CLServiceSessionAuthorizationRequirement CLServiceSessionAuthorizationRequirement API_AVAILABLE(ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(macos);

/// What the program needs the user to allow.
enum __attribute__((swift_private)) CLServiceSessionAuthorizationRequirement : NSInteger {
    /// Nothing.
    CLServiceSessionAuthorizationRequirementNone = 0,
    /// To know where they are while it is being used.
    CLServiceSessionAuthorizationRequirementWhenInUse,
    /// To know where they are at any time.
    CLServiceSessionAuthorizationRequirementAlways API_UNAVAILABLE(tvos)
};

/// Why the program doesn't get what it needs.
API_AVAILABLE(ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(macos) __attribute__((swift_private))
@interface CLServiceSessionDiagnostic : NSObject
/// The user doesn't let the program know where they are.
@property (readonly, nonatomic) BOOL authorizationDenied;
/// The user lets no program know where they are.
@property (readonly, nonatomic) BOOL authorizationDeniedGlobally;
/// The user can't allow it.
@property (readonly, nonatomic) BOOL authorizationRestricted;
/// The program isn't being used, and may only know it then.
@property (readonly, nonatomic) BOOL insufficientlyInUse;
/// The program needs a service session first.
@property (readonly, nonatomic) BOOL serviceSessionRequired;
/// The user doesn't allow exact places.
@property (readonly, nonatomic) BOOL fullAccuracyDenied;
/// The user allows it only while the program is being used.
@property (readonly, nonatomic) BOOL alwaysAuthorizationDenied;
/// The user is being asked.
@property (readonly, nonatomic) BOOL authorizationRequestInProgress;
@end

/// Says what the program needs, for as long as it is there, and asks the user if need be.
__attribute__((visibility("default"))) API_AVAILABLE(ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(macos) __attribute__((swift_private))
@interface CLServiceSession : NSObject
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Starts one.
+ (nonnull CLServiceSession *)sessionRequiringAuthorization:(CLServiceSessionAuthorizationRequirement)authorizationRequirement API_AVAILABLE(ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(macos);
/// Starts one, and calls a handler when something is in its way.
+ (nonnull CLServiceSession *)sessionRequiringAuthorization:(CLServiceSessionAuthorizationRequirement)authorizationRequirement queue:(nonnull dispatch_queue_t)queue handler:(nonnull void (^)(CLServiceSessionDiagnostic * _Nonnull))handler API_AVAILABLE(ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(macos);
/// Starts one that needs exact places.
+ (nonnull CLServiceSession *)sessionRequiringAuthorization:(CLServiceSessionAuthorizationRequirement)authorizationRequirement fullAccuracyPurposeKey:(nonnull NSString *)purposeKey API_AVAILABLE(ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(macos);
/// Starts one that needs exact places, and calls a handler when something is in its way.
+ (nonnull CLServiceSession *)sessionRequiringAuthorization:(CLServiceSessionAuthorizationRequirement)authorizationRequirement fullAccuracyPurposeKey:(nonnull NSString *)purposeKey queue:(nonnull dispatch_queue_t)queue handler:(nonnull void (^)(CLServiceSessionDiagnostic * _Nonnull))handler API_AVAILABLE(ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(macos);
/// Ends it.
- (void)invalidate API_AVAILABLE(ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(macos);
@end

#ifdef __cplusplus
}
#endif
