#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Why the program doesn't get what it wants.
API_AVAILABLE(ios(18.0), watchos(11.0)) API_UNAVAILABLE(macos) __attribute__((swift_private))
@interface CLBackgroundActivitySessionDiagnostic : NSObject
/// The user doesn't let the program know where they are.
@property (readonly, nonatomic) BOOL authorizationDenied;
/// The user lets no program know where they are.
@property (readonly, nonatomic) BOOL authorizationDeniedGlobally;
/// The user can't allow it.
@property (readonly, nonatomic) BOOL authorizationRestricted;
/// The program isn't being used, and may only know it then.
@property (readonly, nonatomic) BOOL insufficientlyInUse;
/// The program needs a service session first.
@property (readonly, nonatomic) BOOL serviceSessionRequired API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
/// The user is being asked.
@property (readonly, nonatomic) BOOL authorizationRequestInProgress API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
@end

/// Lets a program know where the user is while it isn't in front.
__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), watchos(10.0)) API_UNAVAILABLE(macos) __attribute__((swift_private))
@interface CLBackgroundActivitySession : NSObject
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Ends it.
- (void)invalidate API_AVAILABLE(ios(17.0), watchos(10.0), visionos(1.0)) API_UNAVAILABLE(macos);
/// Starts one.
+ (nonnull instancetype)backgroundActivitySession API_AVAILABLE(ios(17.0), watchos(10.0)) API_UNAVAILABLE(macos);
/// Starts one, and calls a handler when something is in its way.
+ (nonnull instancetype)backgroundActivitySessionWithQueue:(nonnull dispatch_queue_t)queue handler:(nonnull void (^)(CLBackgroundActivitySessionDiagnostic * _Nonnull))handler API_AVAILABLE(ios(18.0), watchos(11.0)) API_UNAVAILABLE(macos);
@end

#ifdef __cplusplus
}
#endif
