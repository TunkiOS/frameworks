#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(18.0), watchos(11.0)) API_UNAVAILABLE(macos) __attribute__((swift_private))
@interface CLBackgroundActivitySessionDiagnostic : NSObject
@property (readonly, nonatomic) BOOL authorizationDenied;
@property (readonly, nonatomic) BOOL authorizationDeniedGlobally;
@property (readonly, nonatomic) BOOL authorizationRestricted;
@property (readonly, nonatomic) BOOL insufficientlyInUse;
@property (readonly, nonatomic) BOOL serviceSessionRequired API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic) BOOL authorizationRequestInProgress API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), watchos(10.0)) API_UNAVAILABLE(macos) __attribute__((swift_private))
@interface CLBackgroundActivitySession : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (void)invalidate API_AVAILABLE(ios(17.0), watchos(10.0), visionos(1.0)) API_UNAVAILABLE(macos);
+ (nonnull instancetype)backgroundActivitySession API_AVAILABLE(ios(17.0), watchos(10.0)) API_UNAVAILABLE(macos);
+ (nonnull instancetype)backgroundActivitySessionWithQueue:(nonnull dispatch_queue_t)queue handler:(nonnull void (^)(CLBackgroundActivitySessionDiagnostic * _Nonnull))handler API_AVAILABLE(ios(18.0), watchos(11.0)) API_UNAVAILABLE(macos);
@end

#ifdef __cplusplus
}
#endif
