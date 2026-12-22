#pragma once
#include <os/availability.h>
#include <FSKit/FSKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSTask : NSObject
- (void)logMessage:(nonnull NSString *)str API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);
- (void)didCompleteWithError:(NSError * _Nullable)error API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((swift_name("didComplete(error:)")));
@property (copy, nullable) NSError * _Nullable (^cancellationHandler)(void) API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@end

#endif

#ifdef __cplusplus
}
#endif
